"""Measure logical GIF/video walls at the receiving host, not at the USB panel."""
import argparse
import hashlib
import io
import json
from pathlib import Path
import select
import shutil
import statistics
import subprocess
import tempfile
import time

from PIL import Image, ImageDraw
from protocol import ROOT, d6pro_coordinates, emit, handshake, png, receive, run

ORDER = [9, 2, 13, 6, 0, 8, 1, 3, 5, 12, 11, 7, 4, 10, 14]


def authored(n):
    palette = [value for i in range(256) for value in ((19+13*i)%256,(91+29*i)%256,(51+47*i)%256)]
    image=Image.new('P',(630,378),n)
    image.putpalette(palette)
    draw=ImageDraw.Draw(image)
    for key in range(15):
        x, y=key%5*126,key//5*126
        draw.rectangle((x+3,y+2,x+key+21,y+25),fill=32+key)
        draw.rectangle((x+11+n,y+50,x+29+n,y+67),fill=64+key)
    draw.line((0,10+6*n,629,280-4*n),fill=90,width=3)
    return image


def read_for(sock, seconds):
    deadline=time.monotonic()+seconds
    result=[]
    while time.monotonic()<deadline and select.select([sock],[],[],max(0,deadline-time.monotonic()))[0]:
        m=receive(sock)
        # Timestamp on message receipt, before any PNG decoding or reassembly.
        stamp=time.monotonic()
        if m['event']=='setImage':
            result.append((stamp,int(m['context'][1:]),m['payload']['image']))
    return result


def tile_image(value):
    return Image.open(io.BytesIO(png(value))).convert('RGB')


def digest(image):
    return hashlib.sha256(image.tobytes()).digest()


def receive_walls(events, references, label):
    lookup={digest(im):i for i,im in enumerate(references)}
    current=[]
    samples=[]
    for event in events:
        t, key, value=event
        if not samples and not current and key!=0: continue  # collection began partway through an older batch
        assert not (key==0 and current),(label,'abandoned partial board',len(current))
        assert key==len(current),(label,'interleaved or missing tile',key,[k for _,k,_ in current])
        current.append(event)
        if len(current)!=15: continue
        board=Image.new('RGB',(630,378))
        for _,index,image in current:
            board.paste(tile_image(image),(index%5*126,index//5*126))
        h=digest(board)
        assert h in lookup,(label,'assembled board does not match any complete source frame',h.hex())
        samples.append((current[0][0],(t-current[0][0])*1000,lookup[h]))
        current=[]
    return samples


def check_phase(samples, durations, speed):
    # Fit only a common initial phase, not a rate. A coherent but drifting,
    # reordered, artificially retimed, or two-frames-only clip must not pass.
    if len(samples)<8: return
    starts=[0.0]
    for d in durations: starts.append(starts[-1]+d)
    period=starts[-1]
    def error(phase):
        values=[]
        for t,_,k in samples:
            p=(phase+(t-samples[0][0])*speed)%period
            if starts[k]<=p<=starts[k+1]: values.append(0.0)
            else:
                values.append(min(abs(p+a-bound) for a in (-period,0,period)
                                  for bound in (starts[k],starts[k+1])))
        return sorted(values)[int(0.85*(len(values)-1))]
    best=min(error(period*i/200) for i in range(200))
    assert best < 0.095*max(1,speed),('source phase drift',round(best,3),speed)


def device_event(sock, name):
    data=json.dumps({'event':name,'device':'unit-host'}).encode()
    sock.sendall(bytes([0x81,len(data)])+data)


def exercise(folder, fmt, media, refs, reduced, slow):
    bundle,=(ROOT/'plugins/media').glob('*.sdPlugin')
    manifest=json.loads((bundle/'manifest.json').read_text())
    home=folder/('home-'+fmt)
    dest=home/'Library/Application Support/FIFINEPluginSuite/media-canvas'/hashlib.sha256(b'unit-host:cinema').hexdigest()
    dest.mkdir(parents=True)
    shutil.copyfile(media,dest/('media.'+fmt))
    config=dict(mediaName='media.'+fmt,fit='stretch',zoom=1,offsetX=0,offsetY=0,gap=0,
                speed=1,playing=True,waitForAll=True,fps=30)
    (dest/'canvas.json').write_text(json.dumps(config))
    def check(sock, manifest):
        handshake(sock)
        action=manifest['Actions'][0]['UUID']
        def join(key, position=None):
            p=key if position is None else position
            emit(sock,action,'k'+str(key),'willAppear',settings={'canvasId':'cinema'},
                 coordinates=d6pro_coordinates(*divmod(p,5)))
        def command(**kw): emit(sock,action,'k0','sendToPlugin',**kw)
        def acknowledged(**fields):
            deadline=time.monotonic()+5
            while time.monotonic()<deadline:
                message=receive(sock)
                if message.get('event')=='sendToPropertyInspector' and message.get('context')=='k0':
                    status=message['payload']
                    if all(status.get(k)==v for k,v in fields.items()): return
            raise AssertionError(('inspector did not acknowledge',fields))
        def held(events, override=None):
            seen=set()
            for _,k,frame in events:
                p=(override or {}).get(k,k)
                x,y=p%5*126,p//5*126
                assert digest(tile_image(frame))==digest(refs[0].crop((x,y,x+126,y+126))),('not held',fmt,k)
                seen.add(k)
            return seen
        for k in ORDER[:-1]: join(k)
        assert held(read_for(sock,0.45))==set(range(14))
        join(14,0)
        assert 14 in held(read_for(sock,0.28),{14:0}),'duplicate was not shown'
        emit(sock,action,'k14','didReceiveSettings',settings={'canvasId':'cinema','manualColumn':4,'manualRow':2})
        def measure(hz, duration, speed=1):
            raw=read_for(sock,duration)
            samples=receive_walls(raw,refs,(fmt,hz))
            if reduced and not samples: return []
            assert samples,(fmt,hz,'no complete board')
            visible={s[2] for s in samples}
            if not reduced: assert len(visible)>=2,(fmt,hz,'source did not advance')
            else: assert len(visible)<=1,(fmt,hz,'advanced despite Reduce Motion')
            if not slow: check_phase(samples,([0.02,0.03,0.05,0.04]*6 if fmt=='gif' else [1/60]*60),speed)
            if len(samples)>1:
                rate=(len(samples)-1)/(samples[-1][0]-samples[0][0])
                spans=sorted(s[1] for s in samples)
                print('%s at %d target: %d complete 15-tile walls, %.1f walls/s; receipt skew p50/p95/max %.2f/%.2f/%.2f ms'
                      %(fmt.upper(),hz,len(samples),rate,statistics.median(spans),
                        spans[min(len(spans)-1,int(len(spans)*0.95))],spans[-1]),flush=True)
                ceiling=min(hz,2) if slow else hz
                assert len(samples)<=ceiling*duration+3,(fmt,hz,'wall cap')
            return samples
        measure(30,1.65)
        if fmt=='gif':
            for hz,seconds in [(1,2.3),(2,1.6),(5,1.3),(10,1.2),(15,1.2),(24,1.25)]:
                command(canvasSettings={'fps':hz,'speed':0.5})
                acknowledged(fps=hz,speed=0.5)
                read_for(sock,0.10)  # drain pre-change SDK packets; time only the settled new cap
                measure(hz,seconds,speed=0.5)
            command(canvasSettings={'speed':1}); read_for(sock,0.18)
        command(pause=True); read_for(sock,0.20)
        command(restart=True)
        restart=receive_walls(read_for(sock,0.35),refs,'paused restart')
        assert restart and all(s[2]==0 for s in restart),(fmt,restart)
        assert not read_for(sock,0.18),('paused frames',fmt)
        command(canvasSettings={'fps':60}); read_for(sock,0.15)
        command(play=True)
        measure(60,1.65)
        emit(sock,action,'k14','willDisappear'); read_for(sock,0.32)
        assert not read_for(sock,0.20),(fmt,'moved while incomplete')
        join(14)
        measure(60,1.15)
        device_event(sock,'deviceDidDisconnect'); read_for(sock,0.20)
        device_event(sock,'deviceDidConnect')
        for k in ORDER[:-1]: join(k)
        assert held(read_for(sock,0.45))==set(range(14))
        # Partial walls can explicitly opt out of the barrier.
        command(canvasSettings={'waitForAll':False,'fps':15})
        subset=read_for(sock,1.2)
        if not reduced:
            seen={digest(tile_image(v)) for _,k,v in subset if k==0}
            assert len(seen)>=2,('partial opt-out did not play',fmt)
        for k in ORDER[:-1]: emit(sock,action,'k'+str(k),'willDisappear')
        read_for(sock,0.25)
        assert not read_for(sock,0.20),(fmt,'frames after teardown')
    run(bundle,manifest,str(home),check)


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--reduced',action='store_true'); parser.add_argument('--slow',action='store_true')
    args=parser.parse_args()
    with tempfile.TemporaryDirectory() as temporary:
        folder=Path(temporary)
        frames=[authored(i) for i in range(24)]
        gif=folder/'source.gif'
        frames[0].save(gif,save_all=True,append_images=frames[1:],duration=[20,30,50,40]*6,
                       loop=0,disposal=2,optimize=False)
        refs=[im.convert('RGB') for im in frames]
        exercise(folder,'gif',gif,refs,args.reduced,args.slow)
        if not shutil.which('ffmpeg'):
            print('Video wall fixture NOT run: FFmpeg unavailable.'); return
        for i in range(60): authored(i).convert('RGB').save(folder/('v%02d.png'%i))
        video=folder/'source.mp4'
        subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-framerate','60','-i',str(folder/'v%02d.png'),
                        '-c:v','libx264','-preset','ultrafast','-g','1','-crf','9','-pix_fmt','yuv420p',str(video)],check=True)
        binary=folder/'reference'
        subprocess.run(['swiftc','-parse-as-library','-module-cache-path',str(folder/'modules'),
                        str(ROOT/'plugins/media/tests/video_reference.swift'),'-o',str(binary)],check=True)
        subprocess.run([str(binary),str(video),str(folder)],check=True)
        refs=[Image.open(folder/('ref%02d.png'%i)).convert('RGB') for i in range(60)]
        assert len({digest(im) for im in refs})==60
        exercise(folder,'mp4',video,refs,args.reduced,args.slow)
    print('Animated walls: physical row order, shared GIF timing and independent AVFoundation reference, pixel reassembly, '
          'barrier, duplicate, shared restart, late join, device reconnect and partial opt-out OK')


if __name__=='__main__': main()
