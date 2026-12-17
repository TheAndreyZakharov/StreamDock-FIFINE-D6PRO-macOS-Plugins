#!/usr/bin/env python3
"""Render per-key title states through the plugin's real WebSocket entrypoint."""
import io
import json
import os
from pathlib import Path
import sys
import tempfile

from PIL import Image, ImageChops

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / 'tests'))
from protocol import emit, handshake, png, run, wait

bundle, = Path(__file__).resolve().parents[1].glob('*.sdPlugin')
manifest = json.loads((bundle / 'manifest.json').read_text())
actions = {item['UUID'].rsplit('.',1)[1]:item['UUID'] for item in manifest['Actions']}

fixture_name = 'audio-fixture.json'
fixture = [
    dict(uid='headphones',name='A very long studio headphone device',input=False,output=True,transport=0,
         isDefaultInput=False,isDefaultOutput=True,isDefaultSystemOutput=True),
    dict(uid='speakers',name='Studio Speakers',input=False,output=True,transport=0,
         isDefaultInput=False,isDefaultOutput=False,isDefaultSystemOutput=False),
    dict(uid='mic',name='Desktop Microphone',input=True,output=False,transport=0,
         isDefaultInput=True,isDefaultOutput=False,isDefaultSystemOutput=False),
]
pair = {'headphonesUID':'headphones','speakersUID':'speakers'}
cases = [
    ('selectInput',{'uid':'mic'}),('selectInput',{}),
    ('selectOutput',{'uid':'headphones','glyphOverrides':{'headphones':'headphones'}}),('selectOutput',{'uid':'disconnected'}),
    ('cycleOutput',{'cycleKind':'output'}),('cycleOutput',{'cycleKind':'input'}),('cycleOutput',{'cycleKind':'systemOutput'}),
    ('toggleOutput',pair),('toggleOutput',dict(pair,headphonesUID='speakers',speakersUID='headphones')),
    ('toggleOutput',dict(pair,speakersUID='missing')),('toggleOutput',{}),
    ('profile',{'outputUID':'headphones','profileName':'Studio preset'}),('profile',{}),
    ('lockInput',{'uid':'mic'}),('lockInput',{}),
    ('status',{}),
]


def check(sock, _manifest):
    handshake(sock)

    def frame(key, source='setImage', field='image'):
        return Image.open(io.BytesIO(png(wait(sock, key, source, field)[field]))).convert('RGB')

    def equal(a, b):
        return ImageChops.difference(a, b).getbbox() is None

    assert set(actions) == {name for name, _ in cases}
    for index, (name, settings) in enumerate(cases):
        action = actions[name]
        key, neighbor = f'key-{index}', f'neighbor-{index}'
        style = {'motion':'off', 'size':120, 'stroke':8}
        original = dict(settings,appearance=style)
        emit(sock, action, key, 'willAppear', settings=original)
        default = frame(key)
        emit(sock, action, neighbor, 'willAppear', settings=original)
        assert equal(default,frame(neighbor))
        emit(sock, action, key, 'didReceiveSettings', settings=dict(original,appearance=dict(style,showTitle=True)))
        assert equal(default, frame(key)), (name, 'default is not title-on')
        emit(sock, action, key, 'didReceiveSettings', settings=dict(original,appearance=dict(style,showTitle=True,title='CUSTOM')))
        assert not equal(default, frame(key)), (name, 'title-on missing')

        hide = dict(style,showTitle=False,title='CUSTOM')
        emit(sock, action, key, 'sendToPlugin', settings={'appearance':hide})
        saved = wait(sock, key, 'setSettings')
        assert saved == dict(original,appearance=hide)
        hidden = frame(key)
        if capture := os.environ.get('FIFINE_TITLE_FRAMES'):
            output = Path(capture); output.mkdir(parents=True,exist_ok=True)
            for tag, im in [('on',default),('off',hidden)]:
                im.save(output / f'{bundle.stem.split(".")[-1]}-{index:02d}-{name}-{tag}.png')
        assert not equal(default.crop((5,30,121,116)),hidden.crop((5,30,121,116))), (name, 'did not reflow')
        # No content is drawn into the clipping border, even at 120%.
        for edge in ((0,0,126,1),(0,125,126,126),(0,0,1,126),(125,0,126,126)):
            assert hidden.crop(edge).getbbox() is None, (name, edge)
        emit(sock, action, key, 'sendToPlugin', requestPreview=True)
        assert equal(hidden,frame(key,'sendToPropertyInspector','keyPreview'))
        emit(sock, action, neighbor, 'sendToPlugin', requestPreview=True)
        assert equal(default,frame(neighbor,'sendToPropertyInspector','keyPreview'))
        emit(sock, action, key, 'didReceiveSettings', settings=dict(original,appearance=dict(hide,title='OTHER')))
        assert equal(hidden,frame(key)), (name, 'hidden custom title still painted')
        emit(sock, action, key, 'willDisappear')
        emit(sock, action, key, 'willAppear', settings=saved)
        assert equal(hidden,frame(key)), (name, 'saved appearance did not survive reconnect')
        emit(sock, action, key, 'willDisappear')
        emit(sock, action, neighbor, 'willDisappear')


with tempfile.TemporaryDirectory() as home:
    (Path(home) / fixture_name).write_text(json.dumps(fixture))
    run(bundle, manifest, home, check)
print(f'{manifest["Name"]}: {len(cases)} native title/reflow/preview/persistence cases passed.')
