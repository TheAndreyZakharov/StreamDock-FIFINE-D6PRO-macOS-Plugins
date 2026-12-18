"""Drive the actual RGB SDK process; capture its real packet encoder, not hardware."""
from base64 import b64decode
import json
from pathlib import Path
import sys
import tempfile
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / 'tests'))
from protocol import emit, handshake, run, wait


bundle = next(Path(__file__).resolve().parents[1].glob('*.sdPlugin'))
manifest = json.loads((bundle / 'manifest.json').read_text())
manifest['CodePathMac'] = str(Path(sys.argv[1]).resolve())
prefix = 'com.theandreyzakharov.fifine.rgb.'


def check(sock, home):
    handshake(sock)
    capture = Path(home) / 'rgb-output.txt'

    def emit_for(context, event, **payload):
        emit(sock, prefix + context.split('-')[0], context, event, **payload)

    def patch(context, **settings):
        emit_for(context, 'sendToPlugin', settings=settings)
        saved = wait(sock, context, 'setSettings')
        assert all(saved[key] == value for key, value in settings.items())
        return wait(sock, context, 'sendToPropertyInspector', 'active')

    def press(context):
        emit_for(context, 'keyUp')
        # Explicit SDK query after the press, even if inspector registration
        # notification is absent from a particular version of the host.
        emit_for(context, 'sendToPlugin', refresh=True)
        return wait(sock, context, 'sendToPropertyInspector', 'active')

    def packets():
        if not capture.exists():
            return []
        rows = capture.read_bytes().split(b'\n')[:-1]
        result = [b64decode(row, validate=True) for row in rows]
        assert all(len(row) == 1024 and row[:6] == b'CRT\x41\x64\x12' and not any(row[75:]) for row in result)
        return result

    def last_rgb():
        return packets()[-1][6:9]

    for context, settings in {
        'preset-blue': {'effect': 'solid', 'color': '#00b4ff', 'brightness': 50, 'speed': 50},
        'preset-red': {'effect': 'solid', 'color': '#ff0000', 'brightness': 70},
        'effect-circle': {'effect': 'circle', 'color': '#ff0000', 'brightness': 100, 'speed': 1},
        'brightness-set': {'brightnessMode': 'set', 'value': 80},
        'toggle': {}
    }.items():
        emit_for(context, 'willAppear', settings={**settings, 'appearance': {'motion': 'off'}})
    assert patch('preset-blue', brightness=25)['settingsNote'] == 'saved'
    assert patch('effect-circle', speed=8)['settingsNote'] == 'saved'
    assert not press('brightness-set')['active'] and not packets(), 'off ring reactivated by the inspector'
    assert press('preset-blue')['active'] and last_rgb() == bytes([0,45,64])

    assert patch('preset-blue', brightness=0)['settingsNote'] == 'applied'
    assert last_rgb() == b'\0\0\0'
    assert patch('preset-blue', brightness=100)['settingsNote'] == 'applied'
    assert last_rgb() == bytes([0,180,255]), 'RGB brightness endpoint did not reach the packet'
    unchanged = len(packets())
    assert patch('preset-blue', speed=100)['settingsNote'] == 'saved'
    assert patch('preset-red', brightness=25)['settingsNote'] == 'saved'
    assert len(packets()) == unchanged, 'irrelevant or different-key slider emitted a packet'
    patch('preset-blue', color='#00ff00')
    assert patch('preset-blue', brightness=80)['settingsNote'] == 'saved' and len(packets()) == unchanged
    assert press('preset-blue')['active'] and last_rgb() == bytes([0,204,0]), 'press did not apply pending color'
    assert patch('brightness-set', value=20)['active'] and last_rgb() == bytes([0,51,0])
    assert not press('toggle')['active'] and last_rgb() == b'\0\0\0'
    unchanged = len(packets())
    assert patch('brightness-set', value=95)['settingsNote'] == 'saved'
    press('brightness-set')
    assert len(packets()) == unchanged, 'brightness key woke a ring that was explicitly switched off'
    assert press('toggle')['active'] and last_rgb() == bytes([0,242,0]), 'toggle did not restore color/brightness'
    patch('preset-red', effect='off')
    assert not press('preset-red')['active'] and last_rgb() == b'\0\0\0'
    assert press('toggle')['active'] and last_rgb() == bytes([0,242,0]), 'an Off preset replaced the last active color'

    # A fake disconnect must not discard per-key settings or relight on a slider change.
    (Path(home) / 'fail-next-output').touch()
    assert not patch('preset-blue', brightness=60)['active']
    unchanged = len(packets())
    assert patch('preset-blue', brightness=70)['settingsNote'] == 'saved' and len(packets()) == unchanged
    assert press('preset-blue')['active'] and last_rgb() == bytes([0,179,0])

    def peak(row):
        return max(range(23), key=lambda i: row[6+i*3])

    patch('effect-circle', speed=1)
    start = len(packets())
    assert press('effect-circle')['active']
    time.sleep(0.72)
    slow = packets()[start:]
    assert len(slow) >= 3 and peak(slow[-1]) in (0,1,2)
    assert patch('effect-circle', speed=100)['settingsNote'] == 'applied'
    time.sleep(0.72)
    fast = packets()[start+len(slow):]
    assert len(fast) >= 3 and abs(peak(fast[-1]) - peak(slow[-1])) >= 3
    assert patch('effect-circle', brightness=10)['brightness'] == 10
    assert 0 < max(packets()[-1][6:75]) <= 26, 'effect brightness did not reach the packet'
    assert patch('effect-circle', brightness=100)['brightness'] == 100
    assert max(packets()[-1][6:75]) > 128, 'effect brightness increase did not reach the packet'
    press('toggle')


with tempfile.TemporaryDirectory(prefix='fifine-rgb-slider-') as home:
    run(bundle, manifest, home, lambda sock, _: check(sock, home))
print('RGB SDK: live brightness/speed, saved-only inactive controls, USB failure, exact HID packet payloads')
