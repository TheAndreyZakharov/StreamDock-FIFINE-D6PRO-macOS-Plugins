#!/usr/bin/env python3
"""Check five Activity Tracker actions against a local WebSocket host."""
import base64
from datetime import date, timedelta
import hashlib
import io
import json
import os
import socket
import sqlite3
import struct
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

bundle = Path(__file__).resolve().parents[1] / 'com.theandreyzakharov.fifine.activity.sdPlugin'
application = 'com.example.FixtureEditor'


def read_frame(connection):
    header = connection.recv(2)
    if len(header) != 2:
        raise AssertionError('WebSocket closed early')
    length = header[1] & 127
    if length == 126:
        length = struct.unpack('!H', connection.recv(2))[0]
    elif length == 127:
        length = struct.unpack('!Q', connection.recv(8))[0]
    mask = connection.recv(4) if header[1] & 128 else None
    payload = bytearray()
    while len(payload) < length:
        chunk = connection.recv(length - len(payload))
        if not chunk: raise EOFError('Short WebSocket frame')
        payload.extend(chunk)
    if mask:
        payload = bytearray(byte ^ mask[index % 4] for index, byte in enumerate(payload))
    return json.loads(payload)


def write_frame(connection, object):
    payload = json.dumps(object).encode()
    if len(payload) < 126:
        header = b'\x81' + bytes([len(payload)])
    else:
        header = b'\x81\x7e' + struct.pack('!H', len(payload))
    connection.sendall(header + payload)


def seed_fixture(home):
    support = home / 'Library/Application Support/FIFINEPluginSuite'
    support.mkdir(parents=True)
    with sqlite3.connect(support / 'activity.sqlite3') as db:
        db.execute('CREATE TABLE activity (day TEXT NOT NULL, bundle TEXT NOT NULL, '
                   'seconds REAL NOT NULL, PRIMARY KEY(day,bundle))')
        db.executemany('INSERT INTO activity VALUES(?,?,?)', [
            ((date.today() - timedelta(days=6 - day)).isoformat(), application, seconds)
            for day, seconds in enumerate([7500, 5700, 3600, 4800, 1200, 6200, 5000])
        ])


def until(connection, event, context, payload_key=None):
    while True:
        message = read_frame(connection)
        if (message['event'], message.get('context')) == (event, context):
            if payload_key is None or payload_key in message['payload']:
                return message['payload']


def image_data(data_url):
    assert data_url.startswith('data:image/png;base64,')
    png = base64.b64decode(data_url.split(',', 1)[1])
    assert png.startswith(b'\x89PNG\r\n\x1a\n')
    image = Image.open(io.BytesIO(png)).convert('RGB')
    assert image.size == (126, 126)
    return png, image


def ink(image, region):
    return sum(max(pixel) > 42 for pixel in image.crop(region).getdata())


with socket.socket() as server, tempfile.TemporaryDirectory(prefix='fifine-activity-') as fixture:
    home = Path(fixture)
    seed_fixture(home)
    server.bind(('127.0.0.1', 0))
    server.listen(1)
    server.settimeout(8)
    process = subprocess.Popen([
        os.environ.get('ACTIVITY_TEST_BINARY', str(bundle / 'bin/activity')), '-port', str(server.getsockname()[1]),
        '-pluginUUID', 'test-plugin', '-registerEvent', 'registerPlugin'
    ], env={**os.environ, 'FIFINE_ISOLATED_HOME': fixture},
       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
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
            assert read_frame(connection) == {'event': 'registerPlugin', 'uuid': 'test-plugin'}
            def event(mode, context, name, payload=None):
                write_frame(connection, {'event': name, 'context': context,
                                         'action': f'com.theandreyzakharov.fifine.activity.{mode}',
                                         'payload': payload or {}})

            def preview(mode, context):
                event(mode, context, 'sendToPlugin', {'requestPreview': True})
                return image_data(until(connection, 'sendToPropertyInspector', context, 'keyPreview')['keyPreview'])

            for mode in ['time', 'application', 'goal', 'graph', 'control']:
                context, other = f'key-{mode}', f'other-{mode}'
                base = {'bundle': application, 'appearance': {'motion': 'off'}, 'targetMinutes': 145}
                event(mode, context, 'willAppear', {'settings': base})
                png, before = image_data(until(connection, 'setImage', context)['image'])
                assert preview(mode, context)[0] == png
                if mode == 'time' and (path := os.environ.get('ACTIVITY_PREVIEW_PATH')):
                    Path(path).write_bytes(png)
                event(mode, other, 'willAppear',
                      {'settings': {**base, 'appearance': {**base['appearance'], 'showTitle': True,
                                                           'showDecoration': True}}})
                assert preview(mode, other)[0] == png, 'default on differs from explicit true'
                custom = {**base['appearance'], 'title': 'FIXTURE TITLE', 'showTitle': False}
                event(mode, context, 'sendToPlugin', {'settings': {'appearance': custom}})
                saved = until(connection, 'setSettings', context)
                assert saved['appearance'] == custom and saved['bundle'] == application
                titleless, after = preview(mode, context)
                assert titleless != png and preview(mode, other)[0] == png, 'not isolated per key'
                if mode == 'goal':
                    assert ink(after, (0, 15, 18, 96)) > ink(before, (0, 15, 18, 96)) + 30, 'ring did not expand'
                elif mode == 'graph':
                    assert ink(after, (5, 38, 45, 54)) > ink(before, (5, 38, 45, 54)) + 30, 'graph did not expand'
                else:
                    assert ink(after, (5, 67, 121, 97)) > ink(before, (5, 67, 121, 97)) + 50, 'body did not grow'
                event(mode, context, 'didReceiveSettings', {'settings': {**saved, 'appearance': {
                    **custom, 'title': 'ANOTHER HIDDEN TITLE'}}})
                assert preview(mode, context)[0] == titleless, 'configured title still visible'
                event(mode, context, 'willDisappear')
                event(mode, context, 'willAppear', {'settings': saved})
                assert preview(mode, context)[0] == titleless, 'persisted layout did not restore'
                if mode == 'application':
                    event(mode, context, 'didReceiveSettings', {'settings': {**saved, 'bundle': ''}})
                    assert preview(mode, context)[0] != titleless, 'empty app prompt missing'
                if mode == 'control':
                    event(mode, context, 'keyUp')
                    assert preview(mode, context)[0] != titleless, 'resume action/status not redrawn'
                    event(mode, context, 'keyUp')
                    assert preview(mode, context)[0] == titleless, 'pause action/status not restored'
                faces = {(True, True): png, (False, True): titleless}
                for titled in [True, False]:
                    bare = {'motion': 'experimental60', 'showDecoration': False, 'showTitle': titled}
                    event(mode, context, 'sendToPlugin', {'settings': {'appearance': bare, 'bundle': application}})
                    saved = until(connection, 'setSettings', context)
                    assert saved['appearance'] == bare and saved['targetMinutes'] == base['targetMinutes']
                    faces[titled, False] = preview(mode, context)[0]
                    event(mode, context, 'willDisappear')
                    event(mode, context, 'willAppear', {'settings': saved})
                    assert preview(mode, context)[0] == faces[titled, False], 'decoration setting not restored'
                assert preview(mode, other)[0] == png, 'decoration changed another key'
                assert len(set(faces.values())) == 4, 'title and decoration did not produce four layouts'
                if mode == 'time':
                    saved.update({'onPress': 'switch', 'periods': ['today', 'lifetime']})
                    event(mode, context, 'didReceiveSettings', {'settings': saved})
                    before_switch = preview(mode, context)[0]
                    event(mode, context, 'keyUp')
                    assert preview(mode, context)[0] != before_switch, 'no-decoration layout lost period switching'
                if mode == 'control':
                    event(mode, context, 'keyUp')
                    assert preview(mode, context)[0] != faces[False, False], 'no-decoration layout lost pause status'
                    event(mode, context, 'keyUp')
                    assert preview(mode, context)[0] == faces[False, False]
                event(mode, other, 'willDisappear')
                event(mode, context, 'willDisappear')
            print('Activity native protocol: five actions, four layouts, persisted settings and tracking controls')
    finally:
        process.terminate()
        process.wait(timeout=5)
