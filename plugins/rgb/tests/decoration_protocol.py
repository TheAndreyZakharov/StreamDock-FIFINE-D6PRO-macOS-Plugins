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


def power_labels(sock, action):
    """Measure actual 126px text, not just different image hashes."""
    context = 'rgb-power-label'

    def frame(power_mode, titled, decorated, text_scale):
        settings = {'appearance': {'showTitle': titled, 'showDecoration': decorated,
                                   'size': text_scale, 'motion': 'off'}}
        if power_mode:
            settings['mode'] = power_mode
        emit(sock, action, context, 'willAppear', settings=settings)
        image = png(wait(sock, context, 'setImage')['image'])
        emit(sock, action, context, 'sendToPlugin', requestPreview=True)
        assert png(wait(sock, context, 'sendToPropertyInspector', 'keyPreview')['keyPreview']) == image
        emit(sock, action, context, 'willDisappear')
        return Image.open(BytesIO(image)).convert('RGB')

    def rows(image):
        # Exclude the banner, footer and dim standby ring. The white
        # lettering must occupy two distinct, readable bands.
        mask = image.crop((25, 26, 101, 100)).convert('L').point(lambda lum: 255 if lum >= 160 else 0)
        bands = []
        for y in range(mask.height):
            if mask.crop((0, y, mask.width, y + 1)).getbbox():
                if bands and bands[-1][1] == y:
                    bands[-1][1] += 1
                else:
                    bands.append([y, y + 1])
        assert len(bands) == 2, f'expected two separate lines, got {bands}'
        top, bottom = [mask.crop((0, y0, mask.width, y1)) for y0, y1 in bands]
        assert top.height >= 7 and bottom.height >= 12
        assert bottom.height > top.height
        return top, bottom

    for titled in (True, False):
        for decorated in (True, False):
            for scale in (75, 100, 120):
                automatic = frame(None, titled, decorated, scale)
                force_on = frame('on', titled, decorated, scale)
                force_off = frame('off', titled, decorated, scale)
                assert automatic.tobytes() == force_on.tobytes(), 'inactive toggle must show the next ON command'
                on_top, on_bottom = rows(force_on)
                off_top, off_bottom = rows(force_off)
                assert on_top.tobytes() == off_top.tobytes(), 'the top word should remain TURN'
                assert off_bottom.getbbox()[2] - off_bottom.getbbox()[0] > on_bottom.getbbox()[2] - on_bottom.getbbox()[0]
                if scale == 100 and (path := os.environ.get('RGB_POWER_PREVIEW_DIRECTORY')):
                    for word, image in [('on', force_on), ('off', force_off)]:
                        image.save(Path(path) / f'power-{word}-title-{titled}-decoration-{decorated}.png')


def check(sock, manifest):
    handshake(sock)
    power_labels(sock, next(action['UUID'] for action in manifest['Actions'] if action['UUID'].endswith('.toggle')))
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
print('RGB native protocol: two-line power labels, 4 layouts per action, persisted settings, static LED color/effect, no HID')
