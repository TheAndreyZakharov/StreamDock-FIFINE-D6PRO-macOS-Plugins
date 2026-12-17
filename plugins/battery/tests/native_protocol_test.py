#!/usr/bin/env python3
"""Exercise the compiled Battery plugin against a minimal local WebSocket host."""
import base64
import hashlib
import json
import os
import socket
import struct
import subprocess
from pathlib import Path

bundle = Path(__file__).resolve().parents[1] / 'com.theandreyzakharov.fifine.battery.sdPlugin'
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


with socket.socket() as server:
    server.bind(('127.0.0.1', 0))
    server.listen(1)
    server.settimeout(8)
    port = server.getsockname()[1]
    process = subprocess.Popen([
        str(binary), '-port', str(port), '-pluginUUID', 'test-plugin',
        '-registerEvent', 'registerPlugin'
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
            assert receive_frame(connection) == {'event': 'registerPlugin', 'uuid': 'test-plugin'}
            send_frame(connection, {
                'event': 'willAppear', 'context': 'key-1',
                'action': 'com.theandreyzakharov.fifine.battery.device',
                'payload': {'settings': {}}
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
            assert isinstance(result['payload']['devices'], list)
            if result['payload']['devices']:
                selected = result['payload']['devices'][0]['id']
                send_frame(connection, {
                    'event': 'sendToPlugin', 'context': 'key-1',
                    'action': 'com.theandreyzakharov.fifine.battery.device',
                    'payload': {'settings': {'deviceId': selected}}
                })
                saved = receive_frame(connection)
                assert saved['event'] == 'setSettings'
                assert saved['payload']['deviceId'] == selected
                updated = receive_frame(connection)
                assert updated['event'] == 'setImage'
                if path := os.environ.get('BATTERY_PREVIEW_PATH'):
                    Path(path).write_bytes(base64.b64decode(updated['payload']['image'].split(',', 1)[1]))
            print('battery native protocol: ok')
    finally:
        process.terminate()
        process.wait(timeout=5)
