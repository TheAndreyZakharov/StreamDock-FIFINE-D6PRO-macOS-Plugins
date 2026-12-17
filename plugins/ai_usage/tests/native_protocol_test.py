#!/usr/bin/env python3
"""Check AI Usage actions and live Codex data with a local WebSocket host."""
import base64
import hashlib
import json
import os
import socket
import struct
import subprocess
from pathlib import Path

bundle = Path(__file__).resolve().parents[1] / 'com.theandreyzakharov.fifine.aiusage.sdPlugin'


def read_frame(connection):
    header = connection.recv(2)
    assert len(header) == 2, 'WebSocket closed early'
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


def write_frame(connection, obj):
    payload = json.dumps(obj).encode()
    header = b'\x81' + (bytes([len(payload)]) if len(payload) < 126 else b'\x7e' + struct.pack('!H', len(payload)))
    connection.sendall(header + payload)


with socket.socket() as server:
    server.bind(('127.0.0.1', 0))
    server.listen(1)
    server.settimeout(8)
    process = subprocess.Popen([
        str(bundle / 'bin/aiusage'), '-port', str(server.getsockname()[1]),
        '-pluginUUID', 'test-plugin', '-registerEvent', 'registerPlugin'
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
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
            for action in ('dual', 'single', 'countdown', 'overview'):
                context = 'key-' + action
                write_frame(connection, {
                    'event': 'willAppear', 'context': context,
                    'action': 'com.theandreyzakharov.fifine.aiusage.' + action,
                    'payload': {'settings': {}}
                })
                while True:
                    message = read_frame(connection)
                    if message['event'] == 'setImage' and message['context'] == context:
                        png = base64.b64decode(message['payload']['image'].split(',', 1)[1])
                        assert png.startswith(b'\x89PNG\r\n\x1a\n')
                        break
            write_frame(connection, {
                'event': 'sendToPlugin', 'context': 'key-dual',
                'action': 'com.theandreyzakharov.fifine.aiusage.dual',
                'payload': {'refresh': True}
            })
            while True:
                message = read_frame(connection)
                if message['event'] == 'sendToPropertyInspector' and message['context'] == 'key-dual':
                    data = message['payload']
                    if data.get('status') == 'Connected':
                        values=[data.get(name) for name in ['shortRemaining','longRemaining']]
                        assert any(isinstance(value,int) for value in values)
                        assert all(value is None or 0 <= value <= 100 for value in values)
                        print('AI Usage native protocol and live limits: ok')
                        break
            if os.environ.get('AI_USAGE_PREVIEW_PATH'):
                write_frame(connection, {
                    'event': 'willAppear', 'context': 'live-preview',
                    'action': 'com.theandreyzakharov.fifine.aiusage.dual',
                    'payload': {'settings': {}}
                })
                while True:
                    message = read_frame(connection)
                    if message['event'] == 'setImage' and message['context'] == 'live-preview':
                        Path(os.environ['AI_USAGE_PREVIEW_PATH']).write_bytes(
                            base64.b64decode(message['payload']['image'].split(',', 1)[1]))
                        break
    finally:
        process.terminate()
        process.wait(timeout=5)
