"""Schneidet die Figuren der Welten 2-6 aus art_src/welten_bogen.png (4x4) und art_src/bosse_bogen.png (3x2).
Der helle Hintergrund und die gemalten Bodenschatten werden von außen her entfernt, der Rand wird geglättet."""
from PIL import Image
import numpy as np, os, sys
from scipy import ndimage as ni
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); O=R+'/game/art/sprites/'
N=[['kugelfisch','qualle','seepferd','krabbe'],['raptor','ptero','trike','langhals'],['schaf','uhrvogel','hamster','gummi'],['muffin','lebkuchen','alien','drohne']]
B=[['krake','trex','uhrmacher'],['kaiserin','putzbot','mondmaus']]
FLY=('kugelfisch','qualle','ptero','uhrvogel','drohne','seepferd','krake','uhrmacher')
SH=dict(krabbe=.22,schaf=.16,trike=.2,raptor=.3,hamster=.1,gummi=.12,muffin=.1,lebkuchen=.19,trex=.1,kaiserin=.06,putzbot=.06,mondmaus=.1)   # Höhe der Bodenschatten-Zone
def cut(a,name,size,echt=False):   # echt = Bogen hat schon echte Transparenz
    c=a[...,:3].astype(int); mx=c.max(2); mn=c.min(2); out=(a[...,3]<40)|((mn>(249 if name=='schaf' else 238))&(mx-mn<10)); h,w=out.shape
    ob=~ni.binary_opening(out,iterations=1); ys=np.nonzero(ob.sum(1)>3)[0]; y1=ys.max(); y0=ys.min(); yy=np.arange(h)[:,None]*np.ones((1,w))
    sh=(yy>y1-(y1-y0)*.12)&(mx-mn<46)&(mn>(150 if name!='schaf' else 205))&(c[...,2]>=c[...,0]-6) if name not in FLY else np.zeros_like(out)
    seed=np.zeros_like(out); seed[[0,-1]]=1; seed[:,[0,-1]]=1; bg=ni.binary_propagation(seed&(out|sh),mask=out|sh); fg=~bg
    # Löcher (z. B. zwischen Tentakeln): größere reinweiße, eingeschlossene Flächen ebenfalls entfernen
    if name in('qualle','krabbe','uhrvogel','ptero','krake','putzbot'):
        lb,k=ni.label(fg&(mn>246)); s=ni.sum(fg,lb,range(1,k+1)); fg&=~(np.isin(lb,[i+1 for i in range(k) if s[i]>260])&(yy>y0+(y1-y0)*(.45 if name in('qualle','krake') else 0)))
    if name in SH: fg&=~ni.binary_dilation((yy>y1-(y1-y0)*SH[name])&(mx-mn<62)&(mn>172)&(c[...,2]>=c[...,0]-(3 if name=='lebkuchen' else 8)),iterations=1)
    lb,k=ni.label(fg); s=ni.sum(fg,lb,range(1,k+1)); fg=np.isin(lb,[i+1 for i in range(k) if s[i]>s.max()*.004]); al=np.clip((ni.gaussian_filter(fg.astype(float),1.1)-.5)*2.2,0,1)
    if echt: fg=a[...,3]>120; al=a[...,3]/255.
    core=ni.binary_erosion(fg,iterations=2); ix=ni.distance_transform_edt(~core,return_distances=False,return_indices=True); rgb=np.where(core[...,None],c,c[ix[0],ix[1]]); q=np.dstack([rgb,al*255]).astype(np.uint8)
    i=Image.fromarray(q); i=i.crop(Image.fromarray((al*255).astype(np.uint8)).getbbox()); z=size/max(i.size); i=i.resize((round(i.width*z),round(i.height*z)),Image.LANCZOS); p=8; t=Image.new('RGBA',(i.width+2*p,i.height+p+2),(0,0,0,0)); t.paste(i,(p,p)); A=np.asarray(t).copy(); ix=ni.distance_transform_edt(A[...,3]<8,return_distances=False,return_indices=True); A[...,:3]=A[ix[0],ix[1],:3]; Image.fromarray(A).save(O+name+'.png')
for f,L,size in(('welten_bogen',N,480),('bosse_bogen',B,1000)):
    p=R+'/art_src/'+f+'.png'
    if not os.path.exists(p): continue
    im=np.asarray(Image.open(p).convert('RGBA')).copy(); gh=im.shape[0]/len(L); gw=im.shape[1]/len(L[0]); c=im[...,:3].astype(int)
    echt=(im[...,3]<10).mean()>.2; vis=(im[...,3]>40)&((c.min(2)<225)|echt)
    # jede zusammenhängende Figur der Zelle zuordnen, in der ihr Schwerpunkt liegt (Figuren ragen teils über die Zellgrenze)
    ob=ni.binary_dilation(vis,iterations=5); lb,k=ni.label(ob); cm=ni.center_of_mass(ob,lb,range(1,k+1)); own=np.zeros(k+1,int); own[1:]=[int(y//gh)*10+int(x//gw)+1 for y,x in cm]; own=own[lb]
    for r,row in enumerate(L):
        for q,n in enumerate(row):
            m=own==r*10+q+1; ys,xs=np.nonzero(m); y0,y1,x0,x1=max(0,ys.min()-6),ys.max()+7,max(0,xs.min()-6),xs.max()+7; t=im[y0:y1,x0:x1].copy(); o=own[y0:y1,x0:x1]; t[(o>0)&(o!=r*10+q+1)]=(255,255,255,0 if echt else 255); cut(t,n,480 if n=='mondmaus' else size,echt)
