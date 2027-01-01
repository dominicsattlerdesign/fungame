"""Fragebilder der Welten 2-6. Aufruf: python3 tools/make_icons_welten.py"""
import io, contextlib
with contextlib.redirect_stdout(io.StringIO()): from make_icons import *
G=(255,205,60,255)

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
