"""Zeichnet UI-Symbole, Rätselsymbole, Hüte und Fragebilder (4x Supersampling). Aufruf: python3 tools/make_icons.py"""
from PIL import Image, ImageDraw, ImageFilter
import numpy as np, os, math
OUT=os.path.join(os.path.dirname(__file__),'../game/art/sprites/'); S=1024
INK=(42,31,74,255)
def new(): return Image.new('RGBA',(S,S),(0,0,0,0))
def finish(im,name,out=28,size=256,shade=True):
    """Kontur, Glanz und Schattierung"""
    a=im.split()[3]; big=a.filter(ImageFilter.MaxFilter(3))
    m=np.asarray(a.resize((512,512))).astype(float)/255; from scipy import ndimage as ni
    d=ni.distance_transform_edt(m<.5); ol=np.clip(out/2+.5-d,0,1); ol=Image.fromarray((ol*255).astype(np.uint8)).resize((S,S),Image.BILINEAR)
    if shade:
        g=np.linspace(1.14,.84,S)[:,None,None]; x=np.asarray(im).astype(float); x[...,:3]=np.clip(x[...,:3]*g,0,255); im=Image.fromarray(x.astype(np.uint8))
    o=Image.new('RGBA',(S,S),INK); o.putalpha(ol); o.alpha_composite(im); o.resize((size,size),Image.LANCZOS).save(OUT+name+'.png')
def star(d,cx,cy,R,r,fill,n=5,rot=-math.pi/2): d.polygon([(cx+math.cos(rot+i*math.pi/n)*(R if i%2==0 else r),cy+math.sin(rot+i*math.pi/n)*(R if i%2==0 else r)) for i in range(2*n)],fill=fill)
def ell(d,x,y,rx,ry=None,**k): ry=ry or rx; d.ellipse((x-rx,y-ry,x+rx,y+ry),**k)
def I(f): im=new(); d=ImageDraw.Draw(im); n=f(d,im); finish(im,n or f.__name__)
def heart(d,c): ell(d,350,400,200,fill=c); ell(d,674,400,200,fill=c); d.polygon([(172,490),(852,490),(512,890)],fill=c); d.polygon([(200,530),(824,530),(512,300)],fill=c)
@I
def ui_herz(d,im): heart(d,(255,84,110,255)); ell(d,330,350,70,50,fill=(255,190,200,255))
@I
def ui_herz_leer(d,im): heart(d,(120,112,150,255))
@I
def ui_muenze(d,im): ell(d,512,512,390,fill=(255,200,50,255)); ell(d,512,512,310,fill=(255,225,110,255)); star(d,512,520,210,95,(240,160,30,255)); d.arc((180,180,844,844),190,260,fill=(255,250,220,255),width=40)
@I
def ui_kristall(d,im): d.polygon([(512,110),(800,400),(512,920),(224,400)],fill=(90,215,255,255)); d.polygon([(512,110),(512,400),(224,400)],fill=(190,245,255,255)); d.polygon([(512,400),(512,920),(224,400)],fill=(60,170,240,255)); d.polygon([(512,110),(800,400),(512,400)],fill=(130,230,255,255))
@I
def ui_stern(d,im): star(d,512,540,430,205,(255,215,70,255)); star(d,512,540,250,120,(255,240,160,255))
@I
def ui_schluessel(d,im): ell(d,340,340,210,fill=(255,205,60,255)); ell(d,340,340,95,fill=(0,0,0,0)); d.line((470,470,820,820),fill=(255,205,60,255),width=110); d.line((700,700,800,600),fill=(255,205,60,255),width=90); d.line((790,790,880,700),fill=(255,205,60,255),width=90)
@I
def ui_karte(d,im): d.rounded_rectangle((240,110,784,914),70,fill=(255,246,225,255)); d.rounded_rectangle((300,170,724,640),40,fill=(150,110,240,255)); star(d,512,410,160,72,(255,225,110,255)); d.rounded_rectangle((320,700,704,750),20,fill=(200,180,230,255)); d.rounded_rectangle((320,790,600,840),20,fill=(200,180,230,255))
@I
def ui_pokal(d,im): d.arc((130,190,420,560),90,270,fill=(255,190,50,255),width=60); d.arc((604,190,894,560),270,90,fill=(255,190,50,255),width=60); d.polygon([(260,140),(764,140),(700,520),(560,620),(464,620),(324,520)],fill=(255,210,70,255)); d.rectangle((462,600,562,760),fill=(240,170,40,255)); d.rounded_rectangle((330,750,694,880),30,fill=(150,95,60,255)); star(d,512,360,130,60,(255,250,210,255))
@I
def ui_kostuem(d,im): d.polygon([(330,170),(440,230),(584,230),(694,170),(910,360),(790,500),(720,440),(720,860),(304,860),(304,440),(234,500),(114,360)],fill=(255,130,170,255)); d.polygon([(304,560),(720,560),(720,640),(304,640)],fill=(255,220,110,255)); star(d,512,420,80,36,(255,240,160,255))
@I
def ui_blume(d,im):
    for i in range(7): a=i/7*6.283; ell(d,512+math.cos(a)*235,480+math.sin(a)*235,140,fill=(255,130,190,255) if i%2 else (255,165,210,255))
    ell(d,512,480,150,fill=(255,220,90,255))
@I
def ui_fossil(d,im):
    pts=[(512+math.cos(t)*(40+t*20),512+math.sin(t)*(40+t*20)) for t in np.linspace(0,16.5,160)]
    for i,p in enumerate(pts): ell(d,p[0],p[1],14+i*.42,fill=(225,195,145,255) if (i//8)%2 else (200,165,112,255))
@I
def ui_schloss(d,im): d.arc((300,110,724,600),180,360,fill=(200,205,225,255),width=85); d.rectangle((300,350,385,520),fill=(200,205,225,255)); d.rectangle((639,350,724,520),fill=(200,205,225,255)); d.rounded_rectangle((210,460,814,900),70,fill=(255,195,70,255)); ell(d,512,640,65,fill=INK); d.polygon([(482,650),(542,650),(562,790),(462,790)],fill=INK)
@I
def ui_ton(d,im): d.polygon([(150,400),(330,400),(540,210),(540,814),(330,624),(150,624)],fill=(120,215,255,255)); [d.arc((512-r,512-r,512+r,512+r),-42,42,fill=(255,225,110,255),width=60) for r in(200,310,410)]
@I
def ui_ok(d,im): d.line((190,540,420,770,840,270),fill=(110,230,120,255),width=150,joint='curve'); ell(d,190,540,75,fill=(110,230,120,255)); ell(d,840,270,75,fill=(110,230,120,255))
@I
def sym_sonne(d,im):
    for i in range(10): a=i/10*6.283; d.polygon([(512+math.cos(a+s*.2)*r,512+math.sin(a+s*.2)*r) for s,r in((-1,280),(0,450),(1,280))],fill=(255,170,40,255))
    ell(d,512,512,260,fill=(255,215,80,255)); ell(d,430,480,28,40,fill=INK); ell(d,594,480,28,40,fill=INK); d.arc((420,470,604,640),20,160,fill=INK,width=26)
@I
def sym_mond(d,im): ell(d,512,512,390,fill=(165,200,255,255)); ell(d,660,420,320,fill=(0,0,0,0)); ell(d,300,640,40,fill=(130,165,235,255)); ell(d,430,800,30,fill=(130,165,235,255))
@I
def sym_blatt(d,im): d.polygon([(512,100)]+[(512+330*math.sin(t*math.pi)**.9,100+t*700) for t in np.linspace(0,1,20)]+[(512-330*math.sin(t*math.pi)**.9,100+t*700) for t in np.linspace(1,0,20)],fill=(120,220,90,255)); d.line((512,180,512,930),fill=(60,150,60,255),width=44); [d.line((512,y+110,512+s*190,y),fill=(60,150,60,255),width=26) for y in(280,420,560) for s in(-1,1)]
@I
def sym_stern(d,im): star(d,512,540,430,205,(255,150,225,255)); star(d,512,540,230,110,(255,215,245,255))
@I
def hut_krone(d,im): d.polygon([(190,760),(150,330),(340,520),(512,230),(684,520),(874,330),(834,760)],fill=(255,205,60,255)); d.rounded_rectangle((180,720,844,840),40,fill=(240,165,40,255)); [ell(d,x,y,50,fill=c) for x,y,c in((150,320,(255,90,120,255)),(512,225,(110,220,255,255)),(874,320,(255,90,120,255)),(512,780,(110,220,255,255)))]
@I
def hut_blumen(d,im):
    for i in range(11): a=math.pi+i/10*math.pi; x,y=512+math.cos(a)*400,760+math.sin(a)*200; ell(d,x-40,y+30,60,36,fill=(110,200,90,255))
    for i in range(7):
        a=math.pi+(i+.5)/7*math.pi; x,y=512+math.cos(a)*390,740+math.sin(a)*200; c=[(255,120,170,255),(255,215,90,255),(140,180,255,255)][i%3]; [ell(d,x+math.cos(k*1.257)*52,y+math.sin(k*1.257)*52,42,fill=c) for k in range(5)]; ell(d,x,y,30,fill=(255,250,220,255))
# --- Bilder für Fragen
def shape(name,f):
    im=new(); d=ImageDraw.Draw(im); f(d); finish(im,'frage_'+name)
shape('dreieck',lambda d:d.polygon([(512,130),(900,850),(124,850)],fill=(255,150,80,255)))
shape('sechseck',lambda d:d.polygon([(512+math.cos(i*math.pi/3)*410,512+math.sin(i*math.pi/3)*410) for i in range(6)],fill=(110,200,255,255)))
shape('kreis',lambda d:ell(d,512,512,390,fill=(150,220,110,255)))
def reihe(d):
    for i,(x,c) in enumerate(zip((150,390,630,870),((255,110,110,255),)*4)): (ell(d,x,512,95,fill=c) if i!=2 else d.rectangle((x-90,422,x+90,602),fill=(110,180,255,255)))
shape('reihe',reihe)
def saturn(d): d.arc((60,360,964,660),0,360,fill=(230,200,150,255),width=55); ell(d,512,512,270,fill=(250,200,120,255)); [d.arc((255,512-w,769,512+w),10,170,fill=(225,165,90,255),width=26) for w in(60,140)]; d.arc((60,360,964,660),8,172,fill=(230,200,150,255),width=55)
shape('saturn',saturn)
def aepfel(d):
    for i in range(5): x,y=[(260,330),(512,330),(764,330),(386,680),(638,680)][i]; ell(d,x-35,y,85,100,fill=(255,80,80,255)); ell(d,x+35,y,85,100,fill=(255,80,80,255)); d.line((x,y-90,x+20,y-150),fill=(110,70,40,255),width=22); ell(d,x+55,y-135,40,22,fill=(120,210,90,255))
shape('aepfel',aepfel)
def uhr(d): ell(d,512,512,410,fill=(255,250,235,255)); [d.line((512+math.cos(i*math.pi/6)*340,512+math.sin(i*math.pi/6)*340,512+math.cos(i*math.pi/6)*380,512+math.sin(i*math.pi/6)*380),fill=INK,width=26) for i in range(12)]; d.line((512,512,722,512),fill=INK,width=48); d.line((512,512,512,210),fill=(255,90,110,255),width=34); ell(d,512,512,40,fill=INK)
shape('uhr',uhr)
def bogen(d):
    for i,c in enumerate(((255,90,90),(255,165,70),(255,225,80),(120,215,100),(90,170,255),(110,100,230),(180,100,230))): r=430-i*48; d.pieslice((512-r,720-r,512+r,720+r),180,360,fill=c+(255,))
    ell(d,512,720,95,fill=(0,0,0,0)); d.rectangle((0,720,1024,1024),fill=(0,0,0,0))
shape('regenbogen',bogen)
def igloo(d): d.pieslice((130,250,894,1010),180,360,fill=(225,240,255,255)); [d.line((140,y,884,y),fill=(160,195,235,255),width=14) for y in(400,515)]; d.pieslice((390,430,634,820),180,360,fill=(70,95,150,255))
shape('iglu',igloo)
def klavier(d): d.rounded_rectangle((110,260,914,790),40,fill=(255,250,240,255)); [d.line((110+i*115,260,110+i*115,790),fill=INK,width=12) for i in range(1,7)]; [d.rectangle((110+i*115-38,260,110+i*115+38,580),fill=INK) for i in(1,2,4,5,6)]
shape('klavier',klavier)
print(len([f for f in os.listdir(OUT) if f.endswith('.png')]),'Bilder')
