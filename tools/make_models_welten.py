"""3D-Objekte der Welten 2-6 (gleiche Werkzeuge wie make_models.py). Aufruf: python3 tools/make_models_welten.py [name ...]"""
import make_models as mm, sys, io, contextlib
from make_models import *
mm.L.clear(); pi=math.pi; RX=rot(pi/2)
def ring(m,R,r,mat,col,c=(0,0,0),n=28,axis='y',seg=10,**k):
    a=np.linspace(0,2*pi,n+1); o=np.zeros(n+1); p={'y':np.c_[np.cos(a)*R,o,np.sin(a)*R],'z':np.c_[np.cos(a)*R,np.sin(a)*R,o]}[axis]; return m.tube(p+np.array(c),r,mat,col,seg=seg,cap=False,**k)
def disc(m,r,h,mat,col,c=(0,0,0),seg=24): m.lathe([(0,-h/2),(r*.94,-h/2),(r,-h*.3),(r,h*.3),(r*.94,h/2),(0,h/2)],mat,col,seg=seg); return m.xf(len(m.v)-1,RX,c)
def branch(m,p,d,L,r,depth,g,mat,col,tip,spread=.55,k=2):
    e=p+d*L; q=curve(p,e,L*.12,5,int(g.integers(999))); m.tube(q,np.linspace(r,r*.72,5),mat,tip if depth==0 else col,seg=7,grad=col)
    if depth==0: m.blob(e,r*.95,mat,tip,sub=1); return
    for i in range(k+(g.random()<.35)): n=d+g.normal(size=3)*spread*[1,.6,.5]+[0,0,.18]; branch(m,q[-1],n/np.linalg.norm(n),L*(.62+.2*g.random()),r*.72,depth-1,g,mat,col,tip,spread,k)
# ------------------------------------------------------------------ Unterwasserreich
def koralle(col,tip,seed,h=1.1,r=.26,depth=4,mat='solid_leaf'): m=M(); g=np.random.default_rng(seed); [branch(m,np.array([x,y,-.2]),np.array([x*.5,y*.4,1.])/np.linalg.norm([x*.5,y*.4,1.]),h*s,r*s,depth,g,mat,col,tip) for x,y,s in((0,0,1),(.5,.2,.7),(-.45,-.1,.75))]; return m
@model
def korall_rot(): return koralle('e8445a','ffb08a',3)
@model
def korall_violett(): return koralle('8a4ae0','ff9af0',7,1.35,.3)
@model
def korall_gelb(): return koralle('f0912a','fff08a',12,.95,.22)
@model
def korall_klein(): return koralle('ff6a9a','ffe0c8',21,.34,.08,3)
@model
def korall_hirn():
    m=M(); v,f=mm.ICO[5]; p=v*[1.05,.95,.72]; w=np.sin(9*p[:,0]+3*np.sin(5*p[:,1])+2*np.sin(6*p[:,2]))*np.cos(7*p[:,1]+2*np.sin(6*p[:,0])); p=p*(1+.055*w)[:,None]; p[:,2]=np.maximum(p[:,2],-.25); t=np.clip(w*.5+.5,0,1)[:,None]; m.add(p,f,'plain',C('2f9a8a')*(1-t)+C('8af5cc')*t); return m
@model
def korall_rohr():
    m=M(); g=np.random.default_rng(5)
    for i in range(9): a=i*2.4; q=.13*i**.5*2.1; h=.7+g.random()*1.3; r=.15+.06*g.random(); c=['ffb03a','ff7a5a','ffd86a'][i%3]; m.lathe([(r*.7,-.2),(r*.85,h*.5),(r,h),(r*1.12,h+.06),(r*.8,h+.07),(r*.7,h-.3)],'solid_leaf',c,seg=12,wob=.07,seed=i,grad='a8486a',cap=False); m.xf(len(m.v)-1,rot(np.sin(a)*.12,np.cos(a)*.12),(np.cos(a)*q,np.sin(a)*q*.7,0))
    return m
def tang(n,h,c0,c1,seed,w=.09,mat='foliage'):
    m=M(); g=np.random.default_rng(seed)
    for i in range(n):
        a=g.random()*6.28; H=h*(.6+.5*g.random()); s=11; t=np.linspace(0,1,s); x0,y0=g.normal(size=2)*.22; ph=g.random()*6; P=np.c_[x0+np.sin(t*7+ph)*.10*h*.4*t+np.cos(a)*.25*t,y0+np.cos(t*6+ph)*.05*t,t*H-.1]; W=w*(1-t**3*.9); d=np.array([np.cos(a*.3),np.sin(a*.3),0]); v=np.stack([P-d*W[:,None],P+[0,-w*.4,0],P+d*W[:,None]],1).reshape(-1,3); f=[(q*3+j,q*3+j+1,q*3+j+4,q*3+j+3) for q in range(s-1) for j in(0,1)]; k=np.repeat(t,3)[:,None]; m.add(v,f,mat,C(c0)*(1-k)+C(c1)*k,wind=np.repeat(t,3)*1.6)
    return m
@model
def seegras(): return tang(7,.62,'1f7a6a','8af0a8',2,.035)
@model
def kelp(): return tang(6,5.2,'1a5a4a','a8d84a',4,.24)
@model
def kelp_rot(): return tang(6,3.4,'6a1f5a','ff7a9a',9,.2)
def anemone(c0,c1,seed,glow=False):
    m=M(); g=np.random.default_rng(seed); m.lathe([(.2,-.1),(.24,.1),(.3,.2),(0,.22)],'plain',c0,seg=14)
    for i in range(22): a=i*2.4; q=.05+.2*(i/22)**.5; d=np.array([np.cos(a)*q*2.6,np.sin(a)*q*2.6,1]); d/=np.linalg.norm(d); p=np.array([np.cos(a)*q,np.sin(a)*q,.16]); m.tube(curve(p,p+d*(.38+.16*g.random()),.05,5,i),[.035,.034,.03,.03,.04],'petal_glow' if glow else 'foliage',c1,seg=6,grad=c0,wind=1.0)
    return m
@model
def anemone_a(): return anemone('c03a8a','ffb0e0',1)
@model
def anemone_b(): return anemone('e0662a','ffe08a',2)
@model
def anemone_c(): return anemone('2a5ae0','8af5ff',3,True)
@model
def muschel():
    return _schale(-1)
def _schale(u):
    # Fächerschale: Scharnier hinten (z=0), öffnet nach vorn (+z). u=-1 unten, u=+1 Deckel
    m=M(); a=np.linspace(-.35,pi+.35,40)
    def P(r,off): return np.array([(np.cos(q)*r*(1+.05*abs(np.cos(q*9))*r),u*((.42*np.sin(min(r,1)*pi)**.7*.8+.05*(1-r)+.05*np.cos(q*18)*r)-off),np.sin(q)*r*1.05+.36) for q in a])
    rr=np.linspace(.03,1,12); out=np.array([P(r,0) for r in rr]); inn=np.array([P(r,.07) for r in rr])
    for X,c,g in((out,'ff7fa8','ffd8c8'),(inn,'ffe6f0','fff6ff')):
        n=len(m.v); m.grid(X,'plain',c,wrap=False,cap=False,grad=g); m.grid(X[:,::-1],'plain',c,wrap=False,cap=False,grad=g)
    m.blob((0,0,.02),.16,'plain','e86a94',sub=2); return m
@model
def muschel_oben():
    return _schale(1)
@model
def seestern():
    m=M(); v,f=mm.ICO[4]; a=np.arctan2(v[:,1],v[:,0]); r=np.hypot(v[:,0],v[:,1]); k=.34+.66*(.5+.5*np.cos(a*5))**1.6; p=np.c_[v[:,0]*k*.42,v[:,1]*k*.42,v[:,2]*.1*(1.3-r*.6)]; m.add(p,f,'plain','ff8a3a',var=.15); 
    for i in range(5): q=i/5*2*pi; [m.blob((np.cos(q)*t,np.sin(q)*t,.085-.12*t),.025,'plain','ffe0a0',sub=1) for t in(.08,.16,.25,.33)]
    return m
@model
def amphore(): m=M(); m.lathe([(0,0),(.2,.0),(.42,.45),(.45,.75),(.2,1.15),(.16,1.35),(.26,1.45),(.2,1.46),(.1,1.2)],'plain','d8804a',seg=20,wob=.02,grad='8a4a3a',cap=False); [m.tube([(s*.17,0,1.3),(s*.42,0,1.25),(s*.42,0,.95),(s*.36,0,.85)],.04,'plain','c87040') for s in(-1,1)]; m.xf(0,rot(0,.5,0),(0,0,.05)); return m
@model
def anker(): m=M(); m.tube([(0,0,.3),(0,0,2.6)],.13,'metal','8a93a8'); ring(m,.28,.08,'metal','8a93a8',(0,0,2.85)); m.tube([(-.75,0,2.25),(.75,0,2.25)],.09,'metal','a88a5a'); t=np.linspace(-2.6,-.54,14); m.tube([(np.cos(q)*1.15,0,1.4+np.sin(q)*1.15) for q in t],np.r_[.04,np.full(12,.14),.04],'metal','8a93a8'); [m.blob((s*1.05,0,.95),(.26,.09,.3),'metal','8a93a8',sub=2) for s in(-1,1)]; m.xf(0,rot(0,.35,0)); return m
@model
def wrack():
    m=M(); s=np.linspace(0,1,17); 
    def hull(u,v): w=1.55*np.sin(pi*min(1,.12+u*.98))**.55*(1 if u<.93 else .75); a=(v-.5)*pi; return ((u-.5)*9,np.sin(a)*w,1.7-np.cos(a)*1.75+.7*(2*u-1)**2+(u>.8)*.5)
    P=np.array([[hull(u,v) for v in np.linspace(0,1,15)] for u in s])
    for i in range(16):
        if i in(5,9): continue
        m.grid(P[i:i+2]*[1,1,1]+np.random.default_rng(i).normal(size=3)*.03,'wood','a8784a' if i%2 else '8f6440',wrap=False,cap=False,grad='4a3a3a')
    for i in range(1,17,2): m.tube(P[i]*[1,1.02,1.0],.09,'wood','7a5236',seg=6)
    for q in(0,-1): m.tube(P[:,q],.12,'wood','c08a54',seg=7)
    m.box((0,0,1.5),(6.4,2.6,.12),'wood','b08050',b=.03); m.box((3.1,0,2.5),(1.9,2.2,1.5),'wood','a06a40',b=.08); m.box((3.1,0,3.3),(2.2,2.5,.16),'wood','c98a50',b=.05); m.tube([(-.6,0,1),(-.5,0,4.4),(-.2,0,6.2)],[.2,.16,.1],'wood','9a6a40'); m.tube([(-.4,-1.7,4.9),(-.35,1.7,4.6)],.08,'wood','9a6a40')
    for y in(-.6,.6): disc(m,.26,.1,'window','ffe08a',(2.7+y*.8,-1.15,2.5))
    m.xf(0,rot(.18,-.12,0)); return m
@model
def quelle():
    m=M(); m.lathe([(.95,-.15),(.8,.12),(.55,.42),(.42,.62),(.3,.62),(.2,.3)],'rock','ffd8c0',seg=20,wob=.12,seed=3,grad='a07a9a',cap=False); m.lathe([(0,.35),(.3,.35)],'glowtint','a8f8ff',seg=14,cap=False)
    for i in range(5): a=i*1.3; m.blob((np.cos(a)*.85,np.sin(a)*.75,.05),.16,'plain','ff9ab8',sub=2)
    return m
@model
def tentakel():
    m=M(); t=np.linspace(0,1,26); p=np.c_[np.sin(t*4.2)*.5*t+np.where(t>.75,(t-.75)*2.2,0),0*t,t*5.6-.3-np.where(t>.82,(t-.82)*5,0)]; r=.62*(1-t)**.75+.09; m.tube(p,r,'mushcap','9a5ae0',seg=14,grad='6a30b8')
    for i in range(2,23): m.blob(p[i]+[-r[i]*.35,-r[i]*.86,0],(r[i]*.36,r[i]*.2,r[i]*.36),'plain','ffb8e8',sub=2)
    return m
# ------------------------------------------------------------------ Dino-Tal
@model
def palme():
    m=M(); p=curve((0,0,-.2),(1.0,0,5.2),.35,16,3); m.tube(p,[.34-.012*i+.03*(i%2) for i in range(16)],'bark','c9a070',seg=11,grad='7a5a40')
    for i in range(11):
        a=i/11*6.283; mm.blade(m,p[-1],(np.cos(a)*1.0,np.sin(a)*1.0,.55),2.7,.34,'foliage','2f7a35','b8e85a',arch=.62,seg=9)
        for t in(-1,1): mm.blade(m,p[-1]+[0,0,.02],(np.cos(a+t*.16)*1.0,np.sin(a+t*.16)*1.0,.5),2.3,.18,'foliage','3a8a3a','cdf06a',arch=.7,seg=7)
    [m.blob(p[-1]+[np.cos(i*2.1)*.26,np.sin(i*2.1)*.26,-.2],.17,'plain','8a5a35',sub=2) for i in range(4)]; return m
@model
def cycad():
    m=M(); m.lathe([(.3,-.1),(.42,.25),(.36,.7),(.15,.9)],'bark','b08860',seg=12,wob=.1)
    for i in range(19): a=i*2.4; e=.35+1.1*(i/19); mm.blade(m,(0,0,.8),(np.cos(a),np.sin(a),e),1.6,.15,'foliage','2a7a48','a0e860',arch=.55,seg=7)
    return m
@model
def riesenfarn():
    m=M()
    for i in range(9):
        a=i*.7; mm.blade(m,(0,0,0),(np.cos(a)*.7,np.sin(a)*.5,1.5),2.6+.3*(i%3),.3,'foliage','1f6a40','8ae070',arch=.42,seg=10)
    return m
@model
def dino_ei():
    m=M(); m.blob((0,0,.62),(.5,.5,.66),'mushcap','fff0d0',sub=4); g=np.random.default_rng(3)
    for i in range(12): d=g.normal(size=3); d/=np.linalg.norm(d); m.blob((d[0]*.485,d[1]*.485,.62+d[2]*.64),.1+.05*g.random(),'mushcap',['5ac88a','ff9a5a'][i%2],sub=2)
    return m
@model
def rippen():
    m=M()
    for i in range(5):
        x=i*1.15-2.3; h=2.6-.35*abs(i-2); [m.tube([(x,s*.9,-.2),(x,s*1.5,h*.5),(x,s*.9,h),(x,s*.1,h+.25)],[.16,.17,.15,.1],'plain','fff0d4',seg=9,grad='c9a878') for s in(-1,1)]
    m.tube([(-3,0,2.4),(0,0,3.0),(3,0,2.3)],[.2,.26,.18],'plain','fff0d4',grad='d8b888'); return m
@model
def knochen(): m=M(); m.tube([(-.7,0,.2),(.7,0,.2)],.12,'plain','fff0d4'); [m.blob((s*.78,t*.12,.2+t*.05),.17,'plain','fff6e0',sub=2) for s in(-1,1) for t in(-1,1)]; return m
@model
def vulkan():
    m=M(); n=26; t=np.linspace(0,1,n); m.lathe([(30*(1-q)**1.7+4.6,q*27) for q in t]+[(3.8,26.4),(2.8,24.4)],'rock','8a5a5a',seg=44,wob=.10,seed=4,grad='4a5a50',cap=False); m.lathe([(0,25),(3.4,25)],'glowtint','ff7a2a',seg=20,cap=False)
    for a0,L in((-1.9,.62),(-1.2,.42),(-1.55,.8)):
        p=[]; 
        for q in np.linspace(1,1-L,14): r=30*(1-q)**1.7+4.75; a=a0+.09*np.sin(q*17); p.append((np.cos(a)*r,np.sin(a)*r,q*27+.1))
        m.tube(p,np.linspace(.75,.3,14),'glowtint','ff8a30',seg=6)
    return m
@model
def lavafels():
    m=mm.rock(3,(1,.9,.8),.3,'7a6070',moss=False); g=np.random.default_rng(3)
    for i in range(6): a=i*1.05+.3; m.tube([(np.cos(a)*.98,np.sin(a)*.86,-.2),(np.cos(a+.25)*.86,np.sin(a+.25)*.76,.3),(np.cos(a+.1)*.45,np.sin(a+.1)*.4,.72)],[.05,.055,.02],'glowtint','ff8a2a',seg=6)
    return m
@model
def geysir(): m=M(); m.lathe([(1.25,-.15),(1.05,.12),(.8,.32),(.62,.42),(.5,.36),(.4,.1)],'rock','a07a78',seg=22,wob=.1,seed=9,grad='5a4a55',cap=False); m.lathe([(0,.2),(.46,.2)],'glowtint','ff9a3a',seg=16,cap=False); return m
@model
def brocken(): m=mm.rock(17,(1.25,1.1,1.25),.25,'c89a80',moss=False); return m
# ------------------------------------------------------------------ Wolkenstadt
def zahnrad(R,n,col,mat='metal',dick=.34,holes=6):
    m=M(); N=n*8; a=np.arange(N)/N*2*pi; k=np.array([1,1,1,1,.86,.84,.84,.86]); r=R*k[np.arange(N)%8]; V=[];F=[]
    prof=[(.3*R,-dick/2),(.68*R,-dick/2),(.7*R,-dick*.32),(.78*R,-dick*.32),(.8*R,-dick/2),(None,-dick/2),(None,dick/2),(.8*R,dick/2),(.78*R,dick*.32),(.7*R,dick*.32),(.68*R,dick/2),(.3*R,dick/2)]
    P=np.array([[((r[i] if q is None else q)*np.cos(a[i]),y,(r[i] if q is None else q)*np.sin(a[i])) for i in range(N)] for q,y in prof]); m.grid(P,mat,col,cap=False); disc(m,.34*R,dick*1.5,'metal','fff0b0'); disc(m,.12*R,dick*1.9,'metal','b06a3a')
    for i in range(holes): q=i/holes*2*pi; [m.blob((np.cos(q)*.55*R,s*dick*.5,np.sin(q)*.55*R),(.07*R,.04,.07*R),'metal','ffe8a0',sub=2) for s in(-1,1)]
    return m
@model
def zahnrad_gross(): return zahnrad(2.0,14,'e8b04a')
@model
def zahnrad_klein(): return zahnrad(1.0,10,'d88a5a',dick=.3)
@model
def zahnrad_kupfer(): return zahnrad(1.4,12,'c8785a',dick=.3)
@model
def wolke():
    m=M(); g=np.random.default_rng(4)
    for x,y,z,r in((0,0,0,1.5),(1.6,.1,-.2,1.15),(-1.6,0,-.15,1.2),(2.7,0,-.35,.75),(-2.8,.1,-.4,.8),(.8,-.5,.6,1.0),(-.8,-.3,.65,1.05),(0,.8,.1,1.2)): m.blob((x,y,z),(r,r*.9,r*.78),'cloudmat','ffffff',sub=4,amp=.05,seed=int(g.integers(99)),grad='c0ccf5')
    return m
def turm(roof,edge,h,seed,clock=False):
    m=M(); m.lathe([(1.35,-.3),(1.4,.1),(1.2,.3),(1.12,h*.6),(1.2,h),(1.42,h+.12),(1.42,h+.3),(1.2,h+.32)],'plain','f4ecff',seg=24,grad='b8c4ec'); m.lathe([(1.62,h+.25),(1.5,h+.5),(.9,h+1.6),(.32,h+2.5),(.06,h+3.3),(0,h+3.35)],'mushcap',roof,seg=24,grad=edge); m.blob((0,0,h+3.4),.16,'metal','ffd35a',sub=2)
    for z in(.35,h*.62): ring(m,1.24 if z<1 else 1.18,.07,'metal','ffcf6a',(0,0,z),axis='z')
    m.box((.0,-1.18,.75),(.8,.25,1.4),'wood','8a6ad0',b=.1)
    if clock: disc(m,.78,.16,'metal','ffd35a',(0,-1.18,h*.8)); disc(m,.66,.2,'plain','fffaf0',(0,-1.18,h*.8)); m.tube([(0,-1.32,h*.8),(.3,-1.32,h*.8+.3)],.05,'plain','3a2a5a'); m.tube([(0,-1.32,h*.8),(-.12,-1.32,h*.8+.52)],.035,'plain','3a2a5a')
    else: [disc(m,.26,.14,'window','ffe08a',(x,-1.08,z)) for x,z in((-.42,h*.55),(.45,h*.72))]
    return m
@model
def turm_blau(): return turm('5a8af5','2a4ac0',3.2,1)
@model
def turm_rosa(): return turm('ff8ab8','c04a90',4.2,2)
@model
def turm_uhr(): return turm('ffb53a','d8662a',5.4,3,True)
@model
def ballon():
    m=M(); n=16; pr=[(.35,0),(.9,.7),(1.5,1.7),(1.65,2.6),(1.3,3.6),(.6,4.2),(.02,4.35)]
    a=np.arange(32)/32*2*pi; P=np.array([[(r*np.cos(q),r*np.sin(q),z) for q in a] for r,z in pr]); col=np.concatenate([np.array([C(['ff5a6a','fff4d8'][(j//4)%2]) for j in range(32)])]*len(pr)+[np.array([C('ff5a6a'),C('ff5a6a')])]); m.grid(P,'cloth',col); m.box((0,0,-1.5),(.9,.9,.7),'wood','d8a060',b=.1); [m.tube([(x*.4,y*.4,-1.2),(x*.3,y*.3,.05)],.025,'wood','8a6a4a',seg=5) for x in(-1,1) for y in(-1,1)]; ring(m,.36,.06,'metal','ffcf6a',axis='z'); return m
@model
def windrad():
    m=M(); m.lathe([(.5,-.2),(.42,.4),(.26,3.4),(.3,3.7),(0,3.9)],'plain','f4ecff',seg=16,grad='b8c4ec'); disc(m,.22,.5,'metal','ffcf6a',(0,-.35,3.4)); return m
@model
def windrad_fl():
    m=M()
    for i in range(5):
        i0=len(m.v); m.tube([(0,0,0),(0,0,1.7)],.04,'wood','c98a50',seg=6); m.box((.24,0,1.05),(.44,.05,1.2),'cloth',['ff6a7a','ffd23f','5ac8ff','8ae86a','c08aff'][i],b=.02); m.xf(i0,rot(0,i/5*2*pi,0))
    disc(m,.2,.2,'metal','ffcf6a'); return m
@model
def zifferblatt():
    m=M(); disc(m,2.3,.3,'metal','ffcf6a',seg=48); disc(m,2.05,.4,'plain','fffaf0',seg=48)
    for i in range(12): q=i/12*2*pi; L=.34 if i%3==0 else .2; m.box((0,-.22,1.78),(.13 if i%3==0 else .08,.06,L),'plain','3a2a5a',b=.02); m.xf(len(m.v)-1,rot(0,q,0))
    return m
@model
def zeiger_kurz(): m=M(); m.box((0,0,.42),(.26,.1,1.1),'mushcap','ff7a2a',b=.05); m.add([(-.32,0,.9),(.32,0,.9),(0,0,1.42),(0,-.06,.95)],[(0,1,3),(1,2,3),(2,0,3)],'plain','ff7a2a',smooth=False); disc(m,.2,.16,'metal','ffcf6a'); return m
@model
def zeiger_lang(): m=M(); m.box((0,0,.72),(.16,.1,1.6),'mushcap','8a5af5',b=.04); m.add([(-.22,0,1.45),(.22,0,1.45),(0,0,1.9),(0,-.06,1.5)],[(0,1,3),(1,2,3),(2,0,3)],'plain','8a5af5',smooth=False); return m
@model
def wecker():
    m=M(); disc(m,.62,.4,'mushcap','ff5a5a',(0,0,.72)); disc(m,.5,.46,'plain','fffaf0',(0,0,.72)); m.tube([(0,-.26,.72),(.18,-.26,.9)],.035,'plain','2a1f4a'); m.tube([(0,-.26,.72),(0,-.26,1.08)],.03,'plain','2a1f4a')
    for s in(-1,1): m.blob((s*.36,0,1.36),(.24,.2,.16),'metal','ffd35a',sub=3); m.tube([(s*.3,0,.25),(s*.45,0,.0)],.06,'metal','ffd35a')
    m.tube([(-.1,0,1.4),(0,0,1.55),(.1,0,1.4)],.03,'metal','ffd35a'); return m
# ------------------------------------------------------------------ Süßigkeitenland
def spirale(m,R,c0,c1,c=(0,0,0),dick=.3,arme=6):
    a=np.arange(72)/72*2*pi; rs=np.linspace(.02,1,14); P=[];K=[]
    for s in(-1,1):
        for r in (rs if s<0 else rs[::-1]): P.append([(np.cos(q)*r*R+c[0],s*dick/2*(1-.25*r**4)+c[1],np.sin(q)*r*R+c[2]) for q in a]); K.append([C(c0) if np.sin((q+r*2.6)*arme)>0 else C(c1) for q in a])
    P=np.array(P); K=np.array(K).reshape(-1,3); return m.grid(P,'mushcap',np.r_[K,[C(c0),C(c0)]])
def lolli(c0,c1,h,R): m=M(); m.tube([(0,0,-.2),(0,0,h)],.12,'plain','fff6ee',seg=10); spirale(m,R,c0,c1,(0,0,h+R*.85)); m.tube([(-.35,-.1,h-.12),(0,-.14,h-.06),(.35,-.1,h-.12)],[.14,.07,.14],'cloth','ff5a8a',seg=8); return m
@model
def lolli_rot(): return lolli('ff4a6a','fff4f0',3.0,1.35)
@model
def lolli_blau(): return lolli('4ab8ff','fff6d0',4.0,1.15)
@model
def lolli_gruen(): return lolli('7ae05a','fff06a',2.3,1.0)
@model
def zuckerstange():
    m=M(); t=np.linspace(0,1,40); L=[(0,0,z) for z in np.linspace(-.2,2.6,26)]+[(.55-np.cos(q)*.55,0,2.6+np.sin(q)*.55) for q in np.linspace(.15,pi*1.02,14)]; p=np.array(L); seg=16; i0=m.k; m.tube(p,.2,'mushcap','ffffff',seg=seg); K=[C('ff3f5a') if np.sin(i*.75+j/seg*2*pi*1)>0 else C('fffaf4') for i in range(40) for j in range(seg)]; m.c[-1][:len(K),:3]=np.array(K); return m
@model
def eistuete():
    m=M(); m.lathe([(.06,0),(.85,2.3),(.92,2.35),(.8,2.42)],'plain','e8a850',seg=20,grad='c07a35'); 
    for x,y,z,r,c in((0,0,2.9,.95,'ff9ac8'),(.35,-.2,3.9,.78,'fff0c0'),(-.2,0,4.7,.6,'8af0d0')): m.blob((x,y,z),(r,r,r*.85),'cloudmat',c,sub=4,amp=.05,seed=int(z*7))
    m.blob((-.2,0,5.35),.2,'mushcap','ff3a4a',sub=3); g=np.random.default_rng(1)
    for i in range(18): a=g.random()*6.28; m.blob((np.cos(a)*.86,np.sin(a)*.86,2.8+g.random()*.5),(.05,.05,.1),'plain',['5ac8ff','ffd23f','ff5a7a'][i%3],sub=1)
    return m
@model
def donut():
    m=M(); ring(m,.75,.36,'plain','e0a050',(0,0,1.0),n=36,seg=16); a=np.linspace(0,2*pi,49); m.tube(np.c_[np.cos(a)*.75,-.08+0*a,np.sin(a)*.75+1.0],.345,'mushcap','ff7ab8',seg=16,wob=.03,cap=False); g=np.random.default_rng(3)
    for i in range(30): q=g.random()*6.28; t=(g.random()-.5)*1.6; m.blob(((.75+.34*np.sin(t))*np.cos(q),-.1-.33*np.cos(t),(.75+.34*np.sin(t))*np.sin(q)+1.0),(.03,.03,.08),'plain',['fff','ffd23f','5ac8ff','8ae85a'][i%4].ljust(6,'f'),sub=1,R=rot(0,g.random()*3))
    return m
def drops(col): return M().lathe([(.02,-.05),(.55,-.05),(.6,.05),(.5,.5),(.36,.85),(.15,1.0),(0,1.02)],'crystal',col,seg=20)
@model
def drops_rot(): return drops('ff5a6a')
@model
def drops_gelb(): return drops('ffd84a')
@model
def drops_gruen(): return drops('6ae85a')
@model
def streusel():
    m=M(); g=np.random.default_rng(4)
    for i in range(7): a=g.random()*6.28; q=g.random()*.25; d=np.array([np.cos(a)*.5,np.sin(a)*.5,.6+g.random()])*.16; p=np.array([np.cos(a)*q,np.sin(a)*q,.02]); m.tube([p-d*.3,p+d],.028,'mushcap',['ff5a7a','ffd23f','5ac8ff','8ae85a','fff4f4','c07aff'][i%6],seg=6)
    return m
@model
def kugel():
    m=M(); v,f=mm.ICO[5]; t=np.sin(v[:,2]*9+v[:,0]*3+np.sin(v[:,1]*4))>0; m.add(v*1.55,f,'mushcap',np.where(t[:,None],C('ff5a8a'),C('fff4d8'))); return m
@model
def kuchenhaus():
    m=M(); m.lathe([(1.7,-.2),(1.7,1.7),(1.6,1.8)],'kuchenmat','ffffff',seg=28); m.lathe([(1.85,1.55),(1.9,1.8),(1.3,2.3),(1.25,2.35)],'mushcap','ffb0d8',seg=36,wob=.04); m.lathe([(1.2,2.2),(1.2,3.2),(1.1,3.3)],'kuchenmat','ffffff',seg=24); m.lathe([(1.35,3.05),(1.38,3.3),(.7,3.8),(0,3.95)],'mushcap','fff4e4',seg=30,wob=.05); m.blob((0,0,4.15),.32,'mushcap','ff3a4a',sub=3)
    for i in range(10): a=i/10*6.283; m.blob((np.cos(a)*1.82,np.sin(a)*1.82,1.72),.2,'cloudmat','ffffff',sub=2); m.lathe([(.05,2.3),(.05,2.75)],'plain',['ff6a8a','5ac8ff','ffd23f'][i%3],seg=6,c=(np.cos(a)*1.0*1.25,np.sin(a)*1.25,0)) if i%2 else None
    m.box((0,-1.66,.6),(.8,.2,1.2),'wood','8a4a2a',b=.12); [disc(m,.24,.14,'window','fff0a0',(x,-1.52,1.0)) for x in(-.85,.85)]; return m
@model
def matte(): m=M(); m.box((0,0,.0),(1.0,2.4,.34),'crystal','ff6ab0',b=.12,nseg=3); return m
@model
def karamell(): m=M(); m.box((0,0,-.02),(1.0,2.4,.16),'karamell','ffb04a',b=.07,nseg=3,amp=.02); return m
# ------------------------------------------------------------------ Weltraumstation
@model
def deck():
    m=M(); m.box((0,0,0),(1.98,2.8,.98),'panel','ffffff',b=.08); 
    for s in(-1,1): m.box((0,s*1.38,0),(1.4,.1,.16),'glowtint','6ae8ff',b=.03)
    return m
def planet(R,cols,seed,band=True):
    m=M(); v,f=mm.ICO[5]; t=np.sin(v[:,2]*(8 if band else 3)+1.4*mm.nz(v,2.2,seed)*3)*.5+.5 if band else np.clip(mm.nz(v,2.6,seed)*1.6+.5,0,1); k=np.array([C(c) for c in cols]); q=t*(len(cols)-1); i=np.minimum(q.astype(int),len(cols)-2); w=(q-i)[:,None]; m.add(v*R,f,'planet',k[i]*(1-w)+k[i+1]*w); return m
@model
def planet_ring():
    m=planet(6,['ff9a5a','ffd08a','e06a7a','fff0c0'],1)
    for r0,r1,c in((7.6,9.2,'ffe0b0'),(9.5,10.4,'d8a0c8'),(10.7,11.1,'fff0d8')): a=np.linspace(0,2*pi,73); P=np.array([[(np.cos(q)*r,np.sin(q)*r,0) for q in a[:-1]] for r in(r0,r1)]); m.grid(P,'planet',c,cap=False); m.grid(P[::-1]-[0,0,.02],'planet',c,cap=False)
    m.xf(0,rot(.42,.22)); return m
@model
def planet_blau(): return planet(4,['2a5ad8','5ac8ff','8af5d0','fff8e8'],5,False)
@model
def planet_lila(): return planet(3,['6a3ac0','c07af5','ffb0e8'],8)
@model
def krater(): m=M(); m.lathe([(1.5,-.3),(1.35,.1),(1.05,.42),(.85,.38),(.6,.1),(0,.02)],'rock','b0a4e8',seg=26,wob=.1,seed=2,grad='6a5ab0'); return m
@model
def mondfels(): return mm.rock(23,(1.0,.9,.9),.28,'b8acf0',moss=False)
@model
def schuessel():
    m=M(); m.lathe([(.6,-.1),(.5,.2),(.16,.4),(.14,1.6),(0,1.6)],'panel','ffffff',seg=16); i0=len(m.v); m.lathe([(.05,0),(.8,.16),(1.35,.55),(1.42,.62),(1.3,.6),(.75,.26),(0,.1)],'plain','f4f6ff',seg=28,grad='a8b4dc',cap=False); m.tube([(0,0,.1),(0,0,.95)],.05,'metal','c9d3e0'); m.blob((0,0,1.0),.13,'glowtint','ff6a7a',sub=2); m.xf(i0,rot(.75,.35),(0,0,1.75)); return m
@model
def kuppel():
    m=M(); m.lathe([(2.1,-.2),(2.1,.45),(1.95,.6)],'panel','ffffff',seg=30); m.lathe([(1.95*np.cos(t),.55+1.7*np.sin(t)) for t in np.linspace(0,pi/2-.01,12)],'bubble','ffffff',seg=30); m.lathe([(0,.5),(1.8,.5)],'plain','5a4a8a',seg=24,cap=False)
    for i in range(8): a=i/8*6.283; m.blob((np.cos(a)*2.1,np.sin(a)*2.1,.2),.1,'glowtint',['ffd86a','6ae8ff'][i%2],sub=2)
    for x,y,s in((0,0,1.2),(.8,.3,.8),(-.7,-.2,.9)): m.tube(curve((x,y,.5),(x,y,.5+s*.7),.1,5,int(s*9)),.06,'plain','4fae5a'); m.blob((x,y,.6+s*.8),(.42*s,.42*s,.4*s),'solid_leaf','6ae08a',sub=2,amp=.1)
    return m
@model
def rakete():
    m=M(); m.lathe([(.5,.35),(.75,.6),(1.05,1.6),(1.0,3.0),(.6,4.2),(.12,5.0),(0,5.1)],'mushcap','fff4f0',seg=26); m.lathe([(.68,3.98),(.6,4.22),(.14,5.02),(0,5.14)],'mushcap','ff5a5a',seg=26); m.lathe([(.3,0),(.55,.1),(.5,.45)],'metal','a8b0c8',seg=18,cap=False)
    for i in range(3): a=i/3*2*pi-pi/2; d=np.array([np.cos(a),np.sin(a),0]); s=np.array([-d[1],d[0],0])*.09; q=[d*.95+[0,0,1.7],d*1.85+[0,0,.4],d*1.8+[0,0,-.1],d*.7+[0,0,.6]]; m.add([p+s for p in q]+[p-s for p in q],[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3)],'mushcap','ff5a5a',smooth=False)
    disc(m,.42,.2,'metal','ffcf6a',(0,-.98,2.6)); disc(m,.32,.26,'window','8ae8ff',(0,-.98,2.6)); return m
@model
def konsole(): m=M(); m.box((0,0,.45),(1.5,.7,.9),'panel','ffffff',b=.1); m.box((0,-.12,1.05),(1.4,.5,.12),'plain','4a4a88',b=.04,R=rot(.5)); [m.blob((-.5+i*.25,-.22,1.12),.06,'glowtint',c,sub=2) for i,c in enumerate(('ff6a7a','ffd86a','6aff9a','6ae8ff','c08aff'))]; m.box((0,.2,1.5),(1.2,.12,.7),'glowtint','5ac8ff',b=.05); return m
@model
def satellit(): m=M(); m.box((0,0,0),(.9,.9,1.3),'metal','ffcf6a',b=.1); [m.box((s*2.0,0,0),(2.6,.08,1.1),'plain','3a5ad8',b=.03) for s in(-1,1)]; [m.box((s*(.95+i*.52),-.05,0),(.05,.06,1.05),'metal','c9d3e0',b=.01) for s in(-1,1) for i in range(5)]; m.lathe([(.05,0),(.6,.3),(.55,.3),(0,.08)],'plain','ffffff',seg=20,cap=False); m.xf(len(m.v)-1,None,(0,0,.7)); return m
@model
def lampe(): m=M(); m.lathe([(.4,-.05),(.36,.12),(.1,.2),(.08,2.2),(0,2.2)],'metal','c9d3e0',seg=14); m.blob((0,0,2.45),.28,'glowtint','9af0ff',sub=3); ring(m,.3,.05,'metal','c9d3e0',(0,0,2.45),axis='z'); return m
@model
def pfeilfeld(): m=M(); m.lathe([(0,0),(.95,0),(.95,.1),(.85,.16),(0,.16)],'panel','ffffff',seg=28); ring(m,.72,.07,'glowtint','ffffff',(0,0,.16),axis='z'); m.add([(-.4,.0,.2),(.4,.0,.2),(0,-.45,.2),(0,.0,.2)],[(0,2,1)],'glowtint','ffffff'); return m
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); mm.ICO=ico(); names=sys.argv[1:] or [n for n in mm.L if n not in mm.SCAN]; tot=0
    for n in names:
        try:
            with contextlib.redirect_stdout(io.StringIO()): t=mm.L[n]().export(n)
            print(n,t,end='  '); tot+=t
        except Exception: import traceback; print('\nFEHLER',n); traceback.print_exc(limit=-2)
    print('\nDreiecke gesamt',tot)
