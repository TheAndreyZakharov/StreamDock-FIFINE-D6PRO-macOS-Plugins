"""Measure the actual PNG stream, never a mock renderer or a USB transfer rate."""
import argparse
import io
import json
import os
from pathlib import Path
import select
import tempfile
import time

from PIL import Image
from protocol import ROOT, run, emit, receive, png, handshake


def collect(sock, seconds):
    start = time.monotonic()
    deadline = start + seconds
    stream = []
    while select.select([sock], [], [], max(0, deadline - time.monotonic()))[0]:
        event = receive(sock)
        if time.monotonic() >= deadline:
            break
        if event['event'] == 'setImage':
            stream.append((time.monotonic()-start, event['context'], png(event['payload']['image'])))
    return stream


def test(sock, manifest):
    handshake(sock)
    group = manifest['Actions'][0]['UUID'].split('.')[-2]
    # Only unconfigured or local, isolated states are eligible for visual examples.
    chosen = dict(activity='control',audio='selectInput',media='tile',rgb='effect',system='metric')
    for entry in manifest['Actions']:
        action = entry['UUID']
        key = action.rsplit('.',1)[1]
        settings = {}
        preview = args.preview and chosen.get(group)==key
        if group=='system' and key=='metric':
            settings['metric']='cores'
        emit(sock, action, key, 'willAppear', settings=settings, coordinates={'row':1,'column':2})
        duration = 4.1 if preview else (1.1 if args.slow else 0.55)
        stream = [(t, data) for t, context, data in collect(sock,duration) if context==key]
        assert stream, 'No frame: ' + action
        frame = Image.open(io.BytesIO(stream[0][1])).convert('RGB')
        assert all(frame.getpixel(pt)==(0,0,0) for pt in ((0,0),(0,125),(125,0),(125,125))), action
        if group=='imagekey':
            assert len(stream)==1, 'Static Image Key sent a cosmetic frame'
        elif action=='com.theandreyzakharov.fifine.aiusage.countdown':
            # The clocks redraw for real changes, not a decorative emblem.
            assert len(stream)==1, 'Codex Countdown sent a cosmetic frame'
            emit(sock, action, key, 'didReceiveSettings', settings={
                'layout':'semicircles', 'appearance':{'motion':'experimental60'}
            })
            layout_frames = [data for _, context, data in collect(sock,duration) if context==key]
            assert len(layout_frames)==1 and layout_frames[0]!=stream[0][1], \
                'Codex Countdown must render the new layout once, without decorative frames'
        elif not args.reduced:
            assert len(set(data for t,data in stream)) >= 2, 'No motion: ' + action
        elif group=='audio' and key=='selectInput':
            assert len(set(data for _,data in stream))==1, 'Motion while reduced'
        assert len(stream) <= duration*10+5, (action,len(stream))
        if preview:
            recordings[group]=stream
        emit(sock,action,key,'willDisappear')
    collect(sock,0.12)
    assert not collect(sock,0.25), 'Late frame after hide: '+group
    if group=='rgb':
        action=next(a['UUID'] for a in manifest['Actions'] if a['UUID'].endswith('.preset'))
        settings={'color':'#ff0000','effect':'solid','brightness':65,'appearance':{'accent':'#0000ff','motion':'fluid'}}
        emit(sock,action,'red','willAppear',settings=settings)
        frames=[Image.open(io.BytesIO(data)).convert('RGB') for _,key,data in collect(sock,1.2) if key=='red']
        assert frames and len(frames)<=21
        if not args.reduced and not args.slow:
            assert len(frames)>=13, ('smooth preset',len(frames))
            changes=0
            for before,after in zip(frames[0].getdata(),frames[-1].getdata()):
                if before!=after:
                    changes+=1
                    assert max(before[1:]+after[1:])<=3, ('glow not red',before,after)
            assert changes>20
        emit(sock,action,'red','willDisappear')
        print('RGB preset: matching hue and smooth preview',len(frames),'frames / 1.2s')
    if group=='audio':
        action=next(a['UUID'] for a in manifest['Actions'] if a['UUID'].endswith('.selectInput'))
        for i in range(15):
            emit(sock,action,str(i),'willAppear',settings={})
        collect(sock,0.25)
        stream=collect(sock,2.1)
        recipients={key for _,key,_ in stream}
        assert len(stream)<=69, ('15-key budget exceeded',len(stream))
        if not args.reduced:
            assert len(recipients)==15, 'Starved key'
        for i in range(15):
            emit(sock,action,str(i),'willDisappear')
        collect(sock,0.16)
        assert not collect(sock,0.24)
        for i in range(15):
            emit(sock,action,str(i),'willAppear',settings={'appearance':{'motion':'fluid'}})
        collect(sock,0.23)
        fluid=collect(sock,2.1)
        assert len(fluid)<=68, ('15-key smooth budget exceeded',len(fluid))
        if not args.reduced:
            assert len({key for _,key,_ in fluid})==15, 'Starved smooth key'
        for i in range(15):
            emit(sock,action,str(i),'willDisappear')
        collect(sock,0.18)
        assert not collect(sock,0.24)
        print('15 visible smooth keys:',len(fluid),'updates / 2.1s')
        for mode,hz in [('adaptive30',30),('experimental60',60)]:
            settings={'appearance':{'motion':mode}}
            emit(sock,action,'fast','willAppear',settings=settings)
            collect(sock,0.18)
            shots=collect(sock,1.25)
            assert len(shots)<=hz*1.25+2, (mode,len(shots),'per-key ceiling')
            if not args.reduced and not args.slow:
                assert len(shots)>=hz*0.60, (mode,len(shots),'new mode not active')
            if args.reduced: assert not shots
            if args.slow: assert len(shots)<=4
            print('%s: %.1f host images/s over 1.25s'%(mode,len(shots)/1.25),flush=True)
            emit(sock,action,'fast','willDisappear')
            for i in range(15):
                emit(sock,action,str(i),'willAppear',settings=settings)
            collect(sock,0.25)
            busy=collect(sock,2.1)
            ceiling=10 if args.slow else 60
            assert len(busy)<=ceiling*2.1+4,(mode,len(busy),'aggregate')
            if not args.reduced: assert len({key for _,key,_ in busy})==15,(mode,'starvation')
            for i in range(15): emit(sock,action,str(i),'willDisappear')
            collect(sock,0.16)
            assert not collect(sock,0.2),(mode,'hidden frames')
            print('%s: %d actual PNGs across 15 keys in 2.1s'%(mode,len(busy)),flush=True)
        emit(sock,action,'still','willAppear',settings={'appearance':{'motion':'off'}})
        assert len(collect(sock,0.45))==1
        emit(sock,action,'still','willDisappear')
        emit(sock,action,'bare','willAppear',settings={'appearance':{
            'motion':'experimental60','showTitle':False,'showDecoration':False
        }})
        initial = collect(sock,0.3)
        assert any(key=='bare' for _,key,_ in initial), 'Hidden decoration also suppressed the face'
        assert not any(key=='bare' for _,key,_ in collect(sock,0.45)), 'Hidden decoration still sends cosmetic frames'
        emit(sock,action,'bare','willDisappear')
        emit(sock,action,'gentle','willAppear',settings={'appearance':{'motion':'slow'}})
        total = len(collect(sock,1.2))
        assert 1 <= total <= 4
        if not args.reduced:
            assert total >= 2
        emit(sock,action,'gentle','willDisappear')
        print('15 visible keys: %d updates / 2.1s, motion off and disappear OK'%len(stream))
    print('LCD frames:',group,len(manifest['Actions']),'OK',flush=True)


def preview_gif(destination):
    # Presentation-only layout of actual captured setImage PNGs; no invented key values.
    weather=Path(os.environ['FIFINE_TEST_WEATHER_FRAMES'])
    recordings['weather']=[(i/10,(weather/f'{i}.png').read_bytes()) for i in range(40)]
    board = []
    order = ['activity','audio','system','weather','rgb','media']
    for index in range(40):
        frame=Image.new('RGB',(414,279),(18,20,22))
        for offset,key in enumerate(order):
            samples=recordings[key]
            data=min(samples,key=lambda pair:abs(pair[0]-index/10))[1]
            tile=Image.open(io.BytesIO(data)).convert('RGB')
            frame.paste(tile,(9+135*(offset%3),9+135*(offset//3)))
        board.append(frame.resize((828,558),getattr(Image,'Resampling',Image).LANCZOS))
    board[0].save(destination,save_all=True,append_images=board[1:],duration=100,loop=0)


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--preview',type=Path)
    parser.add_argument('--slow',action='store_true',help='Low Power Mode sampling window')
    parser.add_argument('--reduced',action='store_true',help='Do not require motion with Reduce Motion on')
    args=parser.parse_args()
    recordings={}
    with tempfile.TemporaryDirectory() as home:
        for bundle in sorted((ROOT/'plugins').glob('*/*.sdPlugin')):
            manifest=json.loads((bundle/'manifest.json').read_text())
            if 'CodePathMac' in manifest:
                run(bundle,manifest,home,test)
    if args.preview:
        preview_gif(args.preview)
    print('39 native LCD states: static Image Key and Codex Countdown, bounded animation and hidden-key cleanup OK')
