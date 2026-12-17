"""Exercise the real native plugin with bounded chunks over the Media SDK socket."""
import base64
import hashlib
import io
import json
import os
from pathlib import Path
import random
import shutil
import subprocess
import sys
import tempfile
import time
import uuid

from PIL import Image, ImageDraw

sys.path.insert(0,str(Path(__file__).resolve().parents[3]/'tests'))
from protocol import ROOT,d6pro_coordinates,emit,handshake,png,receive,run,wait

bundle,=(ROOT/'plugins/media').glob('*.sdPlugin')
manifest=json.loads((bundle/'manifest.json').read_text())
action=manifest['Actions'][0]['UUID']
context='upload-key'
limit=32*1024

def image_bytes():
    image=Image.frombytes('RGB',(630,378),random.Random(474).randbytes(630*378*3))
    draw=ImageDraw.Draw(image)
    for i in range(15):
        x,y=(i%5)*126,(i//5)*126
        draw.rectangle((x+25,y+25,x+70,y+75),fill=(18+i,55,120))
        draw.text((x+33,y+46),str(i+1),fill='white')
    stream=io.BytesIO()
    image.save(stream,'PNG')
    return stream.getvalue()

with tempfile.TemporaryDirectory() as temp:
    home=Path(temp)
    canvas=home/'Library/Application Support/FIFINEPluginSuite/media-canvas'/hashlib.sha256(b'unit-host:drop-test').hexdigest()
    data=image_bytes()
    assert len(data)>4*limit
    fixture=Image.new('RGB',(630,378),'red')
    gif=io.BytesIO()
    fixture.save(gif,format='GIF',save_all=True,append_images=[Image.new('RGB',fixture.size,'blue')],duration=100,loop=0)
    mp4=None
    if shutil.which('ffmpeg'):
        mp4=home/'video.mp4'
        large=os.environ.get('FIFINE_MEDIA_TEST_LARGE_UPLOAD')=='1'
        video_args=['-c:v','libx264','-pix_fmt','yuv420p']
        if large:
            video_args += ['-preset','ultrafast','-b:v','20M','-maxrate','20M','-bufsize','20M',
                           '-x264-params','nal-hrd=cbr:force-cfr=1']
        fixture='testsrc2=size=1260x756:rate=30:duration=6' if large else 'testsrc2=size=630x378:rate=5:duration=1'
        subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-f','lavfi','-i',
                        fixture,*video_args,str(mp4)],check=True)
        if large: assert mp4.stat().st_size > 10_000_000

    def check(sock,_):
        handshake(sock)
        settings={'canvasId':'drop-test','appearance':{'motion':'off'}}
        emit(sock,action,context,'willAppear',settings=settings,coordinates=d6pro_coordinates(0,0))
        wait(sock,context,'setImage')
        serial=0
        def command(id,type,key=context,**fields):
            nonlocal serial
            serial+=1
            emit(sock,action,key,'sendToPlugin',mediaUpload=dict(id=id,type=type,request=serial,**fields))
            until=time.monotonic()+12
            while time.monotonic()<until:
                message=receive(sock)
                ack=message.get('payload',{}).get('uploadAck',{})
                if ack.get('id')==id and ack.get('request')==serial and message.get('context')==key:
                    return ack
            raise AssertionError(('Missing transfer ACK',type))
        def start(name,count,mode='replace'):
            id=str(uuid.uuid4())
            return id,command(id,'begin',name=name,size=count,mode=mode)
        def push(name,bytes_,mode='replace'):
            id,ack=start(name,len(bytes_),mode)
            assert ack.get('offset')==0,ack
            for offset in range(0,len(bytes_),limit):
                chunk=bytes_[offset:offset+limit]
                reply=command(id,'chunk',offset=offset,data=base64.b64encode(chunk).decode())
                assert reply.get('offset')==offset+len(chunk),reply
            return command(id,'finish')
        def state(**wanted):
            emit(sock,action,context,'sendToPlugin',refresh=True)
            for _ in range(10):
                status=wait(sock,context,'sendToPropertyInspector','items')
                if all(status.get(k)==v for k,v in wanted.items()):return status
            raise AssertionError(('Missing media inspector state',wanted))

        assert start('../bad.png',100)[1]['error']
        assert start('video.mp4',500000001)[1]['error']
        assert start('empty.png',0)[1]['error']
        assert start('bad.txt',6)[1]['error']
        assert push('15 tiles.png',data)['completed']
        state(items=1,mediaDisplayName='15 tiles.png',width=630,height=378)
        assert (canvas/'media.png').read_bytes()==data
        saved=(canvas/'canvas.json').read_bytes()

        id,ack=start('cancel.png',len(data))
        assert ack['offset']==0
        assert start('duplicate.png',10)[1]['error']
        assert command(id,'chunk',offset=0,data=base64.b64encode(data[:limit]).decode())['offset']==limit
        assert command(id,'cancel').get('error') is None
        assert command(id,'finish')['error']
        assert (canvas/'canvas.json').read_bytes()==saved

        id,ack=start('invalid.png',len(data))
        assert command(id,'chunk',offset=1,data='AQ==')['error']
        id,ack=start('short.png',len(data))
        assert command(id,'finish')['error']
        assert push('corrupt.png',b'not an image')['error']
        assert (canvas/'canvas.json').read_bytes()==saved
        assert (canvas/'media.png').read_bytes()==data

        # A failed durable write must not destroy the currently active media.
        cfg=canvas/'canvas.json'
        cfg.rename(canvas/'backup.json')
        cfg.mkdir()
        assert push('replacement.png',data)['error']
        assert (canvas/'media.png').read_bytes()==data
        assert len(list(canvas.glob('*.png')))==1
        cfg.rmdir()
        (canvas/'backup.json').rename(cfg)
        assert cfg.read_bytes()==saved

        id,ack=start('stale.png',len(data))
        emit(sock,action,context,'didReceiveSettings',settings={'canvasId':'other'})
        assert command(id,'chunk',offset=0,data='AQ==')['error']
        emit(sock,action,context,'didReceiveSettings',settings=settings)
        state(items=1,mediaDisplayName='15 tiles.png')

        assert push('two frames.gif',gif.getvalue(),'append')['completed']
        assert (canvas/'media.gif').read_bytes()==gif.getvalue()
        state(items=2,mediaDisplayName='15 tiles.png')
        emit(sock,action,context,'sendToPlugin',advance=1)
        state(items=2,mediaDisplayName='two frames.gif',frameCount=2)
        if mp4:
            video=mp4.read_bytes()
            start_time=time.monotonic()
            assert push('test movie.mp4',video,'append')['completed']
            elapsed=time.monotonic()-start_time
            if len(video)>10_000_000:
                print(f'SDK video {len(video)/1e6:.2f} MB: {elapsed:.2f}s end to end; '
                      f'{len(video)/1e6/elapsed:.1f} MB/s including decode validation.')
            emit(sock,action,context,'sendToPlugin',advance=1)
            state(items=3,mediaDisplayName='test movie.mp4',isVideo=True)
        d=json.loads((canvas/'canvas.json').read_text())
        assert len(d['playlist'])==(3 if mp4 else 2)

    run(bundle,manifest,temp,check)
print('Drop SDK: bounded chunks, PNG/GIF' + ('/MP4' if mp4 else '') +
      ', size/path checks, stale session, cancel, corruption and durable queue passed.')
