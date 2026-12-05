# "Estilo Abraham CT": frase centrada, fuente didot angosta con brillo, marca @ABRAHAM CT, cortes al beat
import sys,os,math,subprocess,time
import numpy as np
try:
    if os.environ.get('LV_NOCV2'): raise ImportError
    import cv2
except ImportError:
    import cv2_compat as cv2   # sin OpenCV (p. ej. Termux): reemplazo con numpy/scipy/Pillow
from PIL import Image,ImageDraw,ImageFont
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import render3 as r3
from render3 import *
for k,v in list(r3.SHOTS.items()): r3.SHOTS[k]=(v[0],v[1],v[2],True)   # texto siempre al frente
DID=os.path.join(r3.PKG,'fonts','oranienbaum-latin-400-normal.ttf')
def phrase_sprite(text,maxw=1560,maxh=215):
    f=ImageFont.truetype(DID,200); bb=f.getbbox(text); w=bb[2]-bb[0]; h=bb[3]-bb[1]; pad=30
    im=Image.new('L',(w+2*pad,h+2*pad),0); ImageDraw.Draw(im).text((pad-bb[0],pad-bb[1]),text,font=f,fill=255)
    a=np.asarray(im,np.float32)/255
    a=cv2.resize(a,(int(a.shape[1]*0.64),int(a.shape[0]*1.28)),interpolation=cv2.INTER_AREA)
    ys,xs=np.where(a>0.03); a=a[max(0,ys.min()-20):ys.max()+20,max(0,xs.min()-20):xs.max()+20]
    # faux-bold so the hairlines survive at video size
    a=np.clip(cv2.dilate(a,np.ones((3,3),np.uint8))*0.9+a*0.3,0,1)
    sc=min(maxw/ (a.shape[1]-40), maxh/(a.shape[0]-40), 1.3)
    if abs(sc-1)>0.01: a=cv2.resize(a,(int(a.shape[1]*sc),int(a.shape[0]*sc)),interpolation=cv2.INTER_AREA)
    return a
def mark_sprite():
    f=ImageFont.truetype(os.path.join(r3.PKG,'fonts','michroma.ttf'),20)
    t='@ABRAHAM CT'; adv=[f.getlength(c) for c in t]; tr=20*0.10; w=int(sum(adv)+tr*(len(t)-1)); pad=16
    im=Image.new('L',(w+2*pad,52),0); d=ImageDraw.Draw(im); x=pad
    for c,a_ in zip(t,adv): d.text((x,10),c,font=f,fill=255,stroke_width=1,stroke_fill=255); x+=a_+tr
    return np.asarray(im,np.float32)/255
class R4(r3.R):
    base_flash=False; fogk=0.7
    TYPES=['spin','zoom','flash','glitch','ghost','leak','whip','focus']
    def build_text(s):
        s.mark=mark_sprite()
        for ln in s.lns:
            txt=' '.join(w['w'].rstrip(',.') for w in ln['words']).upper().replace('I MISS YOU','I MISS YOU')
            ln['phr']=phrase_sprite(txt); ln['txt']=txt; ln['cx']=960; ln['cy']=590
            for w in ln['words']: w['big']=True
            ln['style']='phrase'
    def tint(s,t):
        return (1.04,1.0,0.97) if (t<30 or t>189) else (1.06,1.0,0.95)
    def draw_big(s,big,bigO,ln,t,bass,beat):
        t0=ln['words'][0]['t0']; dt=t-t0
        if dt<0: return 0
        e=eout(dt/0.30); al=min(1.0,dt*9); bl=16*(1-e); sc=1.07-0.07*e
        if t>ln['t_out']: q=min((t-ln['t_out'])/0.20,1.0); al*=1-q; bl=max(bl,10*q)
        # hold: very slow breathing and a tiny beat push
        sc*=1+0.012*beat
        paste_xf(big,ln['phr'],ln['cx'],ln['cy'],sc,0,bl,al)
        ph=ln['phr']; paste_xf(big,s.mark,ln['cx'],ln['cy']+ph.shape[0]*sc*0.5+36,1.0,0,0,al*0.9)
        return 0.0
    def frame(s,i):
        t=i/FPS
        img=r3.R.frame(s,i).astype(np.float32)/255
        fo=s.f_card(t)
        if 30.0<=t<=189.5 and fo<0.5:
            k=int(np.searchsorted(s.cut_t,t,side='right')-1)
            if k>=0:
                dt=t-s.cut_t[k]; typ=s.TYPES[(k*3+k//8)%len(s.TYPES)]
                if dt<0.42: img=s.trans(img,dt,typ,k,i)
        # filtros de CapCut: "Tono oscuro" + "4K"
        img=np.clip(img*0.93,0,1)
        img=np.clip((img-0.5)*1.07+0.5-0.012,0,1)
        bl=cv2.GaussianBlur(img,(0,0),2.2); img=np.clip(img+0.38*(img-bl),0,1)
        s.prev=img
        return (img*255+0.5).astype(np.uint8)
    prev=None
    def trans(s,img,dt,typ,k,i):
        rng=np.random.RandomState(k*131+i)
        def warp(im,z=1.0,ang=0.0,dx=0.0,dy=0.0):
            M=cv2.getRotationMatrix2D((W/2,H/2),ang,z); M[0,2]+=dx; M[1,2]+=dy
            return cv2.warpAffine(im,M,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
        def split(im,px):
            px=int(px)
            if px<=0: return im
            o=im.copy(); o[...,2]=np.roll(im[...,2],px,axis=1); o[...,0]=np.roll(im[...,0],-px,axis=1); return o
        if typ=='spin':
            k_=math.exp(-dt/0.12); ang=(35 if k%2 else -35)*k_; acc=0
            for u in np.linspace(0,1,6): acc=acc+warp(img,1.0+0.5*abs(ang)/35*0.6+0.0,ang*(1-0.5*u))
            return split(acc/6,10*k_)
        if typ=='zoom':
            k_=math.exp(-dt/0.10); acc=0
            for u in np.linspace(0,1,7): acc=acc+warp(img,1.0+0.20*k_*u)
            return split(acc/7,6*k_)
        if typ=='flash':
            k_=math.exp(-dt/0.07); out=img+0.85*k_; return split(np.clip(out,0,1),16*math.exp(-dt/0.10))
        if typ=='glitch':
            if dt>0.22: return img
            out=split(img,12*(1-dt/0.22)); 
            for _ in range(7):
                y0=int(rng.rand()*(H-80)); hh=int(20+rng.rand()*60); sh=int(rng.randint(-60,60))
                out[y0:y0+hh]=np.roll(out[y0:y0+hh],sh,axis=1)
            return out
        if typ=='ghost':
            if s.prev is None or dt>0.38: return img
            g=0.65*(1-dt/0.38)**1.5; return img*(1-g)+warp(s.prev,1.0+0.03*dt/0.38)*g
        if typ=='leak':
            k_=math.exp(-dt/0.20); yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
            cx=W*(0.0 if k%2 else 1.0); cy=H*0.25
            d=np.sqrt(((xx-cx)/(W*0.9))**2+((yy-cy)/(H*0.9))**2); L=np.clip(1-d,0,1)**1.6
            col=np.array([0.10,0.42,1.0],np.float32)   # BGR naranja
            out=1-(1-img)*(1-L[...,None]*col*0.95*k_); return np.clip(out+0.12*k_,0,1)
        if typ=='whip':
            k_=math.exp(-dt/0.11); kx=int(2+110*k_)|1
            out=cv2.blur(img,(kx,1)); out=np.roll(out,int((-1)**k*160*k_),axis=1); return split(out,8*k_)
        if typ=='focus':
            sg=16*math.exp(-dt/0.13)
            return cv2.GaussianBlur(img,(0,0),sg) if sg>0.8 else img
        return img
if __name__=='__main__':
    mode=sys.argv[1]; r=R4()
    if mode=='test':
        os.makedirs(os.path.join(r3.PKG,'test'),exist_ok=True)
        for tt in [float(x) for x in sys.argv[2:]]:
            t0=time.time(); f=r.frame(int(tt*FPS)); cv2.imwrite(os.path.join(r3.PKG,'test',f'f_{tt:06.1f}.png'),f); print(tt,round(time.time()-t0,2),'s',flush=True)
    else:
        a,b,name=int(sys.argv[2]),int(sys.argv[3]),sys.argv[4]
        p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgr24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-c:v','libx264','-preset','veryfast','-crf','17','-pix_fmt','yuv420p',name],stdin=subprocess.PIPE)
        for i in range(a,b):
            p.stdin.write(r.frame(i).tobytes())
            if (i-a)%150==0: print(name,i-a,'/',b-a,flush=True)
        p.stdin.close(); p.wait()
