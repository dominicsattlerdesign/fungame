"""App-Symbol aus den Figurenporträts."""
from PIL import Image, ImageDraw
import numpy as np, os
O=os.path.join(os.path.dirname(__file__),'../game/art/'); n=1024
y,x=np.mgrid[0:n,0:n]; r=np.hypot(x-512,y-480)/700; a=np.arctan2(y-480,x-512); k=np.clip(1-r+.10*np.sin(a*5+r*9),0,1)[...,None]; c=np.array([40,34,110])*(1-k)+np.array([110,225,255])*k
im=Image.fromarray(np.uint8(np.clip(c,0,255))).convert('RGBA'); m=Image.new('L',(n,n)); ImageDraw.Draw(m).rounded_rectangle((16,16,n-16,n-16),210,fill=255)
for h,px,py,s in((1,440,60,600),(0,20,330,660)): q=Image.open(O+f'sprites/portrait{h}.png').resize((s,s),Image.LANCZOS); im.alpha_composite(q,(px,py))
im.putalpha(m); d=ImageDraw.Draw(im); d.rounded_rectangle((16,16,n-16,n-16),210,outline=(255,200,60,255),width=34); im=im.resize((256,256),Image.LANCZOS); im.save(O+'icon.png'); im.save(O+'icon.ico',sizes=[(16,16),(32,32),(48,48),(64,64),(128,128),(256,256)])
