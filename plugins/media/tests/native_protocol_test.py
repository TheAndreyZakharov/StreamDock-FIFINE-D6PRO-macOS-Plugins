#!/usr/bin/env python3
"""Check fifteen Media Canvas tiles against a local WebSocket host."""
import base64
import hashlib
import json
import os
import socket
import struct
import subprocess
import tempfile
from pathlib import Path

bundle = Path(__file__).resolve().parents[1] / 'com.theandreyzakharov.fifine.media.sdPlugin'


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


with tempfile.TemporaryDirectory() as isolated, socket.socket() as server:
    server.bind(('127.0.0.1', 0))
    server.listen(1)
    server.settimeout(8)
    process = subprocess.Popen([
        str(bundle / 'bin/media'), '-port', str(server.getsockname()[1]),
        '-pluginUUID', 'test-plugin', '-registerEvent', 'registerPlugin'
    ], env=dict(os.environ,FIFINE_ISOLATED_HOME=isolated), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        connection, _ = server.accept()
        with connection:
            connection.settimeout(12)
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
            hashes = set()
            for row in range(3):
                for column in range(5):
                    index = row * 5 + column
                    context = f'key-{index}'
                    write_frame(connection, {
                        'event': 'willAppear', 'context': context, 'device': 'test-device',
                        'action': 'com.theandreyzakharov.fifine.media.tile',
                        'payload': {'coordinates': {'column': column, 'row': (2,1,0)[row]},
                                    'settings': {'canvasId': 'protocol-test'}}
                    })
                    while True:
                        message = read_frame(connection)
                        if message['event'] == 'setImage' and message['context'] == context:
                            png = base64.b64decode(message['payload']['image'].split(',', 1)[1])
                            assert png.startswith(b'\x89PNG\r\n\x1a\n')
                            hashes.add(hashlib.sha256(png).hexdigest())
                            if index == 0 and (path := os.environ.get('MEDIA_PREVIEW_PATH')):
                                Path(path).write_bytes(png)
                            break
            assert len(hashes) == 15, f'Expected 15 distinct tiles, got {len(hashes)}'
            write_frame(connection, {
                'event': 'sendToPlugin', 'context': 'key-0',
                'action': 'com.theandreyzakharov.fifine.media.tile',
                'payload': {'settings': {'canvasId': 'second-canvas'}}
            })
            while True:
                message = read_frame(connection)
                if message['event'] == 'setSettings' and message['context'] == 'key-0':
                    assert message['payload']['canvasId'] == 'second-canvas'
                    break
            print('media native protocol: ok')
    finally:
        process.terminate()
        process.wait(timeout=5)
