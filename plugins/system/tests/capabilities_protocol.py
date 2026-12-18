#!/usr/bin/env python3
"""StreamDock loopback: discovered, missing, zero and returning System readings."""
import io
import json
from pathlib import Path
import sys
import tempfile

from PIL import Image, ImageChops

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / 'tests'))
from protocol import emit, handshake, png, receive, run

bundle = Path(sys.argv[1])
source, = Path(__file__).resolve().parents[1].glob('*.sdPlugin')
manifest = json.loads((source / 'manifest.json').read_text())
actions = {action['UUID'].rsplit('.', 1)[1]: action['UUID'] for action in manifest['Actions']}
appearance = {'motion': 'off'}


def update(**readings):
    temporary = home / 'replacement.json'
    temporary.write_text(json.dumps(readings))
    temporary.replace(home / 'system-fixture.json')


def check(sock, _manifest):
    handshake(sock)
    saves = []

    def call(mode, context, event, **payload):
        emit(sock, actions[mode], context, event, **payload)

    def wait(context, event, field=None):
        while True:
            message = receive(sock)
            if message['event'] == 'setSettings':
                saves.append(message['payload'])
            if (message['context'] == context and message['event'] == event
                    and (field is None or field in message['payload'])):
                return message['payload']

    def appear(mode, context, **settings):
        call(mode, context, 'willAppear', settings=dict(settings, appearance=appearance))

    def status(mode, context):
        call(mode, context, 'sendToPlugin', request='metrics')
        return wait(context, 'sendToPropertyInspector', 'availableMetrics')

    def image(mode, context):
        call(mode, context, 'sendToPlugin', requestPreview=True)
        return png(wait(context, 'sendToPropertyInspector', 'keyPreview')['keyPreview'])

    def stop(mode, context):
        call(mode, context, 'willDisappear')

    appear('metric', 'temp', metric='cpuTemp')
    cold = status('metric', 'temp')
    assert 'cpu' not in cold['liveMetrics'], cold  # Counter needs a second sample.
    assert 'cpuTemp' not in cold['availableMetrics'], cold
    assert {'ram', 'thermal', 'charging', 'download', 'upload'} <= set(cold['liveMetrics']), cold
    no_temp = image('metric', 'temp')

    appear('graph', 'gpu-graph', metric='gpu', samples=5)
    no_graph = image('graph', 'gpu-graph')
    assert 'gpu' not in status('graph', 'gpu-graph')['availableMetrics']

    appear('metric', 'network', metric='download', interface='en42')
    unavailable = status('metric', 'network')
    assert 'en0' in unavailable['interfaces'] and 'download' not in unavailable['availableMetrics']
    offline_network = image('metric', 'network')
    appear('metric', 'network-zero', metric='download', interface='en0')
    assert offline_network != image('metric', 'network-zero')  # Zero on en0 isn't missing en42.

    overview = ['cpuTemp', 'ram', 'gpu', 'thermal', 'charging', 'download']
    appear('overview', 'overview', metrics=overview)
    appear('overview', 'reference', metrics=['ram', 'thermal', 'charging', 'download'])
    first_overview = image('overview', 'overview')
    assert first_overview == image('overview', 'reference')  # Missing rows do not take slots.
    appear('overview', 'nothing', metrics=['cpuTemp'])
    appear('overview', 'empty', metrics=[])
    assert image('overview', 'nothing') == image('overview', 'empty')

    carousel = ['cpuTemp', 'ram', 'gpu', 'thermal']
    appear('carousel', 'carousel', metrics=carousel)
    appear('carousel', 'ram', metrics=['ram'])
    appear('carousel', 'thermal', metrics=['thermal'])
    appear('carousel', 'missing', metrics=['cpuTemp'])
    appear('carousel', 'empty-carousel', metrics=[])
    assert image('carousel', 'missing') == image('carousel', 'empty-carousel')
    assert image('carousel', 'carousel') == image('carousel', 'ram')
    call('carousel', 'carousel', 'keyUp')
    assert image('carousel', 'carousel') == image('carousel', 'thermal')
    assert not saves

    # Trigger the real collector through a keyUp, while the real Inspector
    # subscription receives a pushed capability update without another request.
    warm = dict(basic, cpu=[35], cpuTemp=[51.4], gpu=[11, 0, 81, 36, 75])
    call('metric', 'temp', 'propertyInspectorDidAppear')
    wait('temp', 'sendToPropertyInspector', 'availableMetrics')
    update(**warm)
    call('metric', 'temp', 'keyUp')
    new = wait('temp', 'sendToPropertyInspector', 'liveMetrics')
    assert {'cpu', 'cpuTemp', 'gpu'} <= set(new['liveMetrics']), new
    assert image('metric', 'temp') != no_temp
    assert image('graph', 'gpu-graph') != no_graph
    assert image('overview', 'overview') != first_overview
    assert image('carousel', 'carousel') == image('carousel', 'thermal')  # No jump on return.
    call('carousel', 'carousel', 'keyUp')
    appear('carousel', 'cpu-temp', metrics=['cpuTemp'])
    assert image('carousel', 'carousel') == image('carousel', 'cpu-temp')
    assert not saves

    update(**basic)
    call('metric', 'temp', 'keyUp')
    missing = wait('temp', 'sendToPropertyInspector', 'liveMetrics')
    assert {'cpuTemp', 'gpu'} <= set(missing['availableMetrics']), missing
    assert not {'cpuTemp', 'gpu'} & set(missing['liveMetrics']), missing
    assert image('metric', 'temp') != no_temp  # Previously seen: no current data, not not-exposed.
    transient_graph = image('graph', 'gpu-graph')
    assert transient_graph != no_graph  # Same distinction.
    def plot(raw):
        return Image.open(io.BytesIO(raw)).convert('RGB').crop((0, 0, 126, 103))
    assert ImageChops.difference(plot(no_graph), plot(transient_graph)).getbbox() is None  # No stale plot.
    assert image('overview', 'overview') == first_overview
    assert image('carousel', 'carousel') == image('carousel', 'ram')
    assert image('metric', 'network') == offline_network
    assert not saves

    for mode, context, expected in [('metric', 'temp', {'metric':'cpuTemp'}),
                                    ('metric', 'network', {'metric':'download', 'interface':'en42'}),
                                    ('graph', 'gpu-graph', {'metric':'gpu', 'samples':5}),
                                    ('overview', 'overview', {'metrics':overview}),
                                    ('carousel', 'carousel', {'metrics':carousel})]:
        call(mode, context, 'sendToPlugin', settings={'appearance': appearance})
        assert wait(context, 'setSettings') == dict(expected, appearance=appearance)
        stop(mode, context)
        appear(mode, context, **expected)
        assert 'cpuTemp' not in status(mode, context)['liveMetrics']
    print('System SDK capabilities: zero/false, absent/returning sensors, no stale graph, unavailable network, saved slots and reconnect passed.')


basic = {'ram':[42], 'thermal':[0], 'charging':[0], 'download.en0':[0], 'upload.en0':[0]}
with tempfile.TemporaryDirectory(prefix='fifine-system-capabilities-') as scratch:
    home = Path(scratch)
    update(**basic)
    run(bundle, manifest, home, check)
