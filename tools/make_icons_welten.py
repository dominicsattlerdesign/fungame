"""Hüte und Fragebilder der Welten 2-6. Aufruf: python3 tools/make_icons_welten.py"""
import io, contextlib
with contextlib.redirect_stdout(io.StringIO()): from make_icons import *
G=(255,205,60,255)
@I
def hut_taucher(d,im):   # Taucherbrille mit Schnorchel, sitzt auf der Stirn
    d.line((860,820,900,300),fill=(255,150,60,255),width=70); d.line((900,310,900,190),fill=(255,90,90,255),width=74); d.rounded_rectangle((120,560,880,860),110,fill=(40,150,190,255)); d.rounded_rectangle((180,610,480,810),80,fill=(170,240,255,255)); d.rounded_rectangle((530,610,820,810),80,fill=(170,240,255,255)); d.line((230,770,330,640),fill=(240,255,255,255),width=26); d.line((590,770,690,640),fill=(240,255,255,255),width=26)
@I
def hut_dino(d,im):      # Dino-Kapuze mit Zacken
    [d.polygon([(200+i*150,560-abs(i-2)*-50-90),(270+i*150,230+abs(i-2)*85),(350+i*150,560)],fill=(255,170,60,255)) for i in range(4)]; d.pieslice((130,360,894,1140),180,360,fill=(110,200,90,255)); d.rounded_rectangle((110,730,914,850),50,fill=(80,165,70,255)); ell(d,330,600,62,fill=(255,250,230,255)); ell(d,700,600,62,fill=(255,250,230,255)); ell(d,345,605,30,fill=INK); ell(d,690,605,30,fill=INK)
@I
def hut_zylinder(d,im):  # Zylinder mit Zahnrad und Fliegerbrille
    d.rounded_rectangle((270,150,754,780),50,fill=(90,60,120,255)); d.rectangle((270,560,754,690),fill=(190,110,60,255)); d.rounded_rectangle((110,740,914,860),56,fill=(75,48,105,255)); [d.line((512+math.cos(a)*60,625+math.sin(a)*60,512+math.cos(a)*150,625+math.sin(a)*150),fill=G,width=58) for a in np.linspace(0,6.283,9)[:-1]]; ell(d,512,625,112,fill=G); ell(d,512,625,48,fill=(120,70,40,255))
@I
def hut_cupcake(d,im):   # Törtchenhut
    d.polygon([(220,600),(804,600),(740,870),(284,870)],fill=(240,170,90,255)); [d.line((290+i*90,610,320+i*75,865),fill=(205,130,60,255),width=22) for i in range(6)]; ell(d,512,560,350,130,fill=(255,150,200,255)); ell(d,512,430,250,120,fill=(255,175,215,255)); ell(d,512,320,150,95,fill=(255,200,230,255)); ell(d,512,215,78,fill=(255,70,90,255)); [ell(d,x,y,22,fill=c) for x,y,c in((330,540,(120,220,255,255)),(480,470,(255,235,110,255)),(640,560,(140,230,120,255)),(600,400,(120,220,255,255)),(720,520,(255,235,110,255)))]
@I
def hut_astronaut(d,im): # Antennenhelm
    d.line((330,420,250,180),fill=(200,210,230,255),width=34); d.line((694,420,774,180),fill=(200,210,230,255),width=34); ell(d,250,170,64,fill=(255,100,130,255)); ell(d,774,170,64,fill=(110,230,255,255)); d.pieslice((140,330,884,1110),180,360,fill=(240,244,255,255)); d.rounded_rectangle((120,690,904,840),60,fill=(120,110,220,255)); star(d,512,560,120,54,G)
# --- Fragebilder
def u(h,m):
    def f(d):
        ell(d,512,512,410,fill=(255,250,235,255))
        for i in range(12): a=i*math.pi/6; d.line((512+math.cos(a)*330,512+math.sin(a)*330,512+math.cos(a)*380,512+math.sin(a)*380),fill=INK,width=34 if i%3==0 else 20)
        a=(h+m/60)/12*6.283-math.pi/2; d.line((512,512,512+math.cos(a)*205,512+math.sin(a)*205),fill=INK,width=52); a=m/60*6.283-math.pi/2; d.line((512,512,512+math.cos(a)*320,512+math.sin(a)*320),fill=(255,90,110,255),width=34); ell(d,512,512,42,fill=INK)
    return f
shape('uhr_halb8',u(7,30)); shape('uhr_viertel',u(4,15)); shape('uhr_neun',u(9,0))
def zahn(d): d.pieslice((190,130,834,800),180,360,fill=(255,255,255,255)); d.polygon([(190,465),(834,465),(740,890),(640,900),(560,640),(464,640),(384,900),(284,890)],fill=(255,255,255,255)); ell(d,400,430,34,fill=INK); ell(d,624,430,34,fill=INK); d.arc((420,430,604,580),20,160,fill=INK,width=24)
shape('zahn',zahn)
def apfel(d): ell(d,400,560,240,290,fill=(235,60,70,255)); ell(d,624,560,240,290,fill=(235,60,70,255)); d.line((512,330,550,150),fill=(120,75,45,255),width=46); ell(d,650,210,110,55,fill=(110,200,80,255)); ell(d,330,440,50,80,fill=(255,160,160,255))
shape('apfel',apfel)
def saturn(d): ell(d,512,512,260,fill=(255,200,110,255)); d.rectangle((262,480,762,540),fill=(240,165,80,255)); d.arc((60,400,964,650),-20,200,fill=(225,170,240,255),width=56)
shape('saturn',saturn)
def fuss(d): d.polygon([(512,880),(330,600),(120,300),(220,240),(420,480),(460,130),(570,130),(600,480),(800,240),(900,300),(700,600)],fill=(190,150,100,255))
shape('dinospur',fuss)
def seestern(d): star(d,512,540,430,190,(255,150,70,255)); [ell(d,512+math.cos(i*1.257-1.57)*r,540+math.sin(i*1.257-1.57)*r,26,fill=(255,215,140,255)) for i in range(5) for r in(110,210,300)]
shape('seestern',seestern)
