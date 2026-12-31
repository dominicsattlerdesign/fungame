"""Erzeugt alle prozeduralen, nahtlos kachelbaren Texturen. Aufruf: python3 tools/make_textures.py"""
import numpy as np, os
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as ni
OUT=os.path.join(os.path.dirname(__file__),'../game/art/textures/')
R=np.random.default_rng(7)
def noise(n,beta=2.0,lo=1,hi=1e9,seed=0,aniso=(1,1)):
    r=np.random.default_rng(seed); f=np.fft.fft2(r.normal(size=(n,n)))
    k=np.hypot(np.fft.fftfreq(n)[:,None]*n*aniso[0],np.fft.fftfreq(n)[None]*n*aniso[1]); k[0,0]=1
    f*=np.where((k>=lo)&(k<=hi),k**(-beta/2),0); a=np.real(np.fft.ifft2(f)); a-=a.min(); return a/a.max()
def eq(a): return (np.argsort(np.argsort(a,axis=None)).reshape(a.shape)/a.size)
def lerp(a,b,t): return a*(1-t[...,None])+b*t[...,None]
C=lambda h: np.array([int(h[i:i+2],16) for i in (0,2,4)],float)/255
def ramp(t,cols):
    xs=np.linspace(0,1,len(cols)); cs=np.array([C(c) for c in cols]); return np.stack([np.interp(t,xs,cs[:,i]) for i in range(3)],-1)
def save(a,name): Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)).save(OUT+name+'.png',optimize=True)
def voronoi(n,k,seed,jit=1.0,stretch=1.0):
    r=np.random.default_rng(seed); g=int(np.sqrt(k)); p=(np.stack(np.meshgrid(range(g),range(g)),-1).reshape(-1,2)+.5+(r.random((g*g,2))-.5)*jit)/g
    from scipy.spatial import cKDTree
    q=np.concatenate([p+np.array([i,j]) for i in(-1,0,1) for j in(-1,0,1)])*[1,stretch]; ids=np.tile(np.arange(g*g),9)
    w=noise(n,2.5,2,40,seed+1)-.5; w2=noise(n,2.5,2,40,seed+2)-.5
    yy,xx=np.mgrid[0:n,0:n]/n; pts=np.stack([xx+w*.05,(yy+w2*.05)*stretch],-1).reshape(-1,2)
    d,i=cKDTree(q).query(pts,k=2); return d[:,0].reshape(n,n),d[:,1].reshape(n,n),ids[i[:,0]].reshape(n,n)
def normal(h,s): 
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*s; dy=(np.roll(h,-1,0)-np.roll(h,1,0))*s
    v=np.stack([-dx,dy,np.ones_like(h)],-1); v/=np.linalg.norm(v,axis=-1,keepdims=True); return v*.5+.5
def strokes(n,base,cols,cnt,L,W,seed,ang=None,var=.5):
    """malerische Pinselstriche, kachelbar"""
    im=Image.fromarray((np.clip(base,0,1)*255).astype(np.uint8)); r=np.random.default_rng(seed); d=ImageDraw.Draw(im,'RGBA')
    for _ in range(cnt):
        x,y=r.random(2)*n; a=(ang if ang is not None else 0)+r.normal()*var; l=L*(.5+r.random()); w=max(1,int(W*(.4+r.random())))
        c=C(cols[r.integers(len(cols))])*255; al=int(60+r.random()*120)
        for ox in(-n,0,n):
            for oy in(-n,0,n):
                if -l<x+ox<n+l and -l<y+oy<n+l:
                    pts=[(x+ox+np.cos(a)*l*t+np.sin(t*3)*l*.12,y+oy+np.sin(a)*l*t) for t in(0,.35,.7,1)]
                    d.line(pts,fill=(int(c[0]),int(c[1]),int(c[2]),al),width=w)
    return np.asarray(im)/255.
n=1024
# Gras
b=ramp(eq(noise(n,2.2,2,60,1)),['2f7d2c','47a035','6cc043','93d455'])
g=strokes(n,b,['2a7030','3c9434','62b93f','8fd350','b4e466'],5200,34,5,2,-1.57,.55); save(g,'grass'); save(normal(ni.gaussian_filter(g.mean(-1),1,mode='wrap'),5),'grass_n')
# Erde
b=ramp(eq(noise(n,2.0,2,200,3)),['5a3a26','7a5235','94683f','ab7d4c']); d1,d2,i=voronoi(n,196,5); r=np.random.default_rng(1).random(400)
st=np.clip((d2-d1)*26-.35,0,1)*(r[i]>.62); b=lerp(b,ramp(r[i],['8c7560','b09a80','cbb795']),st)*(1-.35*np.exp(-((d2-d1)*60)**2)*(r[i]>.62))[...,None]
save(b,'dirt'); save(normal(noise(n,2,2,200,3)*.5+st*.3,7),'dirt_n')
# Fels (geschichtet, facettiert)
d1,d2,i=voronoi(n,49,11,.95,1.7); r=np.random.default_rng(2).random(200); e1=d2-d1; d3,d4,i2=voronoi(n,324,12,.95,1.6); e2=d4-d3
r2=np.random.default_rng(3).random(600); t=.45*r[i]+.25*r2[i2]+.3*eq(noise(n,2,3,300,4))
b=ramp(t,['5d6479','7a8093','9a9ba6','bdb8b4','d8d0c2'])*(1-.55*np.exp(-(e1*38)**2)-.22*np.exp(-(e2*60)**2))[...,None]
b+= (.12*np.exp(-((e1-.035)*70)**2))[...,None]; save(b,'rock'); save(normal(np.clip(e1*7,0,.5)+np.clip(e2*6,0,.22)+.25*noise(n,1.8,4,400,9),6),'rock_n')
# Rinde
h=eq(noise(n,2.1,3,300,21,(1.6,.22))); b=ramp(h,['3e2a22','5e4030','7f5a3e','a07a54'])*(.72+.28*np.clip(h*3,0,1))[...,None]; save(b,'bark'); save(normal(ni.gaussian_filter(h,1.5,mode='wrap'),9),'bark_n')
# Holzbretter
y,x=np.mgrid[0:n,0:n]/n; k=6; pl=np.floor(x*k).astype(int); fr=x*k%1; r=np.random.default_rng(5).random(k)
gr=eq(noise(n,2,2,300,31,(2.2,.12))); wob=np.sin((x*k*6+3*noise(n,3,1,8,32)*4+r[pl]*9)*2*np.pi)*.5+.5
b=ramp(np.clip(.25*r[pl]+.4*gr+.3*wob,0,1),['6d4327','8f5d34','b57d47','d3a062']); gap=np.minimum(fr,1-fr); m=np.clip(gap*26,0,1); b*=(.35+.65*m)[...,None]
save(b,'wood'); save(normal(m*.7+gr*.25,5),'wood_n')
# Steinziegel (Ruinen)
rows=6; ry=np.floor(y*rows).astype(int); off=(ry%2)*.5; cx=(x*4+off); ci=np.floor(cx).astype(int)%4; fx=cx%1; fy=y*rows%1
w=(noise(n,2.4,3,60,41)-.5)*.10; e=np.minimum(np.minimum(fx,1-fx)/4*1.0,np.minimum(fy,1-fy)/rows)*24+w*6; m=np.clip(e,0,1); r=np.random.default_rng(8).random((rows,4))
t=.5*r[ry,ci]+.5*eq(noise(n,2,3,300,42)); b=ramp(t,['7b7d86','989a9c','b9b5a8','d5cdb6'])*(.4+.6*m)[...,None]
mo=np.clip((eq(noise(n,2.6,2,80,43))-.62)*6,0,1)*(1-.5*m); b=lerp(b,ramp(eq(noise(n,2,4,300,45)),['3f7a35','6fae45']),mo); save(b,'bricks'); save(normal(m*.8+.2*noise(n,1.8,4,400,44),7),'bricks_n')
# Wasser-Normal, Kaustik, Rauschen
save(normal(noise(512,3.2,3,60,51),14),'water_n'); save(normal(noise(512,3.0,4,60,52),14),'water_n2')
d1,d2,_=voronoi(512,64,61); c=np.exp(-((d2-d1)*34)**2); d1,d2,_=voronoi(512,64,71); c2=np.exp(-((d2-d1)*34)**2); save(np.stack([c,c2,eq(noise(512,2.2,2,80,53))],-1),'caustics')
save(np.stack([eq(noise(512,2.4,2,100,81)),eq(noise(512,3,1,20,82)),eq(noise(512,2,8,200,83))],-1),'noise')
# --- Alpha-Karten (4x Supersampling)
def leafcard(name,cols,shape,cnt,seed,size=512):
    S=size*3; im=Image.new('RGBA',(S,S),(0,0,0,0)); r=np.random.default_rng(seed)
    items=[]
    for i in range(cnt):
        a=r.random()*6.283; rad=np.sqrt(r.random())*S*.36; items.append((S/2+np.cos(a)*rad,S/2+np.sin(a)*rad,a+r.normal()*.6,i/cnt))
    for x0,y0,a,t in items:
        L=S*(.17+.05*r.random()); W=L*(.42 if shape=='leaf' else .16 if shape=='needle' else .8); tile=Image.new('RGBA',(int(L*2.4),)*2,(0,0,0,0)); d=ImageDraw.Draw(tile); c0=tile.size[0]/2
        s=np.linspace(0,1,24); prof=np.sin(np.pi*s**.75)**.9*W/2
        if shape=='round': prof=np.sqrt(np.clip(.25-(s-.5)**2,0,1))*W
        up=[(c0+(q-.5)*L,c0-p) for q,p in zip(s,prof)]; dn=[(c0+(q-.5)*L,c0+p) for q,p in zip(s,prof)]
        base=C(cols[min(len(cols)-1,int(t*len(cols)*.999))])*(.88+.24*r.random()); q=lambda k:tuple(int(v) for v in np.clip(base*k*255,0,255))+(255,)
        d.polygon(up+dn[::-1],fill=q(.93)); d.polygon(up+[(c0+L*.5,c0),(c0-L*.5,c0)],fill=q(1.12)); d.line([(c0-L*.5,c0),(c0+L*.45,c0)],fill=q(.72),width=max(2,S//260))
        d.line(up,fill=q(.6),width=S//330); d.line(dn,fill=q(.6),width=S//330)
        tile=tile.rotate(-np.degrees(a),resample=Image.BICUBIC); im.alpha_composite(tile,(max(0,int(x0-c0)),max(0,int(y0-c0)))) if x0-c0>0 and y0-c0>0 and x0+c0<S and y0+c0<S else im.paste(Image.alpha_composite(im.crop((int(x0-c0),int(y0-c0),int(x0-c0)+tile.size[0],int(y0-c0)+tile.size[1])),tile),(int(x0-c0),int(y0-c0)))
    im=im.resize((size,size),Image.LANCZOS); a=np.asarray(im).astype(float)/255; al=a[...,3]
    # Farbe unter transparente Pixel ausdehnen (kein dunkler Saum)
    idx=ni.distance_transform_edt(al<.5,return_distances=False,return_indices=True); rgb=a[...,:3][idx[0],idx[1]]; save(np.dstack([rgb,al]),name)
leafcard('leaves',['5a8f3a','6fae45','86c552','a5d95f'],'leaf',90,1); leafcard('leaves_round',['6b9a45','83b852','a2d063','c2e47a'],'round',50,2)
leafcard('needles',['3c7a55','4c9464','63ad74','86c78c'],'needle',210,3); leafcard('blossom',['e878a8','f49ac0','fbbcd4','ffdcea'],'round',60,4)
# Partikel
def rad(n): y,x=(np.mgrid[0:n,0:n]+.5)/n*2-1; return np.hypot(x,y),np.arctan2(y,x)
def part(a,name): save(np.dstack([np.ones(a.shape+(3,)),np.clip(a,0,1)]),name)
q,an=rad(128); part(np.clip(1-q,0,1)**2.2,'p_glow'); part(np.exp(-((q-.75)*11)**2),'p_ring')
part(np.clip(1-q,0,1)**3+np.clip(1-q,0,1)*np.exp(-(np.minimum(abs(np.sin(an)),abs(np.cos(an)))*q*22)**2),'p_spark')
star=.5+.5*np.abs(((an+np.pi/2)/(2*np.pi/5))%1-.5)*2; part(np.clip((.42+.5*star**1.6-q)*24,0,1),'p_star')
nn=noise(128,2.4,2,40,90); part(np.clip((1-q)*1.6-nn*.9,0,1),'p_smoke'); q,an=rad(64); yy,xx=(np.mgrid[0:64,0:64]+.5)/32-1; part(np.clip((np.cos(xx*1.55)*.42-abs(yy))*30,0,1)*(abs(xx)<.95),'p_leaf')
part(np.clip((.8-q)*20,0,1)*(.25+.75*np.clip(q,0,1)**3)+np.exp(-((xx+.35)**2+(yy+.35)**2)*40),'p_bubble')
fl=np.clip((.45+.4*np.abs(np.cos(an*2.5))-q)*18,0,1); part(fl,'p_flake')
for i in(2,):
    g=(1-abs(np.linspace(-1,1,128)))**1.6; v=np.linspace(1,0,256)**1.3*np.clip(np.linspace(0,8,256),0,1); part(np.outer(v,g),'p_shaft')
yy,xx=(np.mgrid[0:256,0:512]+.5); a=0
for i in range(26):
    cx,cy,rr=60+R.random()*392,120+R.random()*60-abs(i-13)*.0,34+R.random()*40; a=np.maximum(a,np.clip(1.4-np.hypot((xx-cx),(yy-cy)*1.25)/rr,0,1)) if i else np.clip(1.3-np.hypot(xx-256,(yy-140)*1.4)/120,0,1)
sh=.80+.2*np.clip((190-yy)/120,0,1); save(np.dstack([sh,sh,sh*.98+.03,np.clip(ni.gaussian_filter(a,4)*1.5,0,1)]),'cloud')
print(sorted(os.listdir(OUT)))
