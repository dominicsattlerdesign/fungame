"""Komponiert Musik und Soundeffekte vollständig synthetisch. Aufruf: python3 tools/make_audio.py (benötigt numpy, scipy, ffmpeg)"""
import numpy as np, os, subprocess, sys
from scipy.signal import butter,sosfilt,fftconvolve
from concurrent.futures import ProcessPoolExecutor
SR=44100; OUT=os.path.abspath(os.path.join(os.path.dirname(__file__),'../game/audio'))+'/'
rng=np.random.default_rng(3); mt=lambda n:440*2**((n-69)/12)
def T(d): return np.arange(int(d*SR))/SR
def env(n,a,r,s=1.0):
    e=np.ones(n)*s; A=min(n,int(a*SR)); e[:A]=np.linspace(0,1,A); R=min(n,int(r*SR)); e[-R:]*=np.linspace(1,0,R)**1.5; return e
def filt(x,f,t='low',o=2): return sosfilt(butter(o,np.array(f)/(SR/2),t,output='sos'),x)
# --- Instrumente
def marimba(f,d,v): t=T(max(d,.9)); return v*(np.sin(2*np.pi*f*t)*np.exp(-t*5)+.35*np.sin(2*np.pi*f*3.93*t)*np.exp(-t*14)+.12*np.sin(2*np.pi*f*9.2*t)*np.exp(-t*30))
def bell(f,d,v): t=T(max(d,1.8)); return v*.6*(np.sin(2*np.pi*f*t+1.2*np.exp(-t*3)*np.sin(2*np.pi*f*3.5*t))*np.exp(-t*2.6)+.3*np.sin(2*np.pi*f*2*t)*np.exp(-t*4))
def pluck(f,d,v):
    n=int(max(d,1.1)*SR); t=np.arange(n)/SR; o=0
    for k in range(1,9): o=o+np.sin(2*np.pi*f*k*(1+.0002*k*k)*t+k)*np.exp(-t*(2.2+k*1.1))*np.sin(np.pi*k*.21)/k
    return v*.9*o*env(n,.002,.15)
def flute(f,d,v):
    t=T(d+.12); vib=1+.005*np.sin(2*np.pi*5.2*t)*np.clip(t*3-.4,0,1); ph=2*np.pi*np.cumsum(f*vib)/SR; n=filt(rng.normal(size=len(t)),[f*.8,min(f*3,15000)],'band')*.05
    return v*.6*(np.sin(ph)+.28*np.sin(2*ph)+.1*np.sin(3*ph)+n)*env(len(t),.05,.14)
def strings(f,d,v):
    t=T(d+.35); o=0
    for dt in(-.12,-.05,.06,.13): p=(f*2**(dt/12)*t+dt*7)%1; o=o+(2*p-1)
    return v*.22*filt(o,min(f*5,5200))*env(len(t),.18,.4)
def brass(f,d,v):
    t=T(d+.1); o=0; e=env(len(t),.05,.12)
    for k in range(1,9): o=o+np.sin(2*np.pi*f*k*t)*e**(1+k*.35)/k**1.1
    return v*.42*o
def bass(f,d,v): t=T(d+.05); return v*np.tanh(1.6*(np.sin(2*np.pi*f*t)+.4*np.sin(4*np.pi*f*t)+.12*np.sin(6*np.pi*f*t))*np.exp(-t*1.8))*env(len(t),.006,.07)*.8
def kick(v=1): t=T(.28); return v*np.sin(2*np.pi*(48*t+26*(1-np.exp(-t*32))/3.2))*np.exp(-t*13)
def snare(v=1): t=T(.2); return v*(filt(rng.normal(size=len(t)),[1200,9000],'band')*np.exp(-t*24)*.7+.4*np.sin(2*np.pi*190*t)*np.exp(-t*30))
def hat(v=1): t=T(.06); return v*filt(rng.normal(size=len(t)),7500,'high')*np.exp(-t*70)*.4
def shaker(v=1): t=T(.1); return v*filt(rng.normal(size=len(t)),[4500,11000],'band')*np.sin(np.pi*t/.1)**2*.3
def tom(f,v=1): t=T(.35); return v*np.sin(2*np.pi*(f*t+f*.02*(1-np.exp(-t*20))))*np.exp(-t*9)
def clap(v=1): t=T(.16); e=sum(np.exp(-np.maximum(t-d,0)*(60 if d<.02 else 28))*(t>=d) for d in(0,.011,.022)); return v*filt(rng.normal(size=len(t)),[900,5000],'band')*e*.35
class Song:
    def __init__(s,bpm,bars,beats=4): s.b=60/bpm; s.bt=beats; s.n=int(bars*beats*s.b*SR); s.d=np.zeros((s.n,2)); s.w=np.zeros((s.n,2))
    def put(s,beat,x,pan=0,wet=.25):
        i=int(beat*s.b*SR)%s.n; idx=(i+np.arange(len(x)))%s.n; l,r=np.cos((pan+1)*np.pi/4),np.sin((pan+1)*np.pi/4); st=np.stack([x*l,x*r],1); np.add.at(s.d,idx,st); 
        if wet: np.add.at(s.w,idx,st*wet)
    def mel(s,ins,notes,v=.3,pan=0,start=0,tr=0,wet=.3):
        """Notenfolge 'Ton:Länge' in Schlägen, r=Pause"""
        N={'c':0,'d':2,'e':4,'f':5,'g':7,'a':9,'b':11}; b=start
        for tok in notes.split():
            n,l=tok.split(':'); l=float(l)
            if n!='r': m=N[n[0]]+(n.count('#')-n[1:].count('b'))+12*(int(n[-1])+1)+tr; s.put(b,ins(mt(m),l*s.b*.95,v*(.9+.2*rng.random())),pan,wet)
            b+=l
        return b
    def out(s,name,loud=.17):
        t=T(2.0); ir=np.stack([filt(rng.normal(size=len(t)),6500)*np.exp(-t*3.4) for _ in(0,1)],1); ir/=np.sqrt((ir**2).sum(0)); pre=min(len(ir),s.n); w=np.concatenate([s.w[-pre:],s.w]); wet=np.stack([fftconvolve(w[:,i],ir[:,i])[pre:pre+s.n] for i in(0,1)],1)
        x=s.d+wet*.8; x*=loud/np.sqrt((x**2).mean()); x=np.tanh(x*1.05); write(x,'music/'+name)
def write(x,name,q=5):
    x=np.clip(x,-1,1); x=x if x.ndim==2 else x[:,None]
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ar',str(SR),'-ac',str(x.shape[1]),'-i','-','-c:a','libvorbis','-q:a',str(q),OUT+name+'.ogg'],input=x.astype(np.float32).tobytes(),check=True)
CH={'C':(60,64,67),'Dm':(62,65,69),'Em':(64,67,71),'F':(65,69,72),'G':(67,71,74),'Am':(57,60,64),'Bb':(58,62,65),'A':(57,61,64),'D':(62,66,69),'E':(64,68,71),'Gm':(55,58,62),'Eb':(63,67,70),'Ab':(56,60,63),'Cm':(60,63,67),'Fm':(53,56,60),'G7':(55,59,65),'Bm':(59,62,66),'F#m':(54,57,61)}
def comp(s,prog,style,v=1,start=0):
    for b,c in enumerate(prog):
        ch=CH[c]; o=start+b*s.bt; root=ch[0]-24 if ch[0]>=60 else ch[0]-12
        if 'pad' in style:
            for i,n in enumerate(ch): s.put(o,strings(mt(n),s.bt*s.b,.26*v),(i-1)*.5,.4)
        if 'arp' in style:
            for i in range(s.bt*2): s.put(o+i*.5,pluck(mt([ch[0],ch[1],ch[2],ch[1]+12,ch[2],ch[1],ch[2],ch[0]+12][i%8]),.4,.2*v),.35,.3)
        if 'mar' in style:
            for i,k in enumerate((0,.75,1.5,2,2.75,3.5)): 
                if k<s.bt: s.put(o+k,marimba(mt(ch[i%3]+12),.3,.17*v),-.35,.2)
        if 'bass' in style:
            for k,n in((0,root),(1.5,root+7),(2,root),(3.5,root+7)): 
                if k<s.bt: s.put(o+k,bass(mt(n),.7*s.b,.34*v),0,.02)
        if 'drive' in style:
            for i in range(s.bt*2): s.put(o+i*.5,bass(mt(root+(12 if i%4==3 else 0)),.4*s.b,.33*v),0,.02)
        if 'soft' in style:
            s.put(o,bass(mt(root),2*s.b,.24*v),0,.05)
def drums(s,bars,kind,start=0):
    for b in range(bars):
        o=start+b*s.bt
        if kind=='light':
            s.put(o,kick(.5),0,0); s.put(o+2.5 if s.bt>3 else o+1.5,kick(.3),0,0)
            for i in range(s.bt*2): s.put(o+i*.5,shaker(.5 if i%2 else .85),.4,.1)
            for k in range(1,s.bt,2): s.put(o+k,clap(.38),-.2,.2)
        if kind=='drive':
            for k in(0,1.5,2,3): s.put(o+k,kick(.75),0,0)
            for k in(1,3): s.put(o+k,snare(.42),.1,.15)
            for i in range(8): s.put(o+i*.5,hat(.7 if i%2 else .4),.35,.05)
            if b%4==3:
                for i,f in enumerate((180,150,120,95)): s.put(o+3+i*.25,tom(f,.5),(i-1.5)*.3,.2)
        if kind=='boss':
            for k in(0,.75,2,2.75): s.put(o+k,tom(75,.8),-.2,.15)
            for k in(1,3): s.put(o+k,clap(.7),0,.2); s.put(o+k,tom(130,.45),.3,.15)
            for i in range(8): s.put(o+i*.5,hat(.5),.35,.05)
def menu():
    s=Song(92,16); P=['C','G','Am','F','C','G','F','G','F','G','Em','Am','F','G','C','G']; comp(s,P,'pad arp soft'); drums(s,8,'light',32)
    m='e5:1.5 g5:.5 c6:2 b5:1.5 g5:.5 d5:2 c5:1 d5:1 e5:1 a5:1 g5:1.5 f5:.5 a4:2 e5:1.5 g5:.5 c6:2 d6:1 b5:1 g5:2 a5:1 g5:1 f5:1 e5:1 d5:2 g5:2 '
    n='a5:1 c6:1 f6:1.5 e6:.5 d6:1.5 b5:.5 g5:2 g5:1 b5:1 e6:1.5 d6:.5 c6:2 a5:2 a5:1 g5:1 f5:1 a5:1 b5:1 c6:1 d6:2 c6:3 r:1 r:4'
    e=s.mel(flute,m,.24,-.15,wet=.5); s.mel(flute,n,.22,-.15,e,wet=.5); s.mel(bell,n,.1,.3,e,wet=.5); s.out('menu')
def forest():
    s=Song(112,32); A=['C','Am','F','G']*2; B=['F','G','Em','Am','Dm','G','C','C']; P=A+A+B+A; comp(s,P,'mar bass'); comp(s,P[8:24],'pad',.7,32); drums(s,28,'light',16)
    a='g5:.5 e5:.5 c5:.5 e5:.5 g5:1 c6:1 b5:.5 a5:.5 e5:.5 a5:.5 c6:2 a5:.5 g5:.5 f5:.5 a5:.5 c6:1 a5:1 g5:1.5 a5:.5 b5:1 g5:1 e6:1 d6:.5 c6:.5 g5:2 a5:.5 b5:.5 c6:.5 a5:.5 e5:2 f5:.5 g5:.5 a5:.5 c6:.5 d6:1 c6:1 b5:1 g5:.5 b5:.5 c6:2 '
    b='c6:1.5 a5:.5 f5:1 a5:1 b5:1.5 g5:.5 d6:2 b5:1 g5:1 e5:1 g5:1 a5:3 r:1 f5:.5 a5:.5 d6:1 c6:1 a5:1 b5:.5 d6:.5 g6:1 f6:1 d6:1 e6:1.5 d6:.5 c6:1 g5:1 c6:3 r:1 '
    s.mel(marimba,a,.34,0,0); s.mel(flute,a,.2,-.2,32,wet=.4); s.mel(pluck,a,.2,.3,32); s.mel(flute,b,.22,-.2,64,wet=.4); s.mel(bell,b,.08,.4,64,12); s.mel(marimba,a,.3,.1,96); s.mel(flute,a,.16,-.2,96,wet=.4); s.out('forest')
def village():
    s=Song(84,16,3); P=['F','C','Dm','Bb','F','C','Bb','C','Bb','F','Gm','Dm','Bb','C','F','F']; comp(s,P,'arp soft pad',.9)
    m='a4:1 c5:1 f5:1 e5:2 c5:1 d5:1 f5:1 a5:1 g5:3 a5:1 g5:1 f5:1 e5:1 g5:1 c6:1 bb5:1 a5:1 f5:1 g5:3 d6:2 bb5:1 c6:1 a5:1 f5:1 g5:1 bb5:1 a5:.5 g5:.5 f5:2 d5:1 bb4:1 d5:1 f5:1 g5:1 a5:1 g5:1 f5:3 r:3'
    s.mel(flute,m,.24,-.2,wet=.5); s.mel(bell,m,.07,.35,wet=.6); s.out('village',.13)
def cave():
    s=Song(80,16); P=['Am','F','C','G','Am','F','Dm','E']*2; comp(s,P,'pad soft'); 
    m='a5:1 e5:.5 a5:.5 c6:2 a5:1 f5:.5 a5:.5 c6:2 g5:1 e5:.5 g5:.5 c6:2 b5:1.5 d6:.5 b5:2 e6:1 d6:.5 c6:.5 a5:2 c6:1 a5:.5 f5:.5 a5:2 d6:1 c6:.5 b5:.5 a5:2 g#5:2 b5:2 '
    s.mel(bell,m,.2,.2,wet=.7); s.mel(pluck,m,.2,-.3,32,-12,.5); s.mel(bell,m,.14,.2,32,wet=.7); s.out('ruins',.14)
def chase():
    s=Song(152,16); P=['Am','G','F','E','Am','G','F','E','C','G','Am','Em','F','C','Dm','E']; comp(s,P,'drive mar'); drums(s,16,'drive')
    m='a5:.5 a5:.5 b5:.5 c6:.5 b5:.5 a5:.5 e5:1 g5:.5 g5:.5 a5:.5 b5:.5 a5:.5 g5:.5 d5:1 f5:.5 a5:.5 c6:.5 a5:.5 f6:1 e6:.5 d6:.5 e6:1 b5:.5 g#5:.5 e5:2 '
    n='e6:1 c6:.5 g5:.5 c6:.5 e6:.5 g6:1 d6:1 b5:.5 g5:.5 b5:.5 d6:.5 g5:1 c6:1 a5:.5 e5:.5 a5:.5 c6:.5 e6:1 b5:2 g5:1 b5:1 a5:.5 c6:.5 f6:1 e6:.5 d6:.5 c6:1 g5:.5 c6:.5 e6:1 d6:.5 c6:.5 g5:1 f5:.5 a5:.5 d6:1 c6:.5 b5:.5 a5:1 b5:1 g#5:1 e5:2'
    e=s.mel(brass,m+m,.24,.1); s.mel(marimba,m+m,.2,-.3,0,12); s.mel(brass,n,.24,.1,e); s.mel(flute,n,.16,-.2,e); s.out('chase',.2)
def boss():
    s=Song(126,16); P=['Cm','Cm','Ab','G','Cm','Cm','Fm','G','Ab','Eb','Bb','Cm','Ab','Fm','G','G']; comp(s,P,'drive pad'); drums(s,16,'boss')
    m='c5:1 eb5:.5 c5:.5 g4:1 c5:.5 d5:.5 eb5:.5 d5:.5 c5:.5 b4:.5 c5:2 eb5:1 c5:.5 ab4:.5 eb5:1 f5:1 g5:1 f5:.5 d5:.5 b4:2 ' ; m2='c5:1 eb5:.5 c5:.5 g4:1 c5:.5 d5:.5 eb5:.5 f5:.5 g5:.5 ab5:.5 g5:2 ab5:1 g5:.5 f5:.5 c5:1 f5:1 g5:1 d5:1 b4:2 '
    n='c6:1.5 bb5:.5 ab5:1 eb5:1 g5:1.5 ab5:.5 bb5:2 d6:1 bb5:1 f5:1 bb5:1 c6:2 g5:2 ab5:1 c6:1 eb6:1.5 d6:.5 c6:1 ab5:1 f5:2 g5:1 b5:1 d6:1 f6:1 eb6:1 d6:1 b5:2'
    e=s.mel(brass,m+m2,.28,.1); s.mel(pluck,m+m2,.25,-.3,0,-12); s.mel(brass,n,.22,.1,e); s.mel(bell,n,.1,-.3,e); s.out('boss',.2)
def victory():
    s=Song(120,8); P=['F','G','Em','Am','F','G','C','C']; comp(s,P,'mar bass pad'); drums(s,8,'light'); m='a5:.5 c6:.5 f6:1 e6:.5 d6:.5 c6:1 b5:.5 d6:.5 g6:1 f6:.5 e6:.5 d6:1 e6:1 b5:.5 g5:.5 b5:1 e6:1 c6:3 r:1 a5:.5 c6:.5 f6:1 a6:1 g6:1 f6:.5 e6:.5 d6:1 g5:1 b5:1 c6:1 e6:.5 g6:.5 c7:2 r:4'; s.mel(brass,m,.22,.1,0,-12); s.mel(flute,m,.2,-.2); s.mel(bell,m,.12,.3); s.out('victory')
# --- Effekte
def sw(f0,f1,d,k=1,shape='sin'):
    t=T(d); f=f0*(f1/f0)**((t/d)**k); p=np.cumsum(f)/SR; return np.sin(2*np.pi*p) if shape=='sin' else 2*(p%1)-1 if shape=='saw' else np.sign(np.sin(2*np.pi*p))*.6 if shape=='sq' else 4*np.abs(p%1-.5)-1
def nb(d,lo,hi): return filt(rng.normal(size=int(d*SR)),[lo,hi],'band')
class A(np.ndarray):
    '''Array, das beim Addieren unterschiedlich lange Klänge auffüllt'''
    def __add__(s,o):
        if np.ndim(o)==0 or len(o)==len(s): return np.ndarray.__add__(s,o)
        n=max(len(s),len(o)); y=np.zeros(n); y[:len(s)]+=np.asarray(s); y[:len(o)]+=np.asarray(o); return y.view(A)
    __radd__=__add__
def dec(x,k,a=.004): x=np.asarray(x); t=np.arange(len(x))/SR; return (x*np.exp(-t*k)*np.clip(t/a,0,1)*np.clip((len(x)/SR-t)/.01,0,1)).view(A)
def seq(parts,tail=0):
    n=max(int(o*SR)+len(x) for o,x in parts)+int(tail*SR); y=np.zeros(n)
    for o,x in parts: i=int(o*SR); y[i:i+len(x)]+=x
    return y
def bubb(f,d=.09): return dec(sw(f,f*1.9,d,1.5),22)
def babble(base,n,seed,spread=5,fm=2):
    g=np.random.default_rng(seed); p=[];o=0
    for i in range(n): d=.07+.05*g.random(); f=base*2**(g.integers(-spread,spread)/12); t=T(d); p.append((o,.6*np.sin(2*np.pi*f*t+fm*np.sin(2*np.pi*f*2*t)*np.sin(np.pi*t/d))*np.sin(np.pi*t/d)**.6)); o+=d+.02
    return seq(p)
S={
'jump':lambda:dec(sw(260,620,.2,.7,'tri'),9)*.6,'jump2':lambda:seq([(0,dec(sw(380,900,.2,.7,'tri'),9)*.6),(.03,dec(nb(.18,2500,9000),18)*.35)]),
'land':lambda:dec(nb(.14,90,900),30)*1.6+dec(sw(140,70,.14),26)*.6,'step1':lambda:dec(nb(.07,500,3200),60)*.9,'step2':lambda:dec(nb(.07,380,2600),60)*.9,'step3':lambda:dec(nb(.08,600,3800),55)*.8,
'coin':lambda:seq([(0,bell(988,.1,.5)[:int(.08*SR)]),(.07,bell(1319,.4,.6)[:int(.5*SR)]*np.linspace(1,0,int(.5*SR)))]),
'crystal':lambda:seq([(i*.055,bell(f,.5,.4)) for i,f in enumerate((1047,1319,1568,2093))]),'star':lambda:seq([(i*.08,bell(f,.6,.4)) for i,f in enumerate((784,988,1175,1568,1976,2349))]),
'pickup':lambda:seq([(i*.07,marimba(f,.3,.6)) for i,f in enumerate((523,659,784,1047))]),
'magic':lambda:seq([(0,dec(sw(500,1600,.45,1),5)*.25),(0,dec(nb(.5,3000,10000),7)*.35)]+[(i*.05,bell(f,.4,.18)) for i,f in enumerate((1175,1480,1760,2217,2637))]),
'shoot':lambda:dec(sw(1400,500,.2,.6),11)*.45+dec(nb(.2,2500,8000),20)*.3,'punch':lambda:seq([(0,dec(nb(.12,250,2200),28)*1.3),(0,dec(sw(190,70,.18),14)*.9)]),'whoosh':lambda:nb(.26,500,3000)*np.sin(np.pi*T(.26)/.26)**2*.8,
'cloud':lambda:seq([(0,nb(.4,500,2500)*np.sin(np.pi*T(.4)/.4)**2*.4),(.02,dec(sw(300,520,.35),6)*.35),(.08,bell(880,.4,.25))]),
'grow':lambda:seq([(i*.07,bubb(260*2**(i/12*1.6),.12)*.5) for i in range(16)]+[(0,dec(nb(1.2,700,3500),1.6,.2)*.15)]),
'plate':lambda:dec(nb(.12,150,1500),30)*1.0+dec(sw(220,150,.18),16)*.6,'lever':lambda:seq([(0,dec(nb(.06,900,5000),50)*.8),(.09,dec(nb(.09,300,2500),35)*1.0)]),
'gate':lambda:filt(rng.normal(size=int(1.1*SR)),260)*3.2*env(int(1.1*SR),.1,.3)*(.7+.3*np.sin(2*np.pi*13*T(1.1)))+0,'stone':lambda:filt(rng.normal(size=int(1.2*SR)),340)*2.2*env(int(1.2*SR),.05,.05)*(.75+.25*np.sin(2*np.pi*9*T(1.2))),
'crack':lambda:seq([(i*.035,dec(nb(.2,180+i*60,2600),20)*(1-.12*i)) for i in range(6)]),
'success':lambda:seq([(i*.11,brass(mt(n),.14 if i<4 else .6,.4)+bell(mt(n+12),.5,.25)[:int((.24 if i<4 else .7)*SR)]) if False else (i*.11,marimba(mt(n),.4,.5)) for i,n in enumerate((60,64,67,72,76,79))]+[(.55,x) for x in(bell(1047,1,.3),bell(1319,1,.25),bell(1568,1,.25))]),
'wrong':lambda:seq([(0,dec(sw(300,240,.2,1,'tri'),6)*.5),(.2,dec(sw(240,150,.4,1,'tri'),5)*.5)]),'hurt':lambda:seq([(0,dec(sw(700,300,.22,1,'tri'),8)*.5),(0,dec(nb(.1,400,3000),30)*.6)]),
'pop':lambda:dec(sw(400,1300,.09),22)*.8+dec(nb(.09,1500,8000),40)*.4,'bubble':lambda:seq([(i*.06,bubb(400+i*90)) for i in range(4)]),'poof':lambda:dec(nb(.4,300,3500),9)*1.0+dec(sw(500,120,.3),9)*.4,
'stun':lambda:seq([(i*.09,bell(f,.3,.22)) for i,f in enumerate((1568,1319,1568,1319))]),'splash':lambda:dec(nb(.6,500,7000),7)*.8+seq([(.1+i*.05,bubb(500+80*i)*.4) for i in range(5)]+[(0,np.zeros(int(.6*SR)))])[:int(.6*SR)],
'chest':lambda:seq([(0,dec(nb(.1,600,3000),30)*.7),(.1,dec(sw(200,330,.3,1,'saw'),7)*.12)]+[(.3+i*.08,bell(f,.7,.35)) for i,f in enumerate((659,784,988,1319,1568))]),
'checkpoint':lambda:seq([(i*.12,bell(f,.8,.4)) for i,f in enumerate((659,880,1319))]),'ui_move':lambda:dec(sw(620,700,.06),30)*.4,'ui_ok':lambda:seq([(0,marimba(784,.2,.45)[:int(.12*SR)]),(.07,marimba(1175,.3,.5))]),'ui_back':lambda:seq([(0,marimba(784,.2,.45)[:int(.12*SR)]),(.07,marimba(523,.3,.5))]),
'charge':lambda:sw(160,900,1.4,1.3,'tri')*.3*env(int(1.4*SR),.1,.1)*(.8+.2*np.sin(2*np.pi*18*T(1.4))),'cannon':lambda:np.tanh(seq([(0,dec(nb(.9,40,900),5)*3),(0,dec(sw(160,35,.7),5)*1.6),(.05,dec(nb(.5,2000,8000),9)*.4)])),
'boss_stomp':lambda:np.tanh(dec(sw(110,32,.7),5)*1.8+dec(nb(.7,50,500),7)*1.6),'boss_roar':lambda:np.tanh(sw(170,85,1.0,1,'saw')*env(int(SR*1.0),.1,.4)*(1+.6*np.sin(2*np.pi*27*T(1.0)))*.5),'boss_hurt':lambda:seq([(0,dec(sw(420,130,.5,1,'tri'),4)*.7),(.0,dec(nb(.2,300,2500),16)*.8)]),
'spit':lambda:dec(sw(220,640,.16),10)*.6+dec(nb(.12,700,4000),25)*.5,'wheel':lambda:seq([(i*.09,dec(nb(.05,700,4500),60)*.7) for i in range(3)]),'laser':lambda:sw(660,662,1.5)*.12*env(int(1.5*SR),.2,.3)+sw(990,993,1.5)*.07*env(int(1.5*SR),.2,.3),
'roll':lambda:filt(rng.normal(size=int(2*SR)),180)*4*(.7+.3*np.sin(2*np.pi*3*T(2))),'cheer':lambda:seq([(0,babble(620,3,1)*.5),(.05,babble(820,3,2)*.5),(.3,dec(sw(600,1100,.3,1,'tri'),6)*.4)]),'laugh':lambda:seq([(i*.13,dec(sw(760-i*20,560,.1,1,'tri'),14)*.6) for i in range(5)]),'sad':lambda:dec(sw(520,300,.6,1,'tri'),3)*.45,'gasp':lambda:dec(sw(420,1050,.25,.5,'tri'),6)*.45,
'talk_owl':lambda:babble(330,7,3,4,1.2)*.8,'talk_snail':lambda:babble(170,6,4,3,1.5)*.9,'talk_squirrel':lambda:babble(900,9,5,6,1)*.6,'talk_hedgehog':lambda:babble(560,7,6)*.7,'talk_frog':lambda:babble(210,6,7,4,3)*.8,'talk_fox':lambda:babble(650,7,8)*.7,'talk_king':lambda:babble(110,8,9,4,3)*1.0,'talk_hero':lambda:babble(520,6,10)*.6,
# Tierstimmen für Hörrätsel
'tier_frosch':lambda:seq([(o,dec(sw(190,240,.28,1,'saw')*(np.sin(2*np.pi*32*T(.28))>-.2),5)*.5) for o in(0,.4,1.0,1.4)]),
'tier_eule':lambda:seq([(o,sw(f,f*.93,d)*env(int(d*SR),.06,.15)*.6) for o,f,d in((0,390,.35),(.75,390,.15),(.95,385,.15),(1.15,395,.6))]),
'tier_biene':lambda:filt(sw(220,235,1.8,1,'saw'),1800)*.5*env(int(1.8*SR),.3,.4)*(.8+.2*np.sin(2*np.pi*6*T(1.8))),
'tier_vogel':lambda:seq([(o,dec(sw(a,b,.11),9)*.5) for o,a,b in((0,2600,3700),(.14,3700,2900),(.3,2700,3900),(.44,3900,3000),(.8,3200,4300),(.95,4300,3100),(1.1,3200,4300),(1.25,4300,3100))]),
'tier_kuckuck':lambda:seq([(o,(np.sin(2*np.pi*f*T(.3))+.2*np.sin(4*np.pi*f*T(.3)))*env(int(.3*SR),.03,.12)*.6) for o,f in((0,740),(.38,587),(1.1,740),(1.48,587))]),
'tier_katze':lambda:(lambda t:(lambda f:np.tanh(filt((2*((np.cumsum(f)/SR)%1)-1),[500,3200],'band')*2)*env(len(t),.12,.3)*.6)(520+260*np.sin(np.pi*(t/.9)**.7)))(T(.9)),
'tier_hund':lambda:seq([(o,np.tanh(filt(sw(420,240,.17,1,'saw'),[300,2400],'band')*4+nb(.17,500,2500)*.8)*env(int(.17*SR),.01,.09)*.7) for o in(0,.3,.95,1.25)]),
'tier_kuh':lambda:(lambda t:filt(2*((np.cumsum(130+45*np.sin(np.pi*np.clip(t/1.5,0,1))-20*t)/SR)%1)-1,900)*env(len(t),.2,.4)*.9)(T(1.7)),
'tier_specht':lambda:seq([(o+i*.055,dec(nb(.04,700,3500),90)*1.3) for o in(0,1.0) for i in range(9)]),
'bird1':lambda:seq([(o,dec(sw(a,b,.09),10)*.35) for o,a,b in((0,3400,4200),(.12,4200,3500),(.24,3400,4400))]),'bird2':lambda:seq([(i*.16,dec(sw(2900-i*150,2500,.12),8)*.35) for i in range(4)]),
}
def loop(x,f=.5): n=int(f*SR); w=np.linspace(0,1,n)[:,None]; y=x[:-n].copy(); y[:n]=y[:n]*np.sqrt(w)+x[-n:]*np.sqrt(1-w); return y
def amb_forest():
    n=int(24.5*SR); t=np.arange(n)/SR; L=[]
    for k in(0,1):
        w=filt(rng.normal(size=n),[200,1400],'band')*(.55+.3*np.sin(2*np.pi*t/8.0+k)+.15*np.sin(2*np.pi*t/3+k))*.16
        for i in range(11):
            x=S[['bird1','bird2','bird1','tier_vogel'][rng.integers(4)]]()*(.05+.10*rng.random()); o=int(rng.random()*(n-len(x))); w[o:o+len(x)]+=x
        L.append(w)
    write(loop(np.stack(L,1)),'sfx/amb_forest',4)
def amb_water(): n=int(8.5*SR); x=np.stack([filt(rng.normal(size=n),[300,5200],'band')*.35+filt(rng.normal(size=n),240)*.9 for _ in(0,1)],1); write(loop(x),'sfx/amb_water',4)
def amb_fire():
    n=int(6.5*SR); x=filt(rng.normal(size=n),400)*.5
    for i in range(70): c=dec(nb(.03,1000,7000),120)*(.3+rng.random()); o=rng.integers(n-len(c)); x[o:o+len(c)]+=c
    write(loop(x[:,None]),'sfx/amb_fire',4)
def fx(k):
    import zlib; global rng; rng=np.random.default_rng(zlib.crc32(k.encode())); x=np.asarray(S[k]()); p=np.abs(x).max(); x=x/p*min(.85,p*1.0+.15); r=np.zeros(int(.25*SR)); x=np.r_[x,r]; d=int(.031*SR)
    for g,m in((.16,1),(.10,2.3),(.06,3.9)): y=np.zeros_like(x); q=int(d*m); y[q:]=x[:-q]*g; x=x+y
    write(x,'sfx/'+k,5); return k
def run(j): return fx(j) if isinstance(j,str) else j()
if __name__=='__main__':
    J=[menu,forest,village,cave,chase,boss,victory,amb_forest,amb_water,amb_fire]+list(S); J=[j for j in J if len(sys.argv)<2 or (j if isinstance(j,str) else j.__name__) in sys.argv]
    with ProcessPoolExecutor(3) as p: list(p.map(run,J))
    print(len(J),'Audiodateien')
