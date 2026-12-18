"""Exercise the actual native entrypoints without user accounts, HID output or audio changes."""
import base64
import hashlib
import json
import os
from pathlib import Path
import socket
import struct
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]


def receive_n(sock, total):
    data = bytearray()
    while len(data) < total:
        chunk = sock.recv(total - len(data))
        if not chunk:
            raise EOFError('Unexpected end of WebSocket frame')
        data += chunk
    return data


def receive(sock):
    header = receive_n(sock, 2)
    length = header[1] & 127
    if length == 126:
        length, = struct.unpack('!H', receive_n(sock, 2))
    elif length == 127:
        length, = struct.unpack('!Q', receive_n(sock, 8))
    assert length <= 4_000_000 and header[0] == 0x81
    mask = receive_n(sock, 4) if header[1] & 128 else None
    data = receive_n(sock, length)
    if mask:
        for index in range(length):
            data[index] ^= mask[index % 4]
    return json.loads(data)


def emit(sock, action, context, event, **payload):
    record = dict(action=action, event=event, context=context, device='unit-host', payload=payload)
    data = json.dumps(record).encode()
    length = bytes([len(data)]) if len(data) < 126 else b'\x7e' + struct.pack('!H', len(data))
    sock.sendall(b'\x81' + length + data)


def d6pro_coordinates(physical_row, physical_column):
    """Actual FIFINE Control Deck payload convention: rows from the bottom."""
    return dict(row=(2, 1, 0)[physical_row], column=physical_column)


def wait(sock, context, event, required=None):
    deadline = time.monotonic() + 8
    while time.monotonic() < deadline:
        message = receive(sock)
        if message.get('event') == event and message.get('context') == context:
            payload = message['payload']
            if not required or required in payload:
                return payload
    raise AssertionError(f'Timed out: {event} / {context}')


def png(value):
    assert value.startswith('data:image/png;base64,')
    data = base64.b64decode(value.split(',', 1)[1], validate=True)
    assert data[:8] == b'\x89PNG\r\n\x1a\n'
    assert struct.unpack('>II', data[16:24]) == (126, 126)
    return data


def handshake(sock):
    sock.settimeout(10)
    handshake = bytearray()
    while not handshake.endswith(b'\r\n\r\n'):
        handshake.extend(receive_n(sock, 1))
        assert len(handshake) < 16000
    key = next(s.split(':', 1)[1].strip() for s in handshake.decode().splitlines()
               if s.lower().startswith('sec-websocket-key:'))
    digest = hashlib.sha1((key + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').encode()).digest()
    accept = base64.b64encode(digest).decode()
    sock.sendall(('HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n'
                  f'Sec-WebSocket-Accept: {accept}\r\n\r\n').encode())
    assert receive(sock) == {'event': 'registerPlugin', 'uuid': 'test-plugin'}



def test(sock, manifest):
    handshake(sock)
    for index, entry in enumerate(manifest['Actions']):
        context = f'key-{index}'
        action = entry['UUID']
        media = action.endswith('.media.tile')
        emit(sock, action, context, 'willAppear', settings={}, coordinates=d6pro_coordinates(0, 0))
        original = png(wait(sock, context, 'setImage')['image'])
        if action.endswith('.imagekey.image'):
            # A still picture has no appearance controls or press binding.
            # The deeper upload and persistence cases run in its own harness.
            emit(sock, action, context, 'keyDown')
            emit(sock, action, context, 'keyUp')
            emit(sock, action, context, 'sendToPlugin', requestPreview=True)
            for _ in range(16):
                event = receive(sock)
                assert event.get('event') not in {'setImage', 'setSettings', 'setState', 'setTitle', 'switchToProfile', 'showOk', 'showAlert'}, event
                preview = event.get('payload', {}).get('keyPreview')
                if event.get('context') == context and preview:
                    assert png(preview) == original, 'Image Key press changed its picture'
                    break
            else:
                raise AssertionError('Image Key did not send a preview after the no-op press')
            emit(sock, action, context, 'willDisappear')
            continue
        appearance = {'background': '#231022', 'accent': '#1ee4aa', 'size': 90}
        settings = {'canvasId': 'wall'} if media else {'appearance': appearance}
        emit(sock, action, context, 'sendToPlugin', settings=settings)
        assert wait(sock, context, 'setSettings') == settings
        emit(sock, action, context, 'didReceiveSettings', settings=settings)
        png(wait(sock, context, 'setImage')['image'])
        if not media:
            emit(sock, action, context, 'sendToPlugin', requestPreview=True)
            preview = wait(sock, context, 'sendToPropertyInspector', 'keyPreview')
            assert original != png(preview['keyPreview']), f'{action}: appearance ignored'
        if action.endswith('.spotify.track'):
            for layout in ('cover','text','combined'):
                emit(sock, action, context, 'keyUp')
                saved = wait(sock, context, 'setSettings')
                assert saved == dict(settings, layout=layout)
                png(wait(sock, context, 'setImage')['image'])
        if action.endswith(('.carousel', '.dual', '.single', '.control', '.count', '.streak', '.tile')):
            emit(sock, action, context, 'keyDown')
            emit(sock, action, context, 'keyUp')
            if not media:
                png(wait(sock, context, 'setImage')['image'])
        emit(sock, action, context, 'willDisappear')
        emit(sock, action, context, 'sendToPlugin', requestPreview=True)
        if media:
            # Drain the already-enqueued inspector status frames before shutdown.
            sock.settimeout(0.3)
            try:
                while True:
                    receive(sock)
            except socket.timeout:
                sock.settimeout(10)


def run(bundle, manifest, home, check=test):
    with socket.socket() as server:
        server.bind(('127.0.0.1', 0))
        server.listen(1)
        server.settimeout(12)
        process = subprocess.Popen([
            str(bundle / manifest['CodePathMac']), '-port', str(server.getsockname()[1]),
            '-pluginUUID', 'test-plugin', '-registerEvent', 'registerPlugin'
        ], env=dict(os.environ, FIFINE_ISOLATED_HOME=home))
        try:
            conn, _ = server.accept()
            with conn:
                check(conn, manifest)
            assert process.wait(timeout=8) == 0, 'plugin did not exit after disconnect'
        finally:
            if process.poll() is None:
                process.terminate()
                process.wait(timeout=5)


if __name__ == '__main__':
    count = 0
    with tempfile.TemporaryDirectory() as home:
        for bundle in sorted((ROOT / 'plugins').glob('*/*.sdPlugin')):
            manifest = json.loads((bundle / 'manifest.json').read_text())
            if 'CodePathMac' in manifest:
                run(bundle, manifest, home)
                count += len(manifest['Actions'])
                print(manifest['Name'], 'OK', flush=True)
        subprocess.run(['python3', str(ROOT / 'plugins/media/tests/native_protocol_test.py')],
                       env=dict(os.environ, FIFINE_ISOLATED_HOME=home), check=True, timeout=30)
    assert count == 39
    print(f'{count} native actions: registration, 126x126 PNGs, settings or static no-op, previews and host loss OK')
