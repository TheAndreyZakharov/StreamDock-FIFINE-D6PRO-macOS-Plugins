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
            ring_pixels = pixels(rings['payload']['image'])
            # The old glyph intersects the new arc's bounds. Only radius-45
            # track pixels, not a second silhouette, may occupy this area.
            if not real:
                for y in range(26,46):
                    for x in range(44,82):
                        if any(ring_pixels.getpixel((x,y))):
                            assert abs(((x+0.5-63)**2 + (125.5-y-52)**2)**0.5 - 45) <= 4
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
                fixture_path.write_text(json.dumps([
                    {'id':f'hid:fixture{i}','name':name,'level':level,'charging':False,
                     'connected':True,'lastSeen':0,'source':'HID','kind':kind}
                    for i,(name,level,kind) in enumerate([('5H',58,'mouse'),('7D',29,'keyboard'),
                                                          ('Headset',80,'headphones'),('Speaker',0,'speaker')])
                ]))
                send_frame(connection, {'event':'keyUp','context':'key-1','action':single,'payload':{}})

                def receive_matching(context, field=None, event=None):
                    while True:
                        reply=receive_frame(connection)
                        if reply['context']==context and (event is None or reply['event']==event):
                            if field is None or field in reply.get('payload',{}):
                                return reply['payload']
                def compare_frames(action, context, settings):
                    send_frame(connection, {'event':'willAppear','context':context,'action':action,
                                           'payload':{'settings':settings}})
                    first=receive_matching(context,'image','setImage')['image']
                    send_frame(connection, {'event':'sendToPlugin','context':context,'action':action,
                                           'payload':{'requestPreview':True}})
                    assert receive_matching(context,'keyPreview')['keyPreview']==first
                    send_frame(connection, {'event':'willDisappear','context':context,'action':action})
                    return pixels(first)
                def save(frame, name):
                    if target:=os.environ.get('FIFINE_BATTERY_FRAMES'):
                        dest=Path(target)
                        dest.mkdir(parents=True,exist_ok=True)
                        frame.save(dest / f'{name}.png')

                modes=('rings','bars','concentric','semicircles')
                for n in range(1,5):
                    selections=[f'hid:fixture{i}' for i in range(n)]
                    for mode in modes:
                        frames=[]
                        for visible in (True,False):
                            tag=f'{mode}-{n}-{"on" if visible else "off"}'
                            appearance={'motion':'off'}
                            if not visible:
                                appearance['showTitle']=False
                            im=compare_frames(overview,tag,{'overviewLayout':mode,'deviceIds':selections,
                                                           'appearance':appearance})
                            assert im.size==(126,126) and im.getbbox() is not None
                            # Preset progress and 0% markers aren't replaced by
                            # brand accents; all rows retain the bright Battery ink.
                            green=sum(g>160 and g>r*1.4 and g>b*1.4 for r,g,b in im.getdata())
                            if n>=3: assert green>10
                            if n==4:
                                assert any(r>190 and g<100 and b<100 for r,g,b in im.getdata()), tag
                            save(im,tag)
                            frames.append(im)
                        assert frames[0].crop((0,27,126,110)).tobytes()!=frames[1].crop((0,27,126,110)).tobytes(),mode

                for action in (single,single.replace('.device','.carousel'),overview):
                    for filled in (True,False):
                        im=[]
                        for visible in (True,False):
                            tag=f'{action.rsplit(".",1)[-1]}-{filled}-{visible}'
                            appearance={'motion':'off'}
                            if not visible: appearance['showTitle']=False
                            selected='hid:fixture0' if filled else 'unavailable'
                            frame=compare_frames(action,tag,{'deviceId':selected,'deviceIds':[selected],
                                                             'appearance':appearance})
                            assert frame.size==(126,126)
                            save(frame,tag)
                            im.append(frame)
                        assert im[0].crop((0,30,126,126)).tobytes()!=im[1].crop((0,30,126,126)).tobytes(),tag
                # Right alignment uses optical bounds. Keep the last ink at
                # x=117 for one-, two-, and three-digit values and the dash.
                legend_specs = [
                    ('empty',0),('low',7),('middle',58),('full',100),('stale',100),('missing',None),
                ]
                legend = [
                    {'id':f'hid:legend-{tag}','name':'Длинное имя — Bluetooth Keyboard 世界',
                     'level':level,'charging':tag=='full','connected':True,'lastSeen':0,'source':'HID'}
                    for tag,level in legend_specs
                ]
                fixture_path.write_text(json.dumps(legend))
                send_frame(connection, {'event':'keyUp','context':'key-1','action':single,'payload':{}})
                send_frame(connection, {'event':'sendToPlugin','context':'key-1','action':single,'payload':{'request':'devices'}})
                listed = receive_matching('key-1','devices')['devices']
                assert any(d['id']=='hid:legend-stale' and d['level']==100 and d['connected'] for d in listed)
                legend[4]['connected']=False
                fixture_path.write_text(json.dumps(legend))
                send_frame(connection, {'event':'keyUp','context':'key-1','action':single,'payload':{}})

                for title in (True,False):
                    for scale in (75,100,120):
                        for names in [('empty',),('low','full'),('middle','stale','missing'),
                                      ('empty','low','middle','full')]:
                            n=len(names)
                            tag=f'legend-{n}-{scale}-{"on" if title else "off"}'
                            im=compare_frames(overview,tag,{'overviewLayout':'semicircles',
                                'deviceIds':[f'hid:legend-{name}' for name in names],
                                'appearance':{'motion':'off','showTitle':title,'size':scale}})
                            for i, name in enumerate(names):
                                base=(37-i*10) if n>2 else (31-i*17) if title else (34-i*20)
                                baseline=126-base
                                split=9 if n>2 else 17
                                light=lambda x,y: min(im.getpixel((x,y)))>140
                                digits=[x for x in range(90,126) for y in range(baseline-split,baseline+1) if light(x,y)]
                                assert digits and max(digits) in (116,117), (tag,name,max(digits,default=None))
                                names_ink=[x for x in range(17,61) for y in range(baseline-9,baseline+1) if light(x,y)]
                                assert max(names_ink,default=0) >= 40, (tag,name,'name has no usable column')
                            save(im,tag)
                        # A custom foreground and light theme cannot move the right gutter.
                        tag=f'legend-light-{scale}-{"on" if title else "off"}'
                        im=compare_frames(overview,tag,{'overviewLayout':'semicircles',
                            'deviceIds':['hid:legend-full','hid:legend-stale'],
                            'appearance':{'motion':'off','showTitle':title,'size':scale,
                                          'background':'#FFFFFF','foreground':'#DDDDDD'}})
                        for i in range(2):
                            baseline=126-((31-i*17) if title else (34-i*20))
                            positions=[x for x in range(90,126) for y in range(baseline-17,baseline+1)
                                       if max(im.getpixel((x,y)))<180]
                            assert positions and max(positions) in (116,117), tag
                            if scale==120 and not title:
                                # Ink above an ellipsis baseline proves actual name
                                # letters survive the widest stale value.
                                x0 = 26 if i==0 else 18
                                assert any(max(im.getpixel((x,y)))<180 for x in range(x0,39)
                                           for y in range(baseline-8,baseline-5)), (tag,i,'only ellipsis')
                        save(im,tag)
            print('battery native protocol: ok')
    finally:
        process.terminate()
        process.wait(timeout=5)
