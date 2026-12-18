"""Exercise the RGB plugin's real SDK entrypoint with no HID activity."""
from io import BytesIO
import json
import os
from pathlib import Path
import socket
import sys
import tempfile
import time

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / 'tests'))
from protocol import emit, handshake, png, receive, run, wait

bundle = next(Path(__file__).resolve().parents[1].glob('*.sdPlugin'))
manifest = json.loads((bundle / 'manifest.json').read_text())
if binary := os.environ.get('RGB_TEST_BINARY'):
    manifest['CodePathMac'] = str(Path(binary).resolve())


def check(sock, manifest):
    handshake(sock)
    for action in manifest['Actions']:
        action = action['UUID']
        mode = action.rsplit('.', 1)[-1]
        color = '#FF3600'
        settings = {'color': color, 'effect': 'pulse', 'speed': 73, 'brightness': 90,
                    'value': 35, 'mode': 'off', 'appearance': {'motion': 'off', 'title': 'FIXTURE'}}

        def send(name, context='rgb-a', **data):
            emit(sock, action, context, name, **data)

        def preview(context='rgb-a'):
            send('sendToPlugin', context, requestPreview=True)
            return png(wait(sock, context, 'sendToPropertyInspector', 'keyPreview')['keyPreview'])

        def appearance(show_title, show_decoration):
            return {**settings['appearance'], 'showTitle': show_title, 'showDecoration': show_decoration}

        send('willAppear', settings=settings)
        send('willAppear', 'rgb-b', settings=settings)
        default = preview()
        assert preview('rgb-b') == default
        faces = {}
        for titled, decorated in [(True, True), (False, True), (True, False), (False, False)]:
            picked = appearance(titled, decorated)
            send('sendToPlugin', settings={'appearance': picked})
            saved = wait(sock, 'rgb-a', 'setSettings')
            assert saved == {**settings, 'appearance': picked}
            state = wait(sock, 'rgb-a', 'sendToPropertyInspector', 'active')
            assert not state['active'] and state['effect'] == 'off' and state['device'] == 'Not opened'
            faces[titled, decorated] = preview()
        assert faces[True, True] == default and preview('rgb-b') == default, 'changed default or another key'
        assert len(set(faces.values())) == 4, f'{mode}: title and decoration did not produce four layouts'

        bare = Image.open(BytesIO(faces[False, False])).convert('RGB')
        pixels = list(bare.getdata())
        assert sum(0 < r == g == b < 75 for r, g, b in pixels) > 250 or mode in ('preset', 'effect'), 'unlit ring gone'
        if mode in ('preset', 'effect'):
            assert sum(r > 95 and g < 90 and b < 20 for r, g, b in pixels) > 500, 'selected color/effect lost'
        # Decorations stay off with a fast configured motion setting. The
        # second key remains unchanged, and no device is ever opened.
        saved['appearance']['motion'] = 'experimental60'
        send('willDisappear')
        send('willAppear', settings=saved)
        assert png(wait(sock, 'rgb-a', 'setImage')['image']) == faces[False, False]
        assert preview() == faces[False, False]
        send('keyUp')
        send('propertyInspectorDidAppear')
        state = wait(sock, 'rgb-a', 'sendToPropertyInspector', 'active')
        assert state['device'] == 'Not opened' and not state['active']
        end = time.monotonic() + 0.35
        try:
            while time.monotonic() < end:
                sock.settimeout(max(0.001, end - time.monotonic()))
                assert receive(sock)['event'] != 'setImage', 'cosmetic frame emitted after decorations disabled'
        except socket.timeout:
            pass
        finally:
            sock.settimeout(10)
        send('willDisappear')
        send('willDisappear', 'rgb-b')


with tempfile.TemporaryDirectory(prefix='fifine-rgb-') as home:
    run(bundle, manifest, home, check)
print('RGB native protocol: 4 layouts per action, persisted settings, static LED color/effect, no HID or cosmetic frames')
