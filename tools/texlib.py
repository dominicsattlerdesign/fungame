"""Gemeinsame Hilfen für die Texturgeneratoren."""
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
