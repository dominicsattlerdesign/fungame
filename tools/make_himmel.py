"""HDRI-Himmel (Poly Haven, CC0) aufbereiten: obere Halbkugel, Sonne nach u=0.5 gedreht und gekappt (die Sonne liefert das Richtungslicht), Helligkeit angeglichen.
Aufruf: python3 tools/make_himmel.py QUELLORDNER   (darin <name>_puresky.hdr in 4k)"""
import sys,os,re,numpy as np
from scipy import ndimage as ni
O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../game/art/himmel/')
N=dict(morgen='kloofendal_28d_misty',tag='kloofendal_48d_partly_cloudy',abend='belfast_sunset',wolken='kloppenheim_05',rosa='qwantani_sunset',urzeit='wasteland_clouds',nacht='qwantani_night')
def lesen(p):
    b=open(p,'rb').read(); i=b.index(b'\n\n')+2; j=b.index(b'\n',i); h,w=map(int,re.match(rb'-Y (\d+) \+X (\d+)',b[i:j]).groups()); d=np.frombuffer(b,np.uint8,offset=j+1); o=np.zeros((h,w,4),np.uint8); q=0
    for y in range(h):
        assert d[q]==2 and d[q+1]==2; q+=4
        for c in range(4):
            x=0
            while x<w:
                n=int(d[q]); q+=1
                if n>128: o[y,x:x+n-128,c]=d[q]; q+=1; x+=n-128
                else: o[y,x:x+n,c]=d[q:q+n]; q+=n; x+=n
    e=np.ldexp(1.0,o[...,3].astype(int)-136); return o[...,:3]*e[...,None]
def schreiben(p,a):
    m=a.max(-1); f,e=np.frexp(np.maximum(m,1e-9)); k=np.where(m>1e-8,f*256/np.maximum(m,1e-9),0); o=np.dstack([np.clip(a*k[...,None],0,255),np.where(m>1e-8,e+128,0)]).astype(np.uint8); open(p,'wb').write(b'#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y %d +X %d\n'%a.shape[:2]+o.tobytes())
n=sys.argv[2]; a=lesen(f'{sys.argv[1]}/{N[n]}_puresky.hdr'); h,w=a.shape[:2]; a=a[:h//2]
l=a.mean(-1); s=ni.gaussian_filter(np.minimum(l,np.percentile(l,99.99)),12,mode=('nearest','wrap')); y,x=np.unravel_index(s.argmax(),s.shape)
if n!='nacht': a=np.roll(a,w//2-x,1)
med=np.median(l); a=a/(l.mean() if n=='nacht' else np.minimum(l,med*6).mean()); a=a*np.minimum(1,(3.5 if n!='nacht' else 40)/np.maximum(a.max(-1),1e-6))[...,None]
a=a.reshape(a.shape[0]//2,2,a.shape[1]//2,2,3).mean((1,3))   # 2048x512 genügt: der Himmel liegt hinter der Tiefenunschärfe
schreiben(O+n+'.hdr',a.astype(np.float32)); print(n,'Sonne',x/w,'Höhe',round(90-y/h*180),a.mean((0,1)).round(2))
