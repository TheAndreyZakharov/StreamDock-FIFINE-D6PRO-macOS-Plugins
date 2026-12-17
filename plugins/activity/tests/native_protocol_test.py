#!/usr/bin/env python3
"""Check five Activity Tracker actions against a local WebSocket host."""
import base64
import hashlib
import json
import os
import socket
import struct
import subprocess
from pathlib import Path

bundle = Path(__file__).resolve().parents[1] / 'com.theandreyzakharov.fifine.activity.sdPlugin'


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


with socket.socket() as server:
    server.bind(('127.0.0.1', 0))
    server.listen(1)
    server.settimeout(8)
    process = subprocess.Popen([
        str(bundle / 'bin/activity'), '-port', str(server.getsockname()[1]),
        '-pluginUUID', 'test-plugin', '-registerEvent', 'registerPlugin'
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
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
            for mode in ['time', 'application', 'goal', 'graph', 'control']:
                context = f'key-{mode}'
                write_frame(connection, {
                    'event': 'willAppear', 'context': context,
                    'action': f'com.theandreyzakharov.fifine.activity.{mode}',
                    'payload': {'settings': {'bundle': 'com.apple.Safari'}}
                })
                while True:
                    image = read_frame(connection)
                    if image['event'] == 'setImage' and image['context'] == context:
                        break
                png = base64.b64decode(image['payload']['image'].split(',', 1)[1])
                assert png.startswith(b'\x89PNG\r\n\x1a\n')
                if mode == 'time' and (path := os.environ.get('ACTIVITY_PREVIEW_PATH')):
                    Path(path).write_bytes(png)
            write_frame(connection, {
                'event': 'sendToPlugin', 'context': 'key-application',
                'action': 'com.theandreyzakharov.fifine.activity.application',
                'payload': {'settings': {'bundle': 'com.apple.Safari'}}
            })
            while True:
                response = read_frame(connection)
                if response['event'] == 'setSettings':
                    assert response['payload']['bundle'] == 'com.apple.Safari'
                    break
            print('activity native protocol: ok')
    finally:
        process.terminate()
        process.wait(timeout=5)
