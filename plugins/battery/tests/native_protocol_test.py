#!/usr/bin/env python3
"""Exercise the compiled Battery plugin against a minimal local WebSocket host."""
import argparse
import base64
import hashlib
import io
import json
import os
import plistlib
import socket
import struct
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

parser = argparse.ArgumentParser()
parser.add_argument('--read-only-mac-accessories', action='store_true',
                    help='use the Mac accessory report as an isolated fixture, without changing macOS settings')
parser.add_argument('--installed', action='store_true',
                    help='start the installed bundle on only this mock socket, never Control Deck')
args = parser.parse_args()
directory = (Path.home() / 'Library/Application Support/HotSpot/StreamDock/plugins'
             if args.installed else Path(__file__).resolve().parents[1])
bundle = directory / 'com.theandreyzakharov.fifine.battery.sdPlugin'
binary = bundle / 'bin/battery'


def receive_frame(connection):
    header = connection.recv(2)
    if len(header) != 2:
        raise AssertionError('WebSocket closed early')
    length = header[1] & 0x7f
    if length == 126:
        length = struct.unpack('!H', connection.recv(2))[0]
    elif length == 127:
        length = struct.unpack('!Q', connection.recv(8))[0]
    mask = connection.recv(4) if header[1] & 0x80 else None
    payload = bytearray()
    while len(payload) < length:
        chunk = connection.recv(length - len(payload))
        if not chunk: raise EOFError('Short WebSocket frame')
        payload.extend(chunk)
    if mask:
        payload = bytearray(value ^ mask[index % 4] for index, value in enumerate(payload))
    return json.loads(payload)


def send_frame(connection, object):
    payload = json.dumps(object).encode()
    header = b'\x81'
    if len(payload) < 126:
        header += bytes([len(payload)])
    elif len(payload) < 65536:
        header += b'\x7e' + struct.pack('!H', len(payload))
    else:
        header += b'\x7f' + struct.pack('!Q', len(payload))
    connection.sendall(header + payload)


with tempfile.TemporaryDirectory(prefix='fifine-battery-') as home, socket.socket() as server:
    real = args.read_only_mac_accessories
    device_id = 'bt:aabbccddeeff'
    fixture = plistlib.dumps({'Name': 'Fixture headphones', 'Type': 'Accessory Source',
        'Transport Type': 'Bluetooth LE', 'Accessory Identifier': 'AA:BB:CC:DD:EE:FF',
        'Current Capacity': 63, 'Max Capacity': 100})
    if real:
        fixture = subprocess.check_output(['/usr/bin/pmset', '-g', 'accps', '-xml'], timeout=5)
    Path(home, 'battery-accessory-fixture.xml').write_bytes(fixture)
    old_hid = 'hid:abcdef112233'
    if not real:
        support = Path(home, 'Library/Application Support/FIFINEPluginSuite')
        support.mkdir(parents=True)
        saved = {id: {'id':id,'name':'Fixture headphones','level':level,'charging':False,
                      'connected':True,'lastSeen':0}
                 for id,level in [(old_hid,None),(device_id,63)]}
        (support / 'battery-devices.json').write_text(json.dumps(saved))
        Path(home, 'battery-hid-fixture.json').write_text(json.dumps([{
            'id': old_hid, 'name': 'Fixture headphones', 'charging': False, 'connected': True,
            'lastSeen': 0, 'source': 'HID', 'aliases': ['aa:bb:cc:dd:ee:ff']
        }]))
    server.bind(('127.0.0.1', 0))
    server.listen(1)
    server.settimeout(8)
    port = server.getsockname()[1]
    process = subprocess.Popen([
        str(binary), '-port', str(port), '-pluginUUID', 'test-plugin',
        '-registerEvent', 'registerPlugin'
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
       env={**os.environ, 'FIFINE_ISOLATED_HOME': home})
    try:
        connection, _ = server.accept()
        with connection:
            connection.settimeout(8)
            request = bytearray()
            while b'\r\n\r\n' not in request:
                part = connection.recv(4096)
                if not part: raise EOFError("Handshake interrupted")
                request.extend(part)
            key = next(line.split(': ', 1)[1] for line in request.decode().split('\r\n')
                       if line.lower().startswith('sec-websocket-key:'))
            accept = base64.b64encode(hashlib.sha1((key + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').encode()).digest()).decode()
            connection.sendall(('HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\n'
                                'Connection: Upgrade\r\nSec-WebSocket-Accept: ' + accept + '\r\n\r\n').encode())
            assert receive_frame(connection) == {'event': 'registerPlugin', 'uuid': 'test-plugin'}
            send_frame(connection, {
                'event': 'willAppear', 'context': 'key-1',
                'action': 'com.theandreyzakharov.fifine.battery.device',
                'payload': {'settings': {'appearance': {'motion': 'off'}, 'deviceId': old_hid}}
            })
            image = receive_frame(connection)
            assert image['event'] == 'setImage'
            png = base64.b64decode(image['payload']['image'].split(',', 1)[1])
            assert png.startswith(b'\x89PNG\r\n\x1a\n')
            send_frame(connection, {
                'event': 'sendToPlugin', 'context': 'key-1',
                'action': 'com.theandreyzakharov.fifine.battery.device',
                'payload': {'request': 'devices'}
            })
            result = receive_frame(connection)
            assert result['event'] == 'sendToPropertyInspector'
            devices = result['payload']['devices']
            if real:
                assert all(any(d.get('kind') == kind and d.get('level') is not None and d.get('connected')
                           for d in devices) for kind in ('keyboard','mouse'))
                for d in devices:
                    if d.get('kind') in ('keyboard','mouse'):
                        print(d['kind'], d.get('level'))
            else:
                assert len(devices) == 1 and devices[0]['id'] == device_id
                assert devices[0]['level'] == 63 and devices[0]['connected'] is True
                assert result['payload']['bindings'][old_hid] == device_id
                send_frame(connection, {'event':'sendToPlugin','context':'key-1',
                    'action':'com.theandreyzakharov.fifine.battery.device','payload':{'requestPreview':True}})
                previous_key = receive_frame(connection)['payload']['keyPreview']

            for device in devices:
                selected = device['id']
                send_frame(connection, {
                    'event': 'sendToPlugin', 'context': 'key-1',
                    'action': 'com.theandreyzakharov.fifine.battery.device',
                    'payload': {'settings': {'deviceId': selected}}
                })
                for _ in range(60):
                    saved = receive_frame(connection)
                    if saved['event'] == 'setSettings':
                        break
                assert saved['event'] == 'setSettings'
                assert saved['payload']['deviceId'] == selected
                updated = receive_frame(connection)
                assert updated['event'] == 'setImage'
                send_frame(connection, {'event':'sendToPlugin','context':'key-1',
                    'action':'com.theandreyzakharov.fifine.battery.device','payload':{'requestPreview':True}})
                for _ in range(60):
                    preview = receive_frame(connection)
                    if 'keyPreview' in preview.get('payload', {}):
                        break
                assert base64.b64decode(preview['payload']['keyPreview'].split(',',1)[1]).startswith(b'\x89PNG')
                if not real:
                    assert preview['payload']['keyPreview'] == previous_key

                if path := os.environ.get('BATTERY_PREVIEW_PATH'):
                    Path(path).write_bytes(base64.b64decode(updated['payload']['image'].split(',', 1)[1]))
            overview = 'com.theandreyzakharov.fifine.battery.overview'
            send_frame(connection, {'event':'willAppear','context':'overview','action':overview,
                'payload':{'settings':{'appearance':{'motion':'off'}}}})
            default = receive_frame(connection)
            assert default['event'] == 'setImage' and default['context'] == 'overview'
            assert default['payload']['image'].startswith('data:image/png;base64,')
            send_frame(connection, {'event':'sendToPlugin','context':'overview','action':overview,
                'payload':{'settings':{'overviewLayout':'semicircles'}}})
            saved = receive_frame(connection)
            assert saved['event'] == 'setSettings' and saved['payload']['overviewLayout'] == 'semicircles'
            rings = receive_frame(connection)
            assert rings['event'] == 'setImage' and rings['context'] == 'overview'
            assert rings['payload']['image'].startswith('data:image/png;base64,')
            assert rings['payload']['image'] != default['payload']['image']
            def pixels(url):
                return Image.open(io.BytesIO(base64.b64decode(url.split(',',1)[1]))).convert('RGB')
            # Region of the classic glyph (Core Graphics y79–100).
            classic_glyph = (44, 26, 82, 46)
            assert pixels(default['payload']['image']).crop(classic_glyph).getbbox() is not None
            assert pixels(rings['payload']['image']).crop(classic_glyph).getbbox() is None
            assert pixels(rings['payload']['image']).crop((0,47,126,86)).getbbox() is not None
            assert pixels(rings['payload']['image']).crop((0,88,126,126)).getbbox() is not None

            if not real:
                assert 'bindings' in receive_frame(connection)['payload']
                for choice in (old_hid, device_id):
                    send_frame(connection, {'event':'didReceiveSettings','context':'overview','action':overview,
                        'payload':{'settings':{'appearance':{'motion':'off'},'deviceIds':[choice],
                                               'overviewLayout':'semicircles'}}})
                    # The inspector exposes the real binding regardless of whether the rendered
                    # frame was coalesced as an identical image.
                    send_frame(connection, {'event':'sendToPlugin','context':'overview','action':overview,
                        'payload':{'request':'devices'}})
                    while True:
                        reply = receive_frame(connection)
                        if 'bindings' in reply.get('payload', {}):
                            break
                    assert reply['payload']['bindings'].get(old_hid) == (device_id if choice == old_hid else None)
                    send_frame(connection, {'event':'sendToPlugin','context':'overview','action':overview,
                        'payload':{'requestPreview':True}})
                    while True:
                        reply = receive_frame(connection)
                        if 'keyPreview' in reply.get('payload', {}):
                            break
                    assert reply['payload']['keyPreview'] == rings['payload']['image']

            # The first frame of an existing empty semicircle key must not
            # reveal the classic glyph, even with automatic motion enabled.
            send_frame(connection, {'event':'willAppear','context':'empty','action':overview,
                'payload':{'settings':{'overviewLayout':'semicircles','deviceIds':[]}}})
            while True:
                frame = receive_frame(connection)
                if frame['context'] == 'empty' and frame['event'] == 'setImage':
                    break
            assert pixels(frame['payload']['image']).getbbox() is None
            send_frame(connection, {'event':'sendToPlugin','context':'empty','action':overview,
                'payload':{'requestPreview':True}})
            while True:
                frame = receive_frame(connection)
                if 'keyPreview' in frame.get('payload',{}):
                    break
            assert pixels(frame['payload']['keyPreview']).getbbox() is None
            send_frame(connection, {'event':'sendToPlugin','context':'empty','action':overview,
                'payload':{'settings':{'overviewLayout':'animated','appearance':{'motion':'off'}}}})
            while True:
                frame = receive_frame(connection)
                if frame['context'] == 'empty' and frame['event'] == 'setImage':
                    break
            assert pixels(frame['payload']['image']).crop(classic_glyph).getbbox() is not None
            meta = json.loads((bundle / 'manifest.json').read_text())
            placeholder = next(a for a in meta['Actions'] if a['UUID'] == overview)['States'][0]['Image']
            assert Image.open(bundle / placeholder).convert('RGB').getbbox() is None

            if not real:
                # Reload with two same-name records: a measured zero is one
                # selectable row, a missing reading is not.
                fixture_path = Path(home, 'battery-hid-fixture.json')
                fixture_path.write_text(json.dumps([
                    {'id':id,'name':'Fixture headphones','level':level,'charging':False,
                     'connected':True,'lastSeen':0,'source':'HID'}
                    for id, level in [('hid:none', None), ('hid:empty', 0)]
                ]))
                single = 'com.theandreyzakharov.fifine.battery.device'
                send_frame(connection, {'event':'didReceiveSettings','context':'key-1','action':single,
                    'payload':{'settings':{'appearance':{'motion':'off'},'deviceId':'hid:none'}}})
                send_frame(connection, {'event':'keyUp','context':'key-1','action':single,'payload':{}})
                send_frame(connection, {'event':'sendToPlugin','context':'key-1','action':single,
                    'payload':{'request':'devices'}})
                while True:
                    reply = receive_frame(connection)
                    payload = reply.get('payload', {})
                    if reply['event']=='setSettings' and reply['context']=='key-1':
                        raise AssertionError('battery refresh changed stored selection')
                    if reply['context']=='key-1' and any(d['id']=='hid:empty' for d in payload.get('devices', [])):
                        break
                measured = {d['id']:d['level'] for d in payload['devices']}
                assert measured['hid:empty'] == 0 and 'hid:none' not in measured
            print('battery native protocol: ok')
    finally:
        process.terminate()
        process.wait(timeout=5)
