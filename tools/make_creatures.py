"""Schneidet Kreaturen aus art_src/kreaturen_bogen.png und den König aus art_src/koenig.png, entfernt gemalte Bodenschatten."""
from PIL import Image
import numpy as np, os
from scipy import ndimage as ni
R=os.path.join(os.path.dirname(__file__),'..'); O=R+'/game/art/sprites/'
N=['pilz','schleim','eule','schnecke','eichhorn','flatter','fuchs','igel','frosch']
def clean(a,shadow=True):
    a=a.copy(); h=a.shape[0]; ys=np.nonzero(a[...,3]>30)[0]; y1=ys.max(); y0=ys.min(); c=a[...,:3].astype(int); mx=c.max(2); mn=c.min(2)
    if shadow:
        yy=np.arange(h)[:,None]*np.ones((1,a.shape[1])); low=yy>y1-(y1-y0)*.13; out=a[...,3]<40; m=(low&(mx-mn<66)&(mx>112)&(c[...,2]>c[...,0]-np.where(mx>185,42,14)))|out   # hell & blass, von aussen erreichbar (dunkle Konturen stoppen)
        fl=ni.binary_propagation(out&low,mask=m&low); a[ni.binary_dilation(fl&~out,iterations=2)&low&(mx>70)&(mx-mn<80)]=0
    al=a[...,3]>30; lb,k=ni.label(al); sz=ni.sum(al,lb,range(1,k+1)); a[np.isin(lb,[i+1 for i in range(k) if sz[i]<sz.max()*.0015])]=0; return a
def save(a,n,size):
    i=Image.fromarray(a); i=i.crop(i.getbbox()); s=size/max(i.size); i=i.resize((round(i.width*s),round(i.height*s)),Image.LANCZOS); p=8; q=Image.new('RGBA',(i.width+2*p,i.height+p+2),(0,0,0,0)); q.paste(i,(p,p)); A=np.asarray(q).copy(); ix=ni.distance_transform_edt(A[...,3]<8,return_distances=False,return_indices=True); A[...,:3]=A[ix[0],ix[1],:3]; Image.fromarray(A).save(O+n+'.png')
im=np.asarray(Image.open(R+'/art_src/kreaturen_bogen.png').convert('RGBA')); g=im.shape[0]//3
for i,n in enumerate(N): save(clean(im[i//3*g:i//3*g+g,i%3*g:i%3*g+g],n not in('schleim','frosch','flatter')),n,480)
if os.path.exists(R+'/art_src/koenig.png'): save(clean(np.asarray(Image.open(R+'/art_src/koenig.png').convert('RGBA'))),'koenig',1100)
