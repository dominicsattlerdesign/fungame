"""Musik und Geräusche der Welten 2-6 (gleiche Klangerzeuger wie make_audio.py). Aufruf: python3 tools/make_audio_welten.py [name ...]"""
import make_audio as ma
from make_audio import *
def meer():
    s=Song(96,24,3); P=['F','Am','Bb','C','F','Dm','Gm','C']*3; comp(s,P,'pad arp soft',.95)
    a='c5:1 f5:1 a5:1 c6:2 a5:1 bb5:1 a5:1 f5:1 g5:3 a5:1 g5:1 f5:1 d5:2 f5:1 bb4:1 d5:1 g5:1 e5:3 '
    b='c6:2 a5:1 e6:2 c6:1 d6:1 c6:1 bb5:1 g5:2 c6:1 a5:1 c6:1 f6:1 d6:2 a5:1 bb5:1 a5:1 g5:1 g5:3 '
    s.mel(bell,a,.24,.25,0,wet=.7); s.mel(flute,b,.2,-.2,24,wet=.6); s.mel(bell,b,.09,.35,24,wet=.7); s.mel(flute,a,.17,-.2,48,wet=.6); s.mel(marimba,a,.26,.25,48,wet=.5)
    for i in range(18): s.put(i*4+1.5,bubb(500+90*(i%5),.12)*.10,(-1)**i*.6,.6)
    s.out('meer',.14)
def tief():
    s=Song(72,16); P=['Dm','Bb','Gm','A','Dm','F','Gm','A']*2; comp(s,P,'pad soft arp',.9)
    m='d5:2 a5:2 bb5:1.5 a5:.5 f5:2 g5:1 bb5:1 d6:2 c#6:3 r:1 a5:2 f5:1 d5:1 c6:1.5 a5:.5 f5:2 bb5:1 a5:1 g5:2 a5:4 '
    s.mel(bell,m,.2,.2,wet=.8); s.mel(flute,m,.15,-.25,32,wet=.8); s.mel(bell,m,.1,.3,32,12,.8); s.out('tief',.13)
def dino():
    s=Song(118,24); P=['Dm','C','Dm','C','Bb','C','Dm','Dm','F','C','Gm','Dm','Bb','F','C','C','Dm','C','Dm','C','Bb','C','Dm','Dm']; comp(s,P,'mar bass')
    for b in range(24):
        for k,f,v in((0,82,.8),(.75,82,.4),(1.5,120,.55),(2,82,.7),(2.5,150,.4),(3,120,.55),(3.5,150,.4)): s.put(b*4+k,tom(f,v),(f-110)/90,.2)
        for i in range(8): s.put(b*4+i*.5,shaker(.5+.3*(i%2)),.4,.1)
    a='d5:.5 f5:.5 a5:1 g5:.5 f5:.5 g5:1 e5:.5 g5:.5 c6:1 a5:2 d5:.5 f5:.5 a5:1 d6:.5 c6:.5 a5:1 g5:1 e5:1 c5:2 d5:.5 f5:.5 bb5:1 a5:1 f5:1 g5:.5 a5:.5 c6:1 e6:1 c6:1 d6:3 r:1 a5:1 f5:1 d5:2 '
    b='c6:1.5 a5:.5 f5:1 a5:1 g5:1.5 e5:.5 c5:2 bb5:1.5 a5:.5 g5:1 bb5:1 a5:3 r:1 d6:1.5 bb5:.5 f5:1 bb5:1 c6:1.5 a5:.5 f5:2 g5:1 a5:1 g5:1 e5:1 g5:4 '
    s.mel(marimba,a,.3,-.1,0,wet=.3); s.mel(flute,a,.16,.2,0,wet=.4); s.mel(brass,b,.2,.1,32); s.mel(flute,b,.14,-.2,32,wet=.4); s.mel(flute,a,.2,.1,64,wet=.4); s.mel(marimba,a,.24,-.3,64,12); s.out('dino')
def wolken():
    s=Song(100,24); P=['D','A','Bm','G','D','A','G','A']*3; comp(s,P,'arp soft pad'); 
    for b in range(24):
        for k in range(4): s.put(b*4+k,dec(nb(.03,2500,8000),120)*(.28 if k%2 else .4),.5 if k%2 else -.5,.15)   # Tick-Tack
        if b%4==0: s.put(b*4,bell(293,2.5,.22),0,.6)
    a='f#5:1 a5:1 d6:2 c#6:1 b5:.5 a5:.5 e5:2 d5:.5 f#5:.5 b5:1 a5:1 f#5:1 g5:1 b5:1 d6:2 a5:1 d6:1 f#6:2 e6:1 c#6:1 a5:2 b5:1 a5:.5 g5:.5 b5:1 d6:1 c#6:2 e6:2 '
    s.mel(bell,a,.2,.2,0,wet=.5); s.mel(flute,a,.21,-.2,32,wet=.5); s.mel(pluck,a,.2,.3,32); s.mel(marimba,a,.26,.2,64); s.mel(flute,a,.15,-.2,64,12,.5); drums(s,16,'light',32); s.out('wolken',.15)
def zucker():
    s=Song(132,24); P=['C','F','C','G','Am','F','G','C','F','C','Dm','G','F','C','G','G','C','F','C','G','Am','F','G','C']; comp(s,P,'mar bass'); drums(s,24,'light')
    a='g5:.5 g5:.5 e5:.5 g5:.5 c6:1 g5:1 a5:.5 a5:.5 f5:.5 a5:.5 c6:2 e6:.5 d6:.5 c6:.5 g5:.5 e5:1 g5:1 b5:.5 a5:.5 b5:.5 c6:.5 d6:2 c6:.5 c6:.5 a5:.5 c6:.5 e6:1 c6:1 a5:.5 c6:.5 f6:1 c6:1 a5:1 g5:.5 b5:.5 d6:.5 b5:.5 g5:.5 a5:.5 b5:1 c6:1 g5:1 c6:2 '
    b='a5:1 c6:1 f6:1.5 e6:.5 e6:1 c6:1 g5:2 f5:.5 a5:.5 d6:1 c6:.5 b5:.5 a5:1 b5:1 d6:1 g6:2 a5:1 c6:1 f6:1.5 a6:.5 g6:1 e6:1 c6:2 d6:1 b5:.5 d6:.5 g6:1 f6:1 d6:3 r:1 '
    s.mel(pluck,a,.32,-.1,0); s.mel(bell,a,.09,.3,0,12); s.mel(flute,b,.2,-.2,32,wet=.4); s.mel(pluck,b,.2,.3,32); s.mel(marimba,a,.3,.1,64); s.mel(flute,a,.15,-.25,64,wet=.4); s.mel(bell,a,.08,.35,64,12); s.out('zucker')
def weltall():
    s=Song(88,16); P=['Am','F','C','G','Dm','Am','F','E','C','G','Am','F','Dm','F','G','E']; comp(s,P,'pad soft')
    for b,c in enumerate(P):
        for i in range(8): s.put(b*4+i*.5,bell(mt(CH[c][[0,2,1,2,0,1,2,1][i]]+12+(12 if i==4 else 0)),.6,.09),(-1)**i*.6,.7)
    m='e5:2 a5:1 c6:1 a5:3 f5:1 g5:2 e6:2 d6:3 b5:1 d6:1.5 c6:.5 a5:2 c6:1 b5:1 a5:2 a5:1 c6:1 f6:2 e6:4 g5:1 c6:1 e6:2 d6:1.5 b5:.5 g5:2 c6:1 e6:1 a6:2 g6:1 f6:1 c6:2 d6:1 f6:1 a5:2 c6:1 a5:1 f5:2 g5:1 b5:1 d6:2 g#5:2 e5:2 '
    s.mel(flute,m,.2,-.15,wet=.8); s.mel(strings,m,.1,.2,0,-12,.6); s.out('weltall',.13)
def finale():
    s=Song(104,24); A=['C','G','Am','F','C','G','F','G']; B=['F','G','Em','Am','F','G','C','C']; P=A+B+A; comp(s,P,'pad arp bass'); drums(s,20,'light',16)
    a='e5:1.5 g5:.5 c6:2 b5:1.5 g5:.5 d5:2 c5:1 d5:1 e5:1 a5:1 g5:1.5 f5:.5 a4:2 e5:1.5 g5:.5 c6:2 d6:1 b5:1 g5:2 a5:1 c6:1 f6:1 e6:1 d6:2 g6:2 '; b='a5:1 c6:1 f6:1.5 e6:.5 d6:1.5 b5:.5 g5:2 g5:1 b5:1 e6:1.5 d6:.5 c6:2 a5:2 a5:1 g5:1 f5:1 a5:1 b5:1 c6:1 d6:2 c6:3 r:1 r:4 '
    s.mel(bell,a,.18,.2,0,wet=.5); s.mel(flute,b,.22,-.2,32,wet=.5); s.mel(brass,b,.15,.1,32,-12); s.mel(brass,a,.2,.1,64); s.mel(flute,a,.18,-.2,64,12,.5); s.mel(bell,a,.1,.3,64,12); s.out('finale',.17)
def amb_meer(): n=int(10.5*SR); t=np.arange(n)/SR; x=np.stack([filt(rng.normal(size=n),260)*(1.4+.5*np.sin(2*np.pi*t/5+k))+filt(rng.normal(size=n),[400,900],'band')*.12 for k in(0,1)],1); [np.add.at(x,(np.arange(len(b))+o,slice(None)),(b*.12)[:,None]) for o,b in((rng.integers(n-9000),bubb(300+60*(i%6),.13)) for i in range(26))]; write(loop(x),'sfx/amb_meer',4)
def amb_wind(): n=int(12.5*SR); t=np.arange(n)/SR; x=np.stack([filt(rng.normal(size=n),[180,900],'band')*(.7+.4*np.sin(2*np.pi*t/6+k)) for k in(0,1)],1); write(loop(x),'sfx/amb_wind',4)
def amb_lava(): n=int(9.5*SR); x=filt(rng.normal(size=n),160)*1.6; [np.add.at(x,np.arange(len(b))+o,b*.3) for o,b in((rng.integers(n-9000),bubb(90+20*(i%5),.16)) for i in range(22))]; write(loop(x[:,None]),'sfx/amb_lava',4)
def amb_station(): n=int(8.5*SR); t=np.arange(n)/SR; x=(np.sin(2*np.pi*55*t)+.6*np.sin(2*np.pi*82.5*t+np.sin(2*np.pi*t/4)))*.16+filt(rng.normal(size=n),500)*.35; write(loop(x[:,None]),'sfx/amb_station',4)
ma.S={
'blub':lambda:seq([(i*.07,bubb(260+i*110,.12)) for i in range(5)]),'schwimm':lambda:nb(.35,300,1800)*np.sin(np.pi*T(.35)/.35)**2*.9+seq([(.05+i*.05,bubb(420+90*i,.08)*.35) for i in range(4)]+[(0,np.zeros(int(.35*SR)))])[:int(.35*SR)],
'stroemung':lambda:filt(rng.normal(size=int(1.7*SR)),[180,900],'band')*env(int(1.7*SR),.4,.6)*1.3,'wind':lambda:filt(rng.normal(size=int(1.7*SR)),[350,1700],'band')*env(int(1.7*SR),.5,.7)*(1+.4*np.sin(2*np.pi*2.2*T(1.7))),
'schwerkraft':lambda:seq([(0,dec(sw(180,900,.5,.7),4)*.5),(.05,dec(sw(270,1350,.5,.7,'tri'),5)*.3),(.25,bell(1320,.5,.25))]),
'trike':lambda:np.tanh(sw(210,120,.6,.8,'saw')*env(int(.6*SR),.05,.3)*(1+.5*np.sin(2*np.pi*22*T(.6)))*.5+filt(sw(420,260,.6,1,'saw'),1200)*env(int(.6*SR),.08,.3)*.4),
'geysir':lambda:nb(1.3,250,4500)*env(int(1.3*SR),.08,.7)*.9+dec(sw(70,40,1.3),2)*.7,'tick':lambda:seq([(0,dec(nb(.03,2500,8000),130)*.8),(0,dec(sw(1500,1300,.04),60)*.4)]),
'glocke':lambda:bell(523,2,.6)+bell(392,2,.4)[:int(max(2,1.8)*SR)],'wecker':lambda:seq([(i*.05,bell(1865 if i%2 else 2093,.12,.4)[:int(.12*SR)]) for i in range(16)]),
'schmatz':lambda:seq([(0,dec(nb(.09,200,1400),30)*.9),(.06,bubb(170,.12)*.9),(.14,dec(nb(.07,500,2500),40)*.5)]),'putz':lambda:seq([(i*.16,nb(.15,900,5000)*np.sin(np.pi*T(.15)/.15)**2*.7) for i in range(5)]+[(0,sw(240,480,.8,1,'sq')*env(int(.8*SR),.1,.3)*.12)]),
'talk_krake':lambda:babble(150,8,21,7,2)*.9,'talk_trex':lambda:babble(95,7,22,5,4)*1.0,'talk_uhr':lambda:babble(260,9,23,5,1.6)*.8,'talk_kaiserin':lambda:babble(640,8,24,7,1.4)*.7,'talk_bot':lambda:seq([(i*.09,sw(f,f,.07,1,'sq')*env(int(.07*SR),.005,.02)*.35) for i,f in enumerate((440,660,440,880,550,740,440))]),
'talk_seepferd':lambda:babble(760,7,25,5,1)*.6,'talk_langhals':lambda:babble(135,6,26,3,1.5)*.9,'talk_hamster':lambda:babble(980,10,27,5,.8)*.55,'talk_lebkuchen':lambda:babble(420,7,28,4,1.8)*.7,'talk_alien':lambda:seq([(i*.1,dec(sw(700+230*((i*7)%5),500+300*((i*3)%4),.1),8)*.5) for i in range(7)]),'talk_maus':lambda:babble(1150,8,29,4,.6)*.5,
'drum1':lambda:seq([(0,dec(sw(150,70,.35),11)*.9),(0,dec(nb(.04,300,2500),80)*.4)]),'drum2':lambda:seq([(0,dec(sw(230,120,.28),14)*.85),(0,dec(nb(.04,600,3500),80)*.4)]),'bell1':lambda:bell(523,1.2,.5),'bell2':lambda:bell(659,1.2,.5),'bell3':lambda:bell(784,1.2,.5),'bell4':lambda:bell(1047,1.4,.5),
'tier_wal':lambda:sw(180,420,1.1,1.4)*env(int(1.1*SR),.3,.3)*.6+0*T(1.1),'tier_delfin':lambda:seq([(i*.16,dec(sw(3200,5200,.12),8)*.4) for i in range(3)]+[(.55+i*.03,dec(nb(.02,3000,9000),120)*.6) for i in range(12)]),
'tier_schaf':lambda:np.tanh(filt(sw(330,280,.9,1,'saw')*(1+.5*np.sin(2*np.pi*9*T(.9))),[300,2600],'band')*2)*env(int(.9*SR),.06,.25)*.5,
}
if __name__=='__main__':
    J=[meer,tief,dino,wolken,zucker,weltall,finale,amb_meer,amb_wind,amb_lava,amb_station]+list(ma.S); J=[j for j in J if len(sys.argv)<2 or (j if isinstance(j,str) else j.__name__) in sys.argv]
    with ProcessPoolExecutor(4) as p: list(p.map(run,J))
    print(len(J),'Audiodateien')
