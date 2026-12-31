"""Bodentexturen der Welten 2-6. Aufruf: python3 tools/make_textures_welten.py"""
from texlib import *
import texlib
SCAN={"sand","riff","mond","pflaster"}   # kommen aus make_scans.py (Fotos)
def save(a,n):
    if n.removesuffix("_n") not in SCAN: texlib.save(a,n)
n=1024; y,x=np.mgrid[0:n,0:n]/n; P=2*np.pi
# Meer: Sand mit Rippeln und Muschelstückchen
w=noise(n,2.6,1,12,101); rip=np.sin((y*22+w*5)*P)*.5+.5; b=ramp(np.clip(.25+.4*rip+.35*eq(noise(n,1.6,8,400,102)),0,1),['c9a566','e0c084','f2dba4','fff0c8'])
d1,d2,i=voronoi(n,900,103,1); r=np.random.default_rng(4).random(2000); m=np.clip((.0085-d1)*500,0,1)*(r[i]>.86); b=lerp(b,ramp(r[i]*7%1,['ff9a8a','fff4e4','c9a0e8']),m); save(b,'sand'); save(normal(rip*.5+m*.3+.2*noise(n,1.5,10,400,104),4),'sand_n')
# Meer: Riffgestein, löchrig, violettblau
d1,d2,i=voronoi(n,256,111,1); h=np.clip((d2-d1)*14,0,1); r=np.random.default_rng(5).random(600); b=ramp(np.clip(.4*r[i]+.6*eq(noise(n,2,3,300,112)),0,1),['3a3f78','55609c','7f7ab8','b592c4'])*(.45+.55*h)[...,None]
d1,d2,i=voronoi(n,1024,113,1); b=lerp(b,ramp(np.random.default_rng(6).random(2000)[i],['ff8f8a','ffc27a','7ae0d0']),np.clip((.010-d1)*260,0,1)*(np.random.default_rng(7).random(2000)[i]>.8)); save(b,'riff')
# Wolkenstadt: helle Pflastersteine mit Messingfugen
k=8; ry=np.floor(y*k).astype(int); cx=x*k/2+(ry%2)*.5; ci=np.floor(cx).astype(int)%(k//2); fx=np.minimum(cx%1,1-cx%1)*2/k; fy=np.minimum(y*k%1,1-y*k%1)/k; e=np.clip(np.minimum(fx,fy)*110-.25+(noise(n,2.2,3,80,121)-.5)*.5,0,1); r=np.random.default_rng(8).random((k,k))
b=ramp(np.clip(.6*r[ry,ci]+.4*eq(noise(n,2,3,300,122)),0,1),['b9c6e6','d3dcf2','eceffb','fff6e2']); b=lerp(ramp(eq(noise(n,2,4,200,123)),['a8783a','d8a850']),b,e); save(b,'pflaster'); save(normal(e*.8+.1*noise(n,1.8,5,300,124),6),'pflaster_n')
# Süßigkeiten: Zuckerguss mit bunten Streuseln, Kuchenschichten, Keks
b=ramp(eq(noise(n,3,1,14,131)),['ff9ccc','ffb4da','ffcbe6','ffe0f0']); im=Image.fromarray((np.clip(b,0,1)*255).astype(np.uint8)); d=ImageDraw.Draw(im); g=np.random.default_rng(9)
for _ in range(330):
    a=g.random()*6.28; px,py=g.random(2)*n; c=tuple(int(v*255) for v in C(['ff4f6a','ffd23f','5ac8ff','8ae85a','ffffff','b07af5'][g.integers(6)]))
    for ox in(-n,0,n):
        for oy in(-n,0,n): q=(px+ox,py+oy,px+ox+np.cos(a)*22,py+oy+np.sin(a)*22); d.line((q[0]+2,q[1]+4,q[2]+2,q[3]+4),fill=(214,120,164),width=10); d.line(q,fill=c,width=9)
save(np.asarray(im)/255.,'guss')
w=noise(n,2.6,1,20,141)*.05; t=(y+w)*4%1; cr=np.clip(np.minimum(t,1-t)*30-1.6,0,1); po=eq(noise(n,1.4,20,400,142)); b=ramp(np.clip(.35+.5*po,0,1),['b56a35','d8924a','efb868','ffd890']); L=np.floor((y+w)*4).astype(int)%2; b=np.where(L[...,None]==1,b*[.62,.45,.42],b); b=lerp(np.where(L[...,None]==1,C('ff8ab8'),C('fff4e0')),b,cr); save(b,'kuchen')
b=ramp(np.clip(.2+.7*eq(noise(n,1.8,3,300,151)),0,1),['b87a3c','d69a54','eab872','f7d090']); d1,d2,i=voronoi(n,144,152,1); m=np.clip((.030-d1)*90,0,1)*(np.random.default_rng(3).random(400)[i]>.45); b=lerp(b,ramp(eq(noise(n,2,4,200,153)),['3e2216','6a3c26']),m); save(b,'keks'); save(normal(m*.6+.3*noise(n,1.7,4,300,154),5),'keks_n')
# Weltraum: Mondstaub mit Kratern, Metallplatten
h=noise(n,2.4,2,200,161)*.6; g=np.random.default_rng(12); yy,xx=np.mgrid[0:n,0:n]/n
for _ in range(46):
    c=g.random(2); r0=.012+.05*g.random()**2.2; dx=np.abs(xx-c[0]); dx=np.minimum(dx,1-dx); dy=np.abs(yy-c[1]); dy=np.minimum(dy,1-dy); q=np.hypot(dx,dy)/r0; h+=np.exp(-((q-1)*4)**2)*.22-.25*np.clip(1-q*q,0,1)
l=np.clip(.5+(np.roll(h,6,0)-np.roll(h,-6,0))*1.6+(np.roll(h,6,1)-np.roll(h,-6,1))*1.2,0,1); b=ramp(l,['4a4378','7a70b0','a8a0d8','dcd8ff']); save(b,'mond')
k=4; fx=np.minimum(x*k%1,1-x*k%1)/k; fy=np.minimum(y*k%1,1-y*k%1)/k; e=np.clip(np.minimum(fx,fy)*160-.5,0,1); cx=(x*k%1-.5); cy=(y*k%1-.5); bolt=np.exp(-((np.hypot(np.abs(cx)-.4,np.abs(cy)-.4)*46)**4)); r=np.random.default_rng(2).random((k,k)); ii=np.floor(y*k).astype(int); jj=np.floor(x*k).astype(int)
b=ramp(np.clip(.25+.45*r[ii,jj]+.3*eq(noise(n,2,4,300,171)),0,1),['8a93b8','a9b2d0','c6cde4','e6eaf8']); b=lerp(np.tile(C('3a4068'),(n,n,1)),b,e)*(1-.4*bolt)[...,None]; save(b,'panel'); save(normal(e*.7+bolt*.4,6),'panel_n')
