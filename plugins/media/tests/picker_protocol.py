"""Exercise both inspector file actions, with simulated system chooser responses."""
import hashlib
import io
import json
from pathlib import Path
import sys
import tempfile

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / 'tests'))
from protocol import ROOT, d6pro_coordinates, emit, handshake, png, run, wait

bundle, = (ROOT / 'plugins/media').glob('*.sdPlugin')
manifest = json.loads((bundle / 'manifest.json').read_text())
action = manifest['Actions'][0]['UUID']
context = 'picker-key'
with tempfile.TemporaryDirectory() as temp:
    home = Path(temp)
    fixture = home/'media-picker-fixture.json'
    group = (home/'Library/Application Support/FIFINEPluginSuite/media-canvas'
             /hashlib.sha256(b'unit-host:picker').hexdigest())
    Image.new('RGB',(630,378),(20,60,150)).save(home/'fixture.png')
    Image.new('RGB',(630,378),(180,54,21)).save(home/'another.jpg')
    (home/'bad.txt').write_text('not an image')
    (home/'corrupt.png').write_text('invalid image data')

    def check(sock,_manifest):
        handshake(sock)
        emit(sock,action,context,'willAppear',coordinates=d6pro_coordinates(0,0),
             settings={'canvasId':'picker','appearance':{'motion':'off'}})
        wait(sock,context,'setImage')

        def pick(name, event='choose'):
            fixture.write_text(json.dumps({'filename':name} if name else {}))
            emit(sock,action,context,'sendToPlugin',**{event:True})

        def inspect(**wanted):
            for _ in range(12):
                record = wait(sock,context,'sendToPropertyInspector','items')
                if all(record.get(k)==v for k,v in wanted.items()): return record
            raise AssertionError(f'Inspector did not show {wanted}')

        # Cancel starts nothing, does not save a choice or show an error.
        pick(None)
        inspect(items=0,mediaName='',importError='')
        assert not (group/'canvas.json').exists()
        pick('fixture.png')
        image = Image.open(io.BytesIO(png(wait(sock,context,'setImage')['image']))).convert('RGB')
        assert image.getpixel((40,40)) == (20,60,150)
        inspect(items=1,mediaName='media.png',mediaDisplayName='fixture.png',width=630,height=378,importError='')
        committed = (group/'canvas.json').read_bytes()

        # Unsupported, invalid, and unreadable paths don't hide the old media
        # or leave a stuck chooser. Status stays visible on the next refresh.
        for filename in ('bad.txt','corrupt.png','missing.png'):
            pick(filename)
            error = 'Could not load this image, GIF, or video'
            inspect(items=1,mediaName='media.png',importError=error)
            emit(sock,action,context,'sendToPlugin',refresh=True)
            inspect(items=1,mediaName='media.png',importError=error)
            assert (group/'canvas.json').read_bytes()==committed
            assert not list(group.glob('*.txt'))

        pick(None,'append')
        inspect(items=1,mediaName='media.png',importError='')
        assert (group/'canvas.json').read_bytes()==committed

        pick('another.jpg','append')
        inspect(items=2,mediaName='media.png',importError='')
        assert (group/'media.jpg').is_file()
        emit(sock,action,context,'sendToPlugin',advance=1)
        for _ in range(8):
            image = Image.open(io.BytesIO(png(wait(sock,context,'setImage')['image']))).convert('RGB')
            if all(abs(a-b)<4 for a,b in zip(image.getpixel((40,40)), (180,54,21))): break
        else:
            raise AssertionError('The image from the second playlist item was not rendered')
        # Wait for a fresh status even if the original accompanied a prior wall.
        emit(sock,action,context,'sendToPlugin',refresh=True)
        inspect(items=2,mediaName='media.jpg',mediaDisplayName='another.jpg',importError='')

    run(bundle,manifest,temp,check)
print('Media picker: choose, cancel, rejected file, recovery, add to playlist and rendered tile OK.')
