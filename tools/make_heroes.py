"""Zerlegt die Figurenbögen (art_src/*_bogen.png) in Gliedmaßen-Atlas + Gelenkdaten für puppet.gd."""
from PIL import Image
import numpy as np, json, os
from PIL import ImageDraw
from scipy import ndimage as ni
R=os.path.join(os.path.dirname(__file__),'..'); O=R+'/game/art/sprites/'; U=2048/1200; Q=.78   # Koordinaten unten in 1200er-Einheiten
H=[dict(src='mika_bogen',flip=False,total=1.86,
  box=dict(head0=(5,215,302,540),head1=(303,215,597,540),head2=(598,215,893,540),head3=(894,215,1195,540),torso=(5,585,305,985),uarm=(465,620,595,793),larm=(465,620,595,980),thigh=(625,605,765,868),shin=(785,630,985,980),prop=(940,625,1195,905)),
  piv=dict(head0=(145,522),head1=(441,522),head2=(735,522),head3=(1032,522),torso=(163,905),uarm=(518,655),larm=(517,655),thigh=(695,650),shin=(858,672),prop=(1060,700)),
  sc=dict(head=1.1,torso=.92,uarm=1.0,larm=.72,thigh=.74,shin=.74,prop=.8),
  ends=dict(uarm=(528,772),thigh=(693,842),shin=965),shF=(84,712),shB=(243,705),neck=(165,640),legF=(128,925),legB=(208,925),back=(70,730),recolor=[.065,.13],cloth=['torso','uarm','larm'],hat=[.0,.52,.5]),
 dict(src='luma_bogen',flip=True,total=1.78,
  box=dict(head0=(5,295,300,548),head1=(303,285,597,548),head2=(600,295,892,548),head3=(896,295,1195,548),torso=(55,620,290,905),uarm=(330,655,445,872),larm=(495,650,615,898),thigh=(685,650,770,888),shin=(840,648,975,900),prop=(1005,575,1125,915)),
  piv=dict(head0=(150,532),head1=(447,530),head2=(738,530),head3=(1033,532),torso=(174,835),uarm=(392,690),larm=(557,685),thigh=(728,675),shin=(882,675),prop=(1062,800)),
  sc=dict(head=1.22,torso=1.0,uarm=.72,larm=.72,thigh=.70,shin=.70,prop=1.05),
  ends=dict(uarm=(388,845),thigh=(724,862),shin=886,hand=(550,872)),shF=(128,722),shB=(232,722),neck=(182,668),legF=(152,842),legB=(206,842),recolor=[.76,.07],cloth=['torso','uarm','larm'],hat=[.02,.50,.42])]
def passung(a,b,box,such=14):
    """Verschiebung (dx,dy), mit der Bild b auf Bild a passt (Ausschnitt box von a, z. B. Brille oder Hutstern)"""
    x0,y0,x1,y1=box; A=np.asarray(a.convert('RGB')).astype(float)[y0:y1,x0:x1]; B=np.asarray(b.convert('RGB')).astype(float); best=(1e9,0,0)
    for dy in range(-such-12,such+13):
        for dx in range(-such,such+1):
            if y0+dy<0 or x0+dx<0 or y1+dy>B.shape[0] or x1+dx>B.shape[1]: continue
            e=np.abs(A[::3,::3]-B[y0+dy:y1+dy:3,x0+dx:x1+dx:3]).mean()
            if e<best[0]: best=(e,-dx,-dy)
    return best
# Bereiche in den fertigen Köpfen: Passmarke, Augen (Ellipsen cx,cy,rx,ry)
AUGEN=[dict(marke=(180,190,340,300),augen=[(197,276,48,40),(325,276,25,36)]),dict(marke=(110,180,330,330),augen=[(207,275,32,28),(303,280,22,22)])]
def blinzeln(h,crops,parts):
    """head4 = ruhiges Gesicht (head0) mit geschlossenen Augen aus head1; der Mund bleibt unverändert"""
    a=crops['head0']; b=crops['head1']; d=AUGEN[h]; e,dx,dy=passung(a,b,d['marke'],30); print('passung',h,e,dx,dy)
    if h==1:   # Kerbe in Lumas Hutkrempe schließen
        big=a.resize((a.width*4,a.height*4),Image.LANCZOS); g=ImageDraw.Draw(big); q=lambda *p:[(x*4,y*4) for x,y in p]
        g.polygon(q((398,99),(411,106),(424,118),(434,132),(428,146),(405,150),(380,136),(384,112)),fill=(25,52,108,255)); g.line(q((396,97),(411,106),(424,118),(434,132),(438,142)),fill=(14,22,52,255),width=14,joint='curve')
        a=big.resize(a.size,Image.LANCZOS); crops['head0']=a
    v=Image.new('RGBA',a.size,(0,0,0,0)); v.paste(b,(dx,dy)); m=np.zeros((a.height,a.width)); yy,xx=np.mgrid[0:a.height,0:a.width]
    for cx,cy,rx,ry in d['augen']: m=np.maximum(m,np.clip((1.15-np.hypot((xx-cx)/rx,(yy-cy)/ry))/.22,0,1))
    A=np.asarray(a).astype(float); V=np.asarray(v).astype(float); m=(m*(V[...,3]>200)*(A[...,3]>200))[...,None]; o=A*(1-m)+V*m; o[...,3]=A[...,3]
    crops['head4']=Image.fromarray(o.astype(np.uint8)); parts['head4']=dict(p=list(parts['head0']['p']))
for h,c in enumerate(H):
    im=np.asarray(Image.open(f'{R}/art_src/{c["src"]}.png').convert('RGBA')).copy(); sc=lambda n:c['sc']['head' if n.startswith('head') else n]
    d=c['ends']; P=c['piv']; leg=(d['thigh'][1]-P['thigh'][1])*sc('thigh')+(d['shin']-P['shin'][1])*sc('shin'); ntop=(P['torso'][1]-c['neck'][1])*sc('torso'); htop=(P['head0'][1]-c['box']['head0'][1])*sc('head0'); m=c['total']/(leg+ntop+htop)
    parts={}; crops={}
    for n,(x0,y0,x1,y1) in c['box'].items():
        a=im[int(y0*U):int(y1*U),int(x0*U):int(x1*U)].copy(); al=a[...,3]>20; lb,k=ni.label(al)
        if k>1 and n!='prop': s=ni.sum(al,lb,range(1,k+1)); a[lb!=1+int(np.argmax(s))]=0      # Reste des Nachbarteils entfernen
        if h==0 and n=='uarm': a[int((790-y0)*U):]=0
        p=[(P[n][0]-x0)*U,(P[n][1]-y0)*U]; i=Image.fromarray(a); bx=i.getbbox(); i=i.crop(bx); p=[p[0]-bx[0],p[1]-bx[1]]
        if c['flip'] and n.startswith('head'): i=i.transpose(Image.FLIP_LEFT_RIGHT); p[0]=i.width-p[0]
        s=Q*sc(n); i=i.resize((round(i.width*s),round(i.height*s)),Image.LANCZOS); crops[n]=i; parts[n]=dict(p=[round(p[0]*s,1),round(p[1]*s,1)])
    blinzeln(h,crops,parts)
    W=1024; x=y=4; rh=0; pos={}
    for n,i in sorted(crops.items(),key=lambda t:-t[1].height):
        if x+i.width+4>W: x=4; y+=rh+6; rh=0
        pos[n]=(x,y); x+=i.width+6; rh=max(rh,i.height)
    HH=(y+rh+4+3)//4*4; at=Image.new('RGBA',(W,HH),(0,0,0,0))
    for n,i in crops.items(): at.paste(i,pos[n]); parts[n]['r']=[*pos[n],i.width,i.height]
    # Farbe unter transparente Ränder ziehen (keine dunklen Säume beim Verkleinern)
    A=np.asarray(at).copy(); ix=ni.distance_transform_edt(A[...,3]<8,return_distances=False,return_indices=True); A[...,:3]=A[ix[0],ix[1],:3]; Image.fromarray(A).save(O+f'hero{h}.png')
    st=sc('torso')*m; J=lambda q:[round((q[0]-P['torso'][0])*st,4),round((P['torso'][1]-q[1])*st,4)]; L=lambda n,e:[round((e[0]-P[n][0])*sc(n)*m,4),round((P[n][1]-e[1])*sc(n)*m,4)]
    joints=dict(hip=[0,round(leg*m,4)],shoulderF=J(c['shF']),shoulderB=J(c['shB']),neck=J(c['neck']),legF=J(c['legF']),legB=J(c['legB']),elbow=L('uarm',d['uarm']),knee=L('thigh',d['thigh']),prop=J(c['back']) if h==0 else L('larm',d['hand']))
    json.dump(dict(size=[W,HH],scale=round(m/(U*Q),6),parts=parts,joints=joints,cloth=c['cloth'],recolor=c['recolor'],hat=c['hat']),open(O+f'hero{h}.json','w'),indent=1)
    i=crops['head0']; s=max(i.size)+16; q=Image.new('RGBA',(s,s),(0,0,0,0)); q.paste(i,((s-i.width)//2,(s-i.height)//2)); q.resize((256,256),Image.LANCZOS).save(O+f'portrait{h}.png'); print(h,W,HH,round(m,5),joints)
