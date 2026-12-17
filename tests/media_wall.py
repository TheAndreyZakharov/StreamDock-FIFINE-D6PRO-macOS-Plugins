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
from protocol import ROOT, d6pro_coordinates, emit, handshake, png, run, wait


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
                 coordinates=d6pro_coordinates(row,column))
            data = png(wait(sock,context,'setImage')['image'])
            image = Image.open(io.BytesIO(data)).convert('RGB')
            address = (column*126,row*126)
            x, y = column*(126+gap), row*(126+gap)
            board.paste(image,address)
            expected.paste(source.crop((x,y,x+126,y+126)),address)
        # Some hosts reuse a context in a fresh LCD appearance without a hide
        # first. A paused still also needs to repaint the newly attached key.
        emit(sock,action,'lcd-2','willAppear',settings={'canvasId':'wall'},coordinates=d6pro_coordinates(0,2))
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
        # Inspect one key in each physical row, all in the same column.
        for physical_row in range(3):
            context = f'lcd-{physical_row*5+2}'
            emit(sock,action,context,'propertyInspectorDidAppear')
            status = wait(sock,context,'sendToPropertyInspector','positions')
            assert (status['row'],status['column']) == (physical_row,2)
            emit(sock,action,context,'propertyInspectorDidDisappear')

        # Manual row 3 remains the bottom even though the deck reported row 2
        # for the physical key at the top. Clearing the override restores Auto.
        emit(sock,action,'lcd-0','sendToPlugin',settings={'manualRow':2})
        assert wait(sock,'lcd-0','setSettings') == {'canvasId':'wall','manualRow':2}
        def placement(row, column=0):
            for _ in range(8):
                current = wait(sock,'lcd-0','sendToPropertyInspector','positions')
                if (current['row'],current['column']) == (row,column): return current
            raise AssertionError(f'Missing inspector position {(row,column)}')
        status = placement(2)
        assert status['duplicate'] and status['connected']==14 and not status['ready']
        # Re-applying unrelated settings must not flip the stored Auto row.
        emit(sock,action,'lcd-0','didReceiveSettings',settings={'canvasId':'wall','manualRow':2})
        assert placement(2)['duplicate']
        emit(sock,action,'lcd-0','sendToPlugin',settings={'manualRow':None})
        assert wait(sock,'lcd-0','setSettings') == {'canvasId':'wall','manualRow':None}
        status = placement(0)
        assert not status['duplicate'] and status['connected']==15 and status['ready']
        if gap:
            # Abrupt host crash with another large preview outstanding: no
            # willDisappear and no WebSocket close handshake to help the plugin.
            emit(sock,action,'lcd-0','sendToPlugin',refresh=True)
            sock.setsockopt(socket.SOL_SOCKET,socket.SO_LINGER,struct.pack('ii',1,0))
        else:
            for index in range(15): emit(sock,action,'lcd-'+str(index),'willDisappear')

    run(bundle,manifest,home,check)
    print(f'Media Canvas 15 keys: {630*378} LCD pixels in physical row order, {gap}px gaps, preview, manual override and Auto reset passed.')


if __name__=='__main__':
    for gap in [0,13]:
        with tempfile.TemporaryDirectory() as home:
            test_wall(home,gap)
