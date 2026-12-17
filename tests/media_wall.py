"""Round-trip every pixel through the native Media Canvas WebSocket protocol."""
import base64
import hashlib
import io
import json
import socket
import struct
from pathlib import Path
import tempfile

from PIL import Image, ImageChops
from protocol import ROOT, emit, handshake, png, run, wait


def test_wall(home, gap):
    bundle, = (ROOT / 'plugins/media').glob('*.sdPlugin')
    manifest = json.loads((bundle / 'manifest.json').read_text())
    group = hashlib.sha256(b'unit-host:wall').hexdigest()
    directory = Path(home) / 'Library/Application Support/FIFINEPluginSuite/media-canvas' / group
    directory.mkdir(parents=True)
    config = dict(mediaName='media.png', fit='fill', zoom=1, offsetX=0, offsetY=0,
                  gap=gap, speed=1, playing=False)
    (directory / 'canvas.json').write_text(json.dumps(config))
    width, height = 630 + gap * 4, 378 + gap * 2
    source = Image.new('RGB', (width, height))
    source.putdata([((x+2*y) % 256, (3*x+y) % 256, (x//73+11*(y//39)) % 256)
                    for y in range(height) for x in range(width)])
    source.save(directory / 'media.png')

    def check(sock, manifest):
        handshake(sock)
        action = manifest['Actions'][0]['UUID']
        board = Image.new('RGB', (630,378))
        expected = Image.new('RGB', board.size)
        for index in [11,4,7,6,1,14,13,8,9,0,5,12,10,2,3]:
            row, column = divmod(index,5)
            context = 'lcd-'+str(index)
            emit(sock,action,context,'willAppear',settings={'canvasId':'wall'},
                 coordinates=dict(column=column,row=row))
            data = png(wait(sock,context,'setImage')['image'])
            image = Image.open(io.BytesIO(data)).convert('RGB')
            address = (column*126,row*126)
            x, y = column*(126+gap), row*(126+gap)
            board.paste(image,address)
            expected.paste(source.crop((x,y,x+126,y+126)),address)
        # Some hosts reuse a context in a fresh LCD appearance without a hide
        # first. A paused still also needs to repaint the newly attached key.
        emit(sock,action,'lcd-2','willAppear',settings={'canvasId':'wall'},coordinates={'column':2,'row':0})
        repainted=Image.open(io.BytesIO(png(wait(sock,'lcd-2','setImage')['image']))).convert('RGB')
        assert not ImageChops.difference(repainted,expected.crop((252,0,378,126))).getbbox()
        difference = ImageChops.difference(board,expected)
        assert not difference.getbbox(), (gap,difference.getbbox(),difference.getextrema())
        emit(sock,action,'lcd-0','sendToPlugin',refresh=True)
        status = wait(sock,'lcd-0','sendToPropertyInspector','positions')
        assert status['connected']==15 and not status['duplicate']
        assert sorted(status['positions'])==list(range(15))
        preview = Image.open(io.BytesIO(base64.b64decode(status['preview'].split(',')[1]))).convert('RGB')
        assert preview.size==source.size and not ImageChops.difference(preview,source).getbbox()
        emit(sock,action,'lcd-14','didReceiveSettings',
             settings={'canvasId':'wall','manualColumn':0,'manualRow':0})
        emit(sock,action,'lcd-0','sendToPlugin',refresh=True)
        for _ in range(4):
            status = wait(sock,'lcd-0','sendToPropertyInspector','positions')
            if status['duplicate']: break
        assert status['duplicate'] and status['connected']==14
        if gap:
            # Abrupt host crash with another large preview outstanding: no
            # willDisappear and no WebSocket close handshake to help the plugin.
            emit(sock,action,'lcd-0','sendToPlugin',refresh=True)
            sock.setsockopt(socket.SOL_SOCKET,socket.SO_LINGER,struct.pack('ii',1,0))
        else:
            for index in range(15): emit(sock,action,'lcd-'+str(index),'willDisappear')

    run(bundle,manifest,home,check)
    print(f'Media Canvas 15 keys: {630*378} LCD pixels, {gap}px gaps, preview and duplicate check passed.')


if __name__=='__main__':
    for gap in [0,13]:
        with tempfile.TemporaryDirectory() as home:
            test_wall(home,gap)
