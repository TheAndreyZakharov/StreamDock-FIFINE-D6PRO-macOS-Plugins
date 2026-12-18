#!/usr/bin/env python3
"""Native 126px decoration/title test for every System, Battery and Audio action."""
import io
import json
from pathlib import Path
import plistlib
import socket
import sys
import tempfile
import time

from PIL import Image, ImageChops

root = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(root / 'tests'))
from protocol import emit, handshake, png, receive, run, wait

systems = [
    ('metric', {'metric':'cpu'}), ('metric', {'metric':'cpuTemp'}),
    ('overview', {}), ('overview', {'metrics':[]}),
    ('graph', {'metric':'cpu'}), ('graph', {'metric':'gpuTemp'}),
    ('carousel', {'metrics':['cpu','ram']}), ('carousel', {'metrics':['cpuTemp']}),
]
battery_ids = ['hid:'+name for name in ['keyboard','mouse','headphones','controller','offline']]
batteries = [
    ('device', {'deviceId':battery_ids[0]}), ('device', {'deviceId':battery_ids[-1]}),
    ('carousel', {'deviceIds':battery_ids}), ('overview', {'deviceIds':battery_ids[:3]}),
    *[('overview', {'overviewLayout':layout,'deviceIds':battery_ids[:4]})
      for layout in ['rings','bars','concentric','semicircles']],
]
pair = {'headphonesUID':'phones','speakersUID':'speakers'}
audio = [
    ('selectInput', {'uid':'mic'}), ('selectOutput', {'uid':'phones'}),
    ('selectOutput', {'uid':'missing'}), ('cycleOutput', {'cycleKind':'input'}),
    ('cycleOutput', {'cycleKind':'output'}), ('toggleOutput', pair),
    ('toggleOutput', {'headphonesUID':'speakers','speakersUID':'phones'}),
    ('profile', {'profileName':'Studio preset','outputUID':'speakers'}),
    ('lockInput', {'uid':'mic'}), ('status', {}),
]


def populate(path, plugin):
    if plugin == 'system':
        (path / 'system-fixture.json').write_text(json.dumps({
            'cpu':[25, 71, 38, 90, 52], 'ram':[45, 48, 42], 'diskFree':[134], 'download.en0':[0]
        }))
    elif plugin == 'battery':
        # All synthetic; no Bluetooth, HID or power-source polling in this mode.
        (path / 'battery-accessory-fixture.xml').write_bytes(plistlib.dumps([]))
        devices = [
            dict(id=ident,name=name,level=level,charging=charging,connected=True,lastSeen=0,kind=name)
            for ident,name,level,charging in zip(battery_ids,['keyboard','mouse','headphones','controller'],
                                                  [63, 14, 0, 100],[False, False, False, True])
        ]
        (path / 'battery-hid-fixture.json').write_text(json.dumps(devices))
        support = path / 'Library/Application Support/FIFINEPluginSuite'
        support.mkdir(parents=True)
        old = dict(id=battery_ids[-1],name='Old keyboard',level=45,charging=False,connected=False,lastSeen=0)
        (support / 'battery-devices.json').write_text(json.dumps({old['id']:old}))
    else:
        devices = [
            dict(uid=uid,name=name,input=inp,output=not inp,transport=0,isDefaultInput=inp,
                 isDefaultOutput=active,isDefaultSystemOutput=active)
            for uid,name,inp,active in [('phones','Very long headphone name',False,True),
                                        ('speakers','Studio speakers',False,False),('mic','Podcast microphone',True,False)]
        ]
        (path / 'audio-fixture.json').write_text(json.dumps(devices))


def compare(plugin, cases):
    source, = (root / 'plugins' / plugin).glob('*.sdPlugin')
    manifest = json.loads((source/'manifest.json').read_text())
    actions = {a['UUID'].rsplit('.',1)[1]:a['UUID'] for a in manifest['Actions']}
    assert set(actions) == {a for a,_ in cases}
    bundle = Path(sys.argv[1]) if plugin == 'system' else source

    def check(sock, _manifest):
        handshake(sock)

        def shots(action, key, change=None):
            if change is not None:
                emit(sock, action,key,'didReceiveSettings',settings=change)
            emit(sock,action,key,'sendToPlugin',requestPreview=True)
            body = wait(sock,key,'sendToPropertyInspector','keyPreview')
            return Image.open(io.BytesIO(png(body['keyPreview']))).convert('RGB')

        def different(a,b,area=None):
            if area: a,b = a.crop(area), b.crop(area)
            return ImageChops.difference(a,b).getbbox() is not None

        for i, (name, settings) in enumerate(cases):
            action, key = actions[name],f'{plugin}-{i}'
            style = {'motion':'off','title':'VISIBLE','size':120,'stroke':8}
            config = dict(settings,appearance=style)
            emit(sock,action,key,'willAppear',settings=config)
            default = shots(action,key)
            assert not different(default, shots(action,key,dict(config,appearance=dict(style,showDecoration=True,showTitle=True))))
            assert not different(default, shots(action,key,dict(config,appearance=dict(style,showDecoration=0))))
            pictures = {}
            for title,decor in [(True,True),(False,True),(True,False),(False,False)]:
                current = dict(style,showTitle=title,showDecoration=decor)
                frame = shots(action,key,dict(config,appearance=current))
                pictures[title,decor] = frame
                for edge in ((0,0,126,1),(0,125,126,126),(0,0,1,126),(125,0,126,126)):
                    assert frame.crop(edge).getbbox() is None,(plugin,name,settings,title,decor,edge)
                top = frame.crop((0,0,126,18))
                if title: assert top.getbbox() is not None, (plugin,name,settings,'title missing')
                if not title and not decor and (plugin == 'audio' or plugin == 'battery' and 'overviewLayout' not in settings):
                    assert top.getbbox() is None, (plugin,name,settings,'top should be free')
            for title in (True,False):
                assert different(pictures[title,True],pictures[title,False],(0,18,126,115)), (
                    plugin,name,settings,title,'decoration off did not let content reflow')
            for decor in (True,False):
                assert different(pictures[True,decor],pictures[False,decor],(0,0,126,18)), (plugin,name,decor)
            if plugin == 'system' and settings.get('metric') == 'cpu' and name == 'metric':
                # Static reading bar: measured 52%, track still the full width.
                bar = pictures[False,False]
                assert bar.getpixel((30,83))[2] > 150
                assert 10 < bar.getpixel((100,83))[2] < 100
            if plugin == 'system' and name == 'graph' and settings.get('metric') == 'cpu':
                pixels = pictures[False,False].crop((5,58,120,106))
                assert any(b>130 and b>r+45 for r,_,b in pixels.getdata())
            if plugin == 'battery' and 'overviewLayout' in settings:
                def colored(frame):
                    return {(i,r,g,b) for i,(r,g,b) in enumerate(frame.getdata()) if max(r,g,b)-min(r,g,b)>50}
                for title in (True,False):
                    chart = colored(pictures[title,True])
                    simplified = colored(pictures[title,False])
                    # Enlarged antialiased digits may touch an edge pixel; the
                    # geometry and color of the charged arcs themselves stay put.
                    assert len(chart)>100 and len(chart & simplified) >= .95 * len(chart | simplified), (
                        settings,'charge color/geometry lost',len(chart),len(simplified),len(chart & simplified))
            if plugin == 'audio' and name == 'toggleOutput':
                assert pictures[False,False].crop((4,88,122,105)).getbbox() is not None, 'active role text missing'
            if plugin == 'battery' and name == 'device' and settings.get('deviceId') == battery_ids[0]:
                assert pictures[False,False].getpixel((40,87)) != pictures[False,False].getpixel((106,87))

            current = dict(style,showTitle=False,showDecoration=False,motion='adaptive30')
            emit(sock,action,key,'sendToPlugin',settings={'appearance':current})
            saved = wait(sock,key,'setSettings')
            assert saved == dict(config,appearance=current)
            assert not different(pictures[False,False], shots(action,key))
            # A distinct key in the same instance still gets both visuals.
            neighbor = key + '-neighbor'
            emit(sock,action,neighbor,'willAppear',settings=config)
            assert not different(default,shots(action,neighbor))
            emit(sock,action,neighbor,'willDisappear')
            emit(sock,action,key,'willDisappear')
            emit(sock,action,key,'willAppear',settings=saved)
            assert not different(pictures[False,False], shots(action,key))
            emit(sock,action,key,'willDisappear')

        # Force an animation mode but leave both status and data visible.
        name, settings = cases[0]
        ctx = 'no-motion'; action = actions[name]
        emit(sock,action,ctx,'willAppear',settings=dict(settings,appearance={'motion':'experimental60','showDecoration':False}))
        first = wait(sock,ctx,'setImage')['image']
        deadline = time.monotonic()+0.45
        while time.monotonic()<deadline:
            sock.settimeout(max(0.01,deadline-time.monotonic()))
            try: message = receive(sock)
            except socket.timeout: break
            if message.get('context') == ctx and message['event']=='setImage':
                assert first == message['payload']['image'],(plugin,'hidden decoration still animated')
        sock.settimeout(10)
        emit(sock,action,ctx,'willDisappear')

    with tempfile.TemporaryDirectory(prefix=f'fifine-{plugin}-decoration-') as tmp:
        populate(Path(tmp),plugin)
        run(bundle,manifest,tmp,check)
    print(f'{plugin}: {len(cases)} synthetic 126px decoration/title combinations, persistence and motion gate passed.')


for name, cases in [('system',systems),('battery',batteries),('audio',audio)]:
    if len(sys.argv)==2 or name in sys.argv[2:]:
        compare(name,cases)
