import sys,os,math,json,subprocess,time
import numpy as np
try:
    if os.environ.get('LV_NOCV2'): raise ImportError
    import cv2
except ImportError:
    import cv2_compat as cv2   # sin OpenCV (p. ej. Termux): reemplazo con numpy/scipy/Pillow
from PIL import Image,ImageDraw,ImageFont
PKG=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0,os.path.join(PKG,'scripts'))
from lyrics2 import lines as get_lines, norm
from scipy.ndimage import gaussian_filter
cv2.setNumThreads(1)
FPS=int(os.environ.get('LV_FPS','30')); ENVFPS=30   # la envolvente de audio siempre a 30 fps; se re-indexa si FPS cambia
W,H=1920,1080; DUR=218.77; A=os.path.join(PKG,'assets')+os.sep; PADY=300
def EI(i): return int(i*ENVFPS/FPS)
BIGFONT=os.path.join(PKG,'fonts','pirata-one-latin-400-normal.ttf')
SMALLFONT=None  # no se usa en el estilo Abraham CT
def sstep(a,b,t):
    x=min(max((t-a)/(b-a),0),1); return x*x*(3-2*x)
def eout(p): return 1-(1-min(max(p,0),1))**3
def eback(p):
    p=min(max(p,0),1); c1=2.2; c3=c1+1; return 1+c3*(p-1)**3+c1*(p-1)**2
# ------------------------------------------------ audio
def load_env():
    import soundfile as sf,scipy.signal as ss
    x,sr=sf.read(os.path.join(PKG,'song.wav')); x=x.mean(1)
    def env(lo,hi):
        sos=ss.butter(4,[lo,hi],btype='band',fs=sr,output='sos'); y=ss.sosfilt(sos,x)
        n=int(sr/ENVFPS); k=len(y)//n; e=np.sqrt((y[:k*n].reshape(k,n)**2).mean(1))
        return e/(np.percentile(e,97)+1e-9)
    bass=np.clip(env(35,140),0,1.3); full=np.clip(env(35,8000),0,1.3)
    def smooth(e,a,r):
        o=np.zeros_like(e); v=0
        for i,x_ in enumerate(e):
            v=v+(x_-v)*(a if x_>v else r); o[i]=v
        return o
    d=np.diff(bass,prepend=0); beat=np.zeros_like(bass); v=0; peaks=[]; last=-9
    for i in range(len(bass)):
        v*=0.80
        if d[i]>0.28 and bass[i]>0.7: v=1.0
        if d[i]>0.28 and bass[i]>0.7 and i-last>6: peaks.append(i/ENVFPS); last=i
        beat[i]=v
    return smooth(bass,0.55,0.12),smooth(full,0.4,0.1),beat,np.array(peaks)
# ------------------------------------------------ assets
def prep():
    bgc=cv2.imread(A+'plate_fill.png').astype(np.float32)/255
    bgo=cv2.imread(A+'bg_orig.png').astype(np.float32)/255
    mk=cv2.imread(A+'mask.png',0).astype(np.float32)/255
    def grade(im,sat=0.28,gain=1.0,gamma=1.1):
        g=cv2.cvtColor(im,cv2.COLOR_BGR2GRAY)[...,None]
        im=np.clip(g+(im-g)*sat,0,1)**gamma
        return np.clip(im*gain,0,2)
    dm=cv2.GaussianBlur(cv2.dilate(mk,np.ones((21,21),np.uint8)),(0,0),6)
    plate=grade(bgc,gain=0.62)*(1-dm[...,None]*0.45)
    card=grade(bgo,gain=0.92)
    subj=np.dstack([grade(bgo,sat=0.40,gain=0.84),mk])
    pad=lambda a: cv2.copyMakeBorder(a,PADY,0,0,0,cv2.BORDER_CONSTANT,value=0)
    return pad(plate),pad(card),pad(subj)
def tileable_noise(h,w,scales,seed):
    rng=np.random.RandomState(seed); out=np.zeros((h,w),np.float32)
    for s,a in scales:
        n=rng.randn(h,w).astype(np.float32); n=gaussian_filter(n,s,mode='wrap'); n/= (n.std()+1e-6); out+=n*a
    out=(out-out.min())/(out.max()-out.min()); return out
# ------------------------------------------------ type sprites
def font_big(sz): return ImageFont.truetype(BIGFONT,sz)
def font_small(sz,w=600):
    f=ImageFont.truetype(SMALLFONT,sz)
    try: f.set_variation_by_axes([w])
    except Exception: pass
    return f
def crop_alpha(a,thr=0.02,pad=26):
    ys,xs=np.where(a>thr)
    if len(ys)==0: return a
    return a[max(0,ys.min()-pad):ys.max()+pad,max(0,xs.min()-pad):xs.max()+pad]
def txt_sprite(text,size):
    f=font_big(size); bb=f.getbbox(text); w=bb[2]-bb[0]; h=bb[3]-bb[1]; pad=int(size*0.3)
    im=Image.new('L',(w+2*pad,h+2*pad),0); ImageDraw.Draw(im).text((pad-bb[0],pad-bb[1]),text,font=f,fill=255)
    return np.asarray(im,np.float32)/255
def big_pack(text,maxw):
    """filled sprite, outline sprite, per-letter sprites (all aligned to the same canvas)"""
    size=400
    while True:
        f=font_big(size); bb=f.getbbox(text)
        if bb[2]-bb[0]<=maxw or size<=140: break
        size-=20
    pad=int(size*0.3); w=bb[2]-bb[0]+2*pad; h=bb[3]-bb[1]+2*pad
    def canvas(draw):
        im=Image.new('L',(w,h),0); d=ImageDraw.Draw(im); draw(d); return np.asarray(im,np.float32)/255
    fill=canvas(lambda d: d.text((pad-bb[0],pad-bb[1]),text,font=f,fill=255))
    k=max(3,size//60)|1; ker=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(k,k))
    ol=np.clip(cv2.dilate(fill,ker)-fill,0,1)
    ol=cv2.GaussianBlur(ol,(0,0),0.8)
    letters=[]; x=0.0
    # per-letter via cumulative drawing difference (keeps kerning): draw prefix text and prefix-1
    prev=np.zeros_like(fill)
    for i in range(1,len(text)+1):
        cur=canvas(lambda d: d.text((pad-bb[0],pad-bb[1]),text[:i],font=f,fill=255))
        letters.append(np.clip(cur-prev,0,1)); prev=np.maximum(prev,cur)
    # trim empty margins identically (keep alignment): crop all to fill bbox
    ys,xs=np.where(fill>0.02); y0,y1,x0,x1=max(0,ys.min()-24),ys.max()+24,max(0,xs.min()-24),xs.max()+24
    cr=lambda a: a[y0:y1,x0:x1].copy()
    return cr(fill),cr(ol),[cr(l) for l in letters]
def small_sprite(text,size,track=0.22):
    f=font_small(size,600); text=text.upper(); adv=[f.getlength(c) for c in text]; tr=size*track
    w=int(sum(adv)+tr*(len(text)-1)); h=int(size*1.3); pad=int(size*0.6)
    im=Image.new('L',(w+2*pad,h+2*pad),0); d=ImageDraw.Draw(im); x=pad
    for c,a_ in zip(text,adv): d.text((x,pad),c,font=f,fill=255); x+=a_+tr
    return np.asarray(im,np.float32)/255
def paste_xf(layer,sp,cx,cy,sc=1.0,rot=0.0,bl=0.0,al=1.0,mode='max'):
    if al<=0.002 or sc<=0.01: return
    h,w=sp.shape[:2]
    M=cv2.getRotationMatrix2D((w/2,h/2),rot,sc); M[0,2]+=cx-w/2; M[1,2]+=cy-h/2
    cs=np.abs(M[:2,:2]); bw=int(cs[0,0]*w+cs[0,1]*h)+4; bh=int(cs[1,0]*w+cs[1,1]*h)+4
    x0=int(cx-bw/2); y0=int(cy-bh/2); x1=x0+bw; y1=y0+bh
    X0,Y0,X1,Y1=max(0,x0),max(0,y0),min(W,x1),min(H,y1)
    if X1<=X0 or Y1<=Y0: return
    M2=M.copy(); M2[0,2]-=X0; M2[1,2]-=Y0
    s=sp
    if bl>0.6: s=cv2.GaussianBlur(sp,(0,0),bl/max(sc,0.3))
    roi=cv2.warpAffine(s,M2,(X1-X0,Y1-Y0),flags=cv2.INTER_LINEAR)*al
    d=layer[Y0:Y1,X0:X1]
    if mode=='max': np.maximum(d,roi,out=d)
    else: d+=roi
# ------------------------------------------------ shots
SHOTS={ # name:(cx,cy,z,front)  (cy in source coords + PADY)
 'WIDE':(1056,520+PADY,1.00,True),'WIDE2':(1056,500+PADY,1.14,True),
 'FACE_L':(830,430+PADY,1.55,True),'FACE_R':(1580,400+PADY,1.55,True),
 'LIGHTS':(480,880+PADY,1.35,True),'CHAIN':(1570,470+PADY,1.85,True),'WATCH':(860,610+PADY,1.7,True),'HOUSE':(430,480+PADY,1.30,True),
}
def plan_cuts(lns,peaks):
    cuts=[]   # (t, shot)
    seq_verse=['WIDE','FACE_L','WIDE2','FACE_R','CHAIN','HOUSE','WATCH','WIDE','FACE_R','LIGHTS','FACE_L','WIDE2','CHAIN','WATCH','HOUSE','FACE_R']
    prev=None; k=0
    def pick(side_ok):
        nonlocal k,prev
        for _ in range(len(seq_verse)):
            s=seq_verse[k%len(seq_verse)]; k+=1
            if s!=prev and (side_ok is None or SHOTS[s][3] in side_ok): prev=s; return s
        prev=seq_verse[0]; return prev
    for ln in lns:
        t0=ln['t_in']; dur=ln['t_out']-t0
        if ln['hook']: s='WIDE2'; prev=s
        else: s=pick(None)
        ln['shot']=s; cuts.append((t0,s))
        if dur>2.3 and not ln['hook']:
            mid=t0+dur*0.5
            if len(peaks):
                j=np.argmin(np.abs(peaks-mid)); 
                if abs(peaks[j]-mid)<0.45: mid=float(peaks[j])
            s2=pick(None); cuts.append((mid,s2))
    cuts.sort(); return cuts
# ------------------------------------------------ renderer
class R:
    base_flash=True; fogk=1.0
    def __init__(s):
        s.plate,s.card,s.subj=prep()
        s.bass,s.full,s.beat,s.peaks=load_env()
        s.lns=get_lines(); s.cuts=plan_cuts(s.lns,s.peaks)
        s.cut_t=np.array([c[0] for c in s.cuts])
        s.build_text()
        s.fog1=tileable_noise(H//4,W//4,[(14,1.0),(6,0.6),(3,0.3)],1)
        s.fog2=tileable_noise(H//4,W//4,[(22,1.0),(9,0.5)],2)
        yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
        r=np.sqrt(((xx-W/2)/(W*0.62))**2+((yy-H*0.48)/(H*0.66))**2)
        v=np.clip(1.08-0.55*r**2.2,0.25,1.0); bot=np.clip((yy-H*0.55)/(H*0.45),0,1)**1.6
        s.vig=(v*(1-0.30*bot))[...,None].astype(np.float32)
        rng=np.random.RandomState(3); s.noise=[]
        for i in range(8):
            n=cv2.GaussianBlur(rng.randn(H//2,W//2).astype(np.float32),(0,0),0.7)
            s.noise.append(cv2.resize(n,(W,H))*0.032)
        # particles
        rng=np.random.RandomState(11); n=160
        s.pp=dict(x=rng.rand(n)*W,y=rng.rand(n)*H,vx=rng.uniform(-14,10,n),vy=rng.uniform(-30,-6,n),d=rng.uniform(0.2,1.0,n),r=rng.uniform(1.0,3.2,n),ph=rng.rand(n)*6.28,f=rng.uniform(0.5,2.5,n))
        # spark bursts on strong beats within chorus-ish sections
        s.bursts=[]
        last=-9
        for t in s.peaks:
            if ((67<t<101) or (101<t<115) or (156<t<189.5)) and t-last>0.9:
                last=t; s.bursts.append(t)
        rng=np.random.RandomState(5); s.sp=[]
        for t in s.bursts:
            m=26; ang=rng.uniform(-math.pi*0.95,-math.pi*0.05,m); sp=rng.uniform(260,900,m)
            ox=rng.uniform(300,1620); s.sp.append((t,ox,ang,sp))
        # ferris-wheel: hub and twinkle region (padded source coords)
        s.hub=(0,0); s.R_=1
        lum=cv2.cvtColor(s.plate,cv2.COLOR_BGR2GRAY)
        ly0,ly1,lx0,lx1=PADY+250,PADY+720,100,2000
        reg=lum[ly0:ly1,lx0:lx1]; s.lreg=(ly0,ly1,lx0,lx1)
        s.lmask=np.clip((reg-0.45)*3,0,1)[...,None]
        s.lph=cv2.resize(np.random.RandomState(9).rand(30,60).astype(np.float32),(lx1-lx0,ly1-ly0),interpolation=cv2.INTER_CUBIC)[...,None]*6.28
    # --------------- typography data
    def build_text(s):
        s.styles=['slam','wipe','letters','echo','whip']
        for li,ln in enumerate(s.lns):
            ws=ln['words']; side='c'
            ln['side']=side
            ln['style']='echo' if ln['hook'] else s.styles[li%len(s.styles)]
            ln['rot']=[-2.5,2.0,-1.2,2.8,-2.0][li%5] if not ln['hook'] else 0.0
            if ln['hook']:
                txt=' '.join(w['w'] for w in ws); fill,ol,lets=big_pack(txt.replace('I Miss You','I miss you'),1750)
                ln['bigpack']=(fill,ol,lets); ln['bigtxt']=txt; ln['cx'],ln['cy']=960,290
                continue
            bi=[k for k,w in enumerate(ws) if w['big']][0]
            bw=ws[bi]; ln['bigw']=bw; btxt=bw['w'].lower(); 
            maxw=1700
            ln['bigpack']=big_pack(btxt,maxw)
            ln['cx']=960; ln['cy']=270
            pre=ws[:bi]; post=ws[bi+1:]
            def rows(wsub,y,sz,kind):
                if not wsub: return
                for r in range(0,len(wsub),3):
                    part=wsub[r:r+3]; items=[(w,small_sprite(w['w'].rstrip(',.'),sz)) for w in part]; gap=sz*1.05
                    pad=int(sz*0.6); tot=sum(sp.shape[1]-2*pad for _,sp in items)+gap*(len(items)-1)
                    x=ln['cx']-tot/2
                    x=min(max(x,70),W-70-tot)
                    for w,sp in items:
                        ww=sp.shape[1]-2*pad; w['sprite']=sp; w['cx']=x+ww/2; w['cy']=y+(r//3)*(sz*1.5); x+=ww+gap
            rows(pre,max(80,ln['cy']-175) if side=='c' else ln['cy']-170,42,'pre')
            rows(post,940 if side=='c' else ln['cy']+190,54,'post')
    # --------------- camera
    def shot_state(s,t):
        i=np.searchsorted(s.cut_t,t,side='right')-1
        if i<0: return None,0,0,(1056,800,1.0),0
        tc,name=s.cuts[i]; tn=s.cut_t[i+1] if i+1<len(s.cut_t) else tc+4
        cx,cy,z,_=SHOTS[name]; p=min((t-tc)/max(tn-tc,0.5),1.0)
        return name,tc,p,(cx,cy,z),t-tc
    def camera(s,t,i):
        bass=float(s.bass[min(EI(i),len(s.bass)-1)]); beat=float(s.beat[min(EI(i),len(s.beat)-1)])
        fo=s.f_card(t)
        name,tc,p,(cx,cy,z),dt=(None,0,0,(1056,800,1.0),9)
        if t>=30.0 and t<=189.5:
            name,tc,p,(cx,cy,z),dt=s.shot_state(t)
        # drift inside a shot: slow push-in and sideways slide
        drift=1+0.07*(0 if name is None else p)
        z=z*drift*(1+0.014*beat+0.005*bass)
        # cut punch
        if dt<0.22: z*=1+0.10*(1-eout(dt/0.22))**2
        sh=(math.sin(t*1.7)*3+math.sin(t*3.1+1)*1.6, math.sin(t*1.3+2)*2.4)
        if fo>0.5:  # title card
            z=(0.915+0.075*sstep(0,29,t) if t<60 else (0.99 if t<150 else 0.99-0.075*sstep(189,216,t)))+0.006*bass
            cx,cy=1056+10*math.sin(t*0.3),PADY+5+540/z+4*math.sin(t*0.23)
        return cx+sh[0],cy+sh[1],z,fo,dt
    @staticmethod
    def f_card(t):
        v=1-sstep(26.0,30.0,t)
        v=max(v,sstep(114.6,116.4,t)*(1-sstep(119.2,121.0,t)))
        return max(v,sstep(189.0,192.5,t))
    def tint(s,t):
        # (B,G,R) multipliers per section; verses cool blue, hooks warm amber
        keys=[(0,(1.10,1.02,0.95)),(190,(1.10,1.02,0.95))]
        for (t0,a),(t1,b) in zip(keys,keys[1:]):
            if t0<=t<=t1:
                u=(t-t0)/(t1-t0); return tuple(a[k]+(b[k]-a[k])*u for k in range(3))
        return (1,1,1)
    # --------------- frame
    def frame(s,i):
        t=i/FPS; ib=min(EI(i),len(s.bass)-1); bass=float(s.bass[ib]); full=float(s.full[ib]); beat=float(s.beat[ib])
        cx,cy,z,fo,dt_cut=s.camera(t,i)
        # ---- ferris wheel rotation + light twinkle on the plate (source res, cheap ROI work)
        plate=s.plate
        plate=plate.copy()
        ly0,ly1,lx0,lx1=s.lreg
        tw=0.55+0.45*np.sin(t*3.0+s.lph); plate[ly0:ly1,lx0:lx1]+=s.lmask*(tw-0.75)*0.22
        base=s.card if fo>0.5 else plate
        def warp(img,zz,ccx,ccy):
            Mx=np.array([[zz,0,W/2-zz*ccx],[0,zz,H/2-zz*ccy]],np.float32)
            return cv2.warpAffine(img,Mx,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
        # parallax: background moves slower/smaller than the subjects
        zb=z*0.985; zs=z*1.01
        sx=6*math.sin(t*0.4); 
        if fo<=0.001: bg=warp(plate,zb,cx-sx,cy)
        elif fo>=0.999: bg=warp(s.card,z,cx,cy)
        else: bg=warp(s.card,z,cx,cy)*fo+warp(plate,zb,cx-sx,cy)*(1-fo)
        sub=warp(s.subj,zs,cx+sx,cy)
        out=bg
        # ---- volumetric fog + beams (quarter res, additive) behind the subjects
        q=(W//4,H//4); lo=np.zeros((H//4,W//4),np.float32)
        def roll(tex,sx_,sy_): 
            Mx=np.float32([[1,0,sx_],[0,1,sy_]]); return cv2.warpAffine(tex,Mx,(tex.shape[1],tex.shape[0]),borderMode=cv2.BORDER_WRAP)
        f1=roll(s.fog1,t*3.2,t*0.6); f2=roll(s.fog2,-t*2.0,t*0.9)
        fog=np.clip((f1*0.6+f2*0.5-0.35),0,1)**1.4
        beams=np.zeros((H//4,W//4),np.float32)
        for k,(x0,ph,w0) in enumerate([(0.18,0.0,0.07),(0.50,1.7,0.09),(0.82,3.3,0.07),(0.34,4.6,0.05)]):
            ang=math.sin(t*0.22+ph)*0.16+(0.10 if k%2 else -0.10)
            bx=x0*q[0]; poly=np.array([[bx-4,-10],[bx+4,-10],[bx+math.tan(ang)*q[1]+w0*q[0]*1.6,q[1]],[bx+math.tan(ang)*q[1]-w0*q[0]*1.6,q[1]]],np.int32)
            cv2.fillConvexPoly(beams,poly,1.0)
        beams=cv2.GaussianBlur(beams,(0,0),9)
        sec_amp=1.0 if fo<0.5 else 0.7
        vol=(fog*(0.07+0.12*full+0.08*beat)+beams*fog*(0.16+0.5*bass+0.35*beat))*s.fogk
        volu=cv2.resize(vol,(W,H),interpolation=cv2.INTER_LINEAR)[...,None]
        out=out+volu*np.array([1.0,0.98,0.95],np.float32)*sec_amp
        # ---- text layers
        big=np.zeros((H,W),np.float32); bigO=np.zeros((H,W),np.float32); small=np.zeros((H,W),np.float32)
        hit=0.0; chroma=0.0
        for ln in s.lns:
            if t<ln['t_in']-0.05 or t>ln['t_out']+0.35: continue
            hit=max(hit,s.draw_big(big,bigO,ln,t,bass,beat))
            if not ln['hook']:
                for w in ln['words']:
                    if w['big']: continue
                    dt=t-w['t0']
                    if dt<0: continue
                    e=eout(dt/0.26); al=e
                    if t>ln['t_out']: al*=1-min((t-ln['t_out'])/0.22,1.0)
                    if al<=0.01: continue
                    paste_xf(small,w['sprite'],w['cx'],w['cy']+16*(1-e),1.0,0,0.0,al)
        def glow(layer,r1,r2):
            sm=cv2.resize(layer,(W//4,H//4),interpolation=cv2.INTER_AREA)
            return cv2.resize(cv2.GaussianBlur(sm,(0,0),r1),(W,H))*0.8+cv2.resize(cv2.GaussianBlur(sm,(0,0),r2),(W,H))*0.7
        white=np.array([1.0,0.985,0.96],np.float32); glc=np.array([1.0,0.93,0.82],np.float32)
        def comp_big(out,shadow=False):
            if not (big.any() or bigO.any()): return out
            if shadow:
                shd=cv2.resize(cv2.GaussianBlur(cv2.resize(np.maximum(big,bigO),(W//4,H//4),interpolation=cv2.INTER_AREA),(0,0),6),(W,H))
                out=out*(1-np.clip(shd[...,None]*0.9,0,0.6))
            g=glow(np.maximum(big,bigO*0.8),5,14)
            out=out+g[...,None]*glc*(0.55+0.6*bass+0.9*hit)
            if hit>0.25:
                dx=int(10*hit)
                for ch,sh in ((2,dx),(0,-dx)):
                    a_=np.roll(big,sh,axis=1); out[...,ch]=out[...,ch]*(1-a_*0.8)+a_*0.8
            a_=np.maximum(big,bigO*0.9)[...,None]
            return out*(1-a_)+a_*white*(1+0.3*hit)
        front=True
        if not front: out=comp_big(out)
        # ---- subjects over the big words, beams catch the rim
        sa=sub[...,3:4]; out=out*(1-sa)+sub[...,:3]*sa
        if front: out=comp_big(out,True)
        # ---- particles behind/front, sparks
        pl=s.particles(t,cx,cy,z)
        out+=pl[...,None]*np.array([0.9,0.95,1.0],np.float32)*(0.7+0.4*full)
        if small.any():
            sh=cv2.resize(cv2.GaussianBlur(cv2.resize(small,(W//4,H//4),interpolation=cv2.INTER_AREA),(0,0),4),(W,H))
            out*=(1-np.clip(sh[...,None]*1.6,0,0.75))
            g=glow(small,4,10); out+=g[...,None]*glc*(0.3+0.3*bass)
            a=small[...,None]; out=out*(1-a)+a*white
        # light front fog haze (low)
        # ---- bloom
        hi=np.clip(out-0.78,0,1); sm=cv2.GaussianBlur(cv2.resize(hi,(W//4,H//4),interpolation=cv2.INTER_AREA),(0,0),7)
        out+=cv2.resize(sm,(W,H))*(0.32+0.30*full+0.22*beat)
        # ---- colour grade by section (+ accent)
        tt=s.tint(t); out=out*np.array(tt,np.float32)
        # ---- cut flash + chroma
        if s.base_flash and dt_cut<0.2 and 30.0<t<189.5 and fo<0.5:
            k=math.exp(-dt_cut/0.05); out+=0.30*k
            sh=int(9*k)
            if sh>0: out[...,2]=np.roll(out[...,2],sh,axis=1); out[...,0]=np.roll(out[...,0],-sh,axis=1)
        out*=s.vig; out+=s.noise[i%8][...,None]*(0.9+0.4*(1-bass))
        fade=min(1.0,sstep(0,1.8,t))*(1-sstep(DUR-3.2,DUR-0.1,t))
        out=np.clip(out*fade,0,1)
        return (out*255+0.5).astype(np.uint8)
    # --------------- big word drawing; returns impact 0..1
    def draw_big(s,big,bigO,ln,t,bass,beat):
        fill,ol,lets=ln['bigpack']; st=ln['style']
        if ln['hook']:
            t0=ln['words'][0]['t0']; dt=t-t0
            if dt<0: return 0
            e=eback(dt/0.35); al=min(1.0,dt*7)
            if t>ln['t_out']: q=min((t-ln['t_out'])/0.25,1.0); al*=1-q
            sc=(0.8+0.2*e)*(1+0.03*beat+0.01*bass)
            for k in range(3,0,-1):
                paste_xf(bigO,ol,960,ln['cy'],sc*(1+0.055*k*(0.5+bass)),0,0,al*(0.55-0.13*k))
            paste_xf(big,fill,960,ln['cy'],sc,0,0,al)
            return math.exp(-dt/0.16)*al
        bw=ln['bigw']; t0=bw['t0']; dt=t-t0
        if dt<0: return 0
        cx,cy=ln['cx'],ln['cy']; rot=ln['rot']
        life=max(ln['t_out']-t0,0.5); p_life=min(dt/life,1.0)
        drift=1+0.05*p_life; pulse=1+0.03*beat
        al=1.0; exitq=0.0
        if t>ln['t_out']: exitq=min((t-ln['t_out'])/0.22,1.0); al=1-exitq
        hit=math.exp(-dt/0.14)
        if st=='slam':
            sc=(1+0.55*(1-eback(dt/0.22)))*drift*pulse; bl=22*max(0,1-dt/0.20)
            sx=int(6*hit*math.sin(dt*90)); sy=int(5*hit*math.cos(dt*77))
            paste_xf(big,fill,cx+sx,cy+sy,sc*(1+0.1*exitq),rot,bl+14*exitq,al*min(1.0,dt*12))
        elif st=='wipe':
            e=eout(dt/0.30); h,w=fill.shape; col=np.clip((e*(w+160)-np.arange(w))/160,0,1)[None,:].astype(np.float32)
            sp=fill*col; yoff=40*(1-e)
            paste_xf(big,sp,cx,cy+yoff,drift*pulse*(1+0.08*exitq),rot,10*exitq,al)
        elif st=='letters':
            n=len(lets); 
            for k,l in enumerate(lets):
                dk=dt-k*0.05
                if dk<0: continue
                e=eback(dk/0.22); a=min(1.0,dk*10)*al
                off=(1-e)*(90 if k%2==0 else -90)
                paste_xf(big,l,cx,cy+off,(0.9+0.1*e)*drift*pulse*(1+0.08*exitq),rot+(1-e)*(10 if k%2 else -10),max(0,10*(1-dk/0.2)),a)
            hit=math.exp(-max(dt-0.05*(n-1),0)/0.14)*0.6
        elif st=='echo':
            e=eback(dt/0.3); sc=(0.85+0.15*e)*drift*pulse*(1+0.08*exitq)
            for k in range(3,0,-1):
                paste_xf(bigO,ol,cx,cy,sc*(1+0.06*k*(0.45+bass)),rot,0,al*(0.5-0.12*k)*min(1,dt*8))
            paste_xf(big,fill,cx,cy,sc,rot,0,al*min(1.0,dt*10))
        else: # whip
            e=eout(dt/0.26); dirn=-1 if (ln['cx']<=960) else 1
            ox=dirn*(1-e)*1100; kx=int(2+70*(1-e)**2)|1
            sp=cv2.blur(fill,(kx,1)) if kx>3 else fill
            exo=(1.0-exitq)
            paste_xf(big,sp,cx+ox-dirn*exitq*500,cy,drift*pulse,rot,0,al*min(1.0,dt*12))
        return hit
    # --------------- particles + sparks (half-res canvas, additive)
    def particles(s,t,cx,cy,z):
        hw,hh=W//2,H//2; L=np.zeros((hh,hw),np.float32); P=s.pp
        px=(P['x']+P['vx']*t-(cx-1056)*P['d']*0.9)%W; py=(P['y']+P['vy']*t+(cy-800)*P['d']*0.5)%H
        tw=0.55+0.45*np.sin(t*P['f']+P['ph'])
        for k in range(len(px)):
            r=P['r'][k]*P['d'][k]*0.5; a=tw[k]*(0.25+0.6*P['d'][k])
            if r<0.6: L[int(py[k]/2)%hh,int(px[k]/2)%hw]+=a*0.8
            else: cv2.circle(L,(int(px[k]/2),int(py[k]/2)),max(1,int(round(r))),float(a),-1,cv2.LINE_AA)
        for (tb,ox,ang,sp) in s.sp:
            dt=t-tb
            if dt<0 or dt>1.5: continue
            for a_,v in zip(ang,sp):
                x=ox+math.cos(a_)*v*dt; y=H*0.42+math.sin(a_)*v*dt+0.5*1400*dt*dt
                x2=ox+math.cos(a_)*v*(dt-0.03); y2=H*0.42+math.sin(a_)*v*(dt-0.03)+0.5*1400*(dt-0.03)**2
                fade=max(0,1-dt/1.4)
                cv2.line(L,(int(x/2),int(y/2)),(int(x2/2),int(y2/2)),float(fade*1.2),1,cv2.LINE_AA)
        L=cv2.GaussianBlur(L,(0,0),0.9)
        return cv2.resize(L,(W,H),interpolation=cv2.INTER_LINEAR)
if __name__=='__main__':
    mode=sys.argv[1]; r=R()
    if mode=='test':
        os.makedirs(os.path.join(PKG,'test'),exist_ok=True)
        for tt in [float(x) for x in sys.argv[2:]]:
            t0=time.time(); f=r.frame(int(tt*FPS)); cv2.imwrite(os.path.join(PKG,'test',f'f_{tt:06.1f}.png'),f); print(tt,round(time.time()-t0,2),'s',flush=True)
    elif mode=='part':
        a,b,name=int(sys.argv[2]),int(sys.argv[3]),sys.argv[4]
        p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgr24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-c:v','libx264','-preset','veryfast','-crf','17','-pix_fmt','yuv420p',name],stdin=subprocess.PIPE)
        for i in range(a,b):
            p.stdin.write(r.frame(i).tobytes())
            if (i-a)%150==0: print(name,i-a,'/',b-a,flush=True)
        p.stdin.close(); p.wait()
