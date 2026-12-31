"""Modelliert alle 3D-Objekte prozedural in Blender (pip install bpy) und exportiert GLB.
Aufruf: python3 tools/make_models.py [name ...]   Materialnamen werden im Spiel durch Shader ersetzt (scripts/world/mat.gd)."""
import bpy, numpy as np, sys, os, math
OUT=os.path.abspath(os.path.join(os.path.dirname(__file__),'../game/art/models'))+'/'
C=lambda h: np.array([int(h[i:i+2],16) for i in (0,2,4)],float)/255
def nz(p,s,seed):
    r=np.random.default_rng(seed); o=0
    for k in range(5):
        d=r.normal(size=3); d/=np.linalg.norm(d); d2=np.cross(d,r.normal(size=3)); o=o+np.sin((p@d)*s*(1+k*.55)+r.random()*6)*np.cos((p@d2)*s*(1+k*.4)+r.random()*6)/(1+k*.6)
    return o/2
def rot(a,b=0,c=0):
    ca,sa,cb,sb,cc,sc=[f(v) for v in(a,b,c) for f in(np.cos,np.sin)]
    return np.array([[1,0,0],[0,ca,-sa],[0,sa,ca]])@np.array([[cb,0,sb],[0,1,0],[-sb,0,cb]])@np.array([[cc,-sc,0],[sc,cc,0],[0,0,1]])
class M:
    def __init__(s): s.v=[];s.f=[];s.m=[];s.c=[];s.uv=[];s.n=[];s.sm=[];s.k=0;s.mats=[]
    def add(s,v,f,mat,col='ffffff',uv=None,n=None,smooth=True,grad=None,var=0,seed=0,wind=0):
        v=np.asarray(v,float); c=np.tile(C(col) if isinstance(col,str) else col,(len(v),1)) if not(isinstance(col,np.ndarray) and col.ndim==2) else col.copy()
        if grad is not None:
            t=(v[:,2]-v[:,2].min())/max(1e-6,np.ptp(v[:,2])); c=C(grad)*(1-t[:,None])+c*t[:,None]
        if var: c=c*(1+var*nz(v,3.1,seed)[:,None])
        if mat not in s.mats: s.mats.append(mat)
        s.v.append(v); s.c.append(np.c_[np.clip(c,0,1),np.full(len(v),wind) if np.isscalar(wind) else wind]); s.uv.append(np.zeros((len(v),2)) if uv is None else np.asarray(uv,float)); s.n.append(np.zeros((len(v),3)) if n is None else n)
        for q in f: s.f.append([i+s.k for i in q]); s.m.append(s.mats.index(mat)); s.sm.append(smooth)
        s.k+=len(v); return s
    def xf(s,i0,R=None,t=(0,0,0),sc=1):
        for i in range(i0,len(s.v)): s.v[i]=s.v[i]*sc@(R.T if R is not None else np.eye(3))+np.array(t); s.n[i]=s.n[i]@(R.T if R is not None else np.eye(3))
        return s
    # --- Grundformen
    def grid(s,P,mat,col,wrap=True,cap=True,**k):
        a,b=P.shape[:2]; f=[]
        for i in range(a-1):
            for j in range(b if wrap else b-1): j2=(j+1)%b; f.append((i*b+j,i*b+j2,(i+1)*b+j2,(i+1)*b+j))
        v=P.reshape(-1,3)
        if cap and wrap: v=np.r_[v,[P[0].mean(0)],[P[-1].mean(0)]]; q=a*b; f+=[(q,(j+1)%b,j) for j in range(b)]+[(q+1,(a-1)*b+j,(a-1)*b+(j+1)%b) for j in range(b)]
        return s.add(v,f,mat,col,**k)
    def lathe(s,prof,mat,col,seg=20,c=(0,0,0),sx=1,sy=1,wob=0,seed=0,**k):
        a=np.arange(seg)/seg*2*np.pi; P=np.array([[(r*np.cos(t)*sx,r*np.sin(t)*sy,z) for t in a] for r,z in prof],float)
        if wob: P=P*(1+wob*nz(P.reshape(-1,3),2.2,seed).reshape(P.shape[0],seg,1)*[1,1,0])
        return s.grid(P+np.array(c),mat,col,**k)
    def tube(s,pts,rad,mat,col,seg=9,wob=0,seed=0,**k):
        p=np.asarray(pts,float); rad=np.broadcast_to(rad,len(p)); T=np.gradient(p,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); u=np.cross(T[0],[.3,.9,.21]); P=[]
        for i in range(len(p)):
            u=u-T[i]*(u@T[i]); u/=np.linalg.norm(u); w=np.cross(T[i],u); a=np.arange(seg)/seg*2*np.pi
            P.append(p[i]+rad[i]*(np.cos(a)[:,None]*u+np.sin(a)[:,None]*w))
        P=np.array(P)
        if wob: P+=wob*rad[:,None,None]*nz(P.reshape(-1,3),4,seed).reshape(len(p),seg,1)*(P-p[:,None])/np.maximum(rad[:,None,None],1e-6)
        return s.grid(P,mat,col,**k)
    def blob(s,c,r,mat,col,sub=3,amp=.0,fr=1.5,seed=0,R=None,flat=None,**k):
        v,f=ICO[sub]; r=np.broadcast_to(r,3); p=v*r; p=p*(1+amp*nz(p/ max(r)*2,fr,seed))[:,None]
        if flat is not None: p[:,2]=np.maximum(p[:,2],flat)
        if R is not None: p=p@R.T
        return s.add(p+np.array(c),f,mat,col,**k)
    def box(s,c,size,mat,col,b=.06,R=None,nseg=2,amp=0,seed=0,**k):
        h=np.array(size)/2; b=min(b,h.min()*.98); l=np.r_[np.linspace(-1,-1+1e-3,1)]; V=[];F=[]
        for ax in range(3):
            for sg in(-1,1):
                a1,a2=[(1,2),(2,0),(0,1)][ax]; g=[np.unique(np.r_[-h[i],-h[i]+b*np.linspace(0,1,nseg+1),h[i]-b*np.linspace(1,0,nseg+1)]) for i in(a1,a2)]
                G=np.zeros((len(g[0]),len(g[1]),3)); G[...,ax]=sg*h[ax]; G[...,a1]=g[0][:,None]; G[...,a2]=g[1][None]; q=len(np.concatenate(V)) if V else 0; V.append(G.reshape(-1,3)); n2=len(g[1])
                for i in range(len(g[0])-1):
                    for j in range(n2-1): t=(q+i*n2+j,q+(i+1)*n2+j,q+(i+1)*n2+j+1,q+i*n2+j+1); F.append(t if sg>0 else t[::-1])
        p=np.concatenate(V); inn=np.clip(p,-(h-b),h-b); d=p-inn; L=np.linalg.norm(d,axis=1,keepdims=True); p=inn+d/np.maximum(L,1e-9)*b
        if amp: p=p*(1+amp*nz(p,2.3,seed))[:,None]
        if R is not None: p=p@R.T
        return s.add(p+np.array(c),F,mat,col,**k)
    def cards(s,c,r,n,size,mat,top,bot,seed=0,wind=1.0,up=.35,zlo=None,zhi=None):
        g=np.random.default_rng(seed); r=np.broadcast_to(r,3); V=[];F=[];U=[];N=[];K=[]
        for i in range(n):
            z=1-2*(i+.5)/n; a=i*2.39996+g.normal()*.2; d=np.array([np.cos(a)*np.sqrt(1-z*z),np.sin(a)*np.sqrt(1-z*z),z]); p=d*r*(.72+.3*g.random()); e=d*.8+g.normal(size=3)*.45; e/=np.linalg.norm(e)
            x=np.cross(e,g.normal(size=3)); x/=np.linalg.norm(x); y=np.cross(e,x); S=size*(.75+.5*g.random())/2; q=len(V)*4
            V.append(p+np.array([-x-y,x-y,x+y,-x+y])*S); F.append((q,q+1,q+2,q+3)); U.append([(0,0),(1,0),(1,1),(0,1)])
            nn=(V[-1]/r)*.75+d*.4+[0,0,up]; N.append(nn/np.linalg.norm(nn,axis=1,keepdims=True))
            t=np.clip(d[2]*.5+.5+g.normal()*.16,0,1)*np.clip((np.linalg.norm(p/r)-.6)/.35,.25,1); K.append(np.tile(C(bot)*(1-t)+C(top)*t,(4,1)))
        return s.add(np.concatenate(V)+np.array(c),F,mat,np.concatenate(K),uv=np.concatenate(U),n=np.concatenate(N),wind=wind)
    def export(s,name):
        me=bpy.data.meshes.new(name); V=np.concatenate(s.v); me.from_pydata(V.tolist(),[],s.f); me.update()
        for m in s.mats: me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
        me.polygons.foreach_set('material_index',s.m); me.polygons.foreach_set('use_smooth',s.sm)
        li=np.zeros(len(me.loops),int); me.loops.foreach_get('vertex_index',li); uv=me.uv_layers.new(name='UVMap'); uv.data.foreach_set('uv',np.concatenate(s.uv)[li].ravel())
        ca=me.color_attributes.new('Color','FLOAT_COLOR','POINT'); ca.data.foreach_set('color',np.concatenate(s.c).ravel())
        me.color_attributes.active_color_index=0; me.color_attributes.render_color_index=0
        vn=np.zeros(len(V)*3); me.vertices.foreach_get('normal',vn); vn=vn.reshape(-1,3); N=np.concatenate(s.n)
        # doppelte Kantenpunkte (Boxen) glatt verbinden
        key=np.round(V,4); _,inv=np.unique(key,axis=0,return_inverse=True); inv=inv.ravel(); acc=np.zeros((inv.max()+1,3)); np.add.at(acc,inv,vn); vn=acc[inv]; vn/=np.maximum(np.linalg.norm(vn,axis=1,keepdims=True),1e-9)
        has=np.linalg.norm(N,axis=1)>.01; vn[has]=N[has]; pn=np.zeros(len(me.polygons)*3); me.polygons.foreach_get('normal',pn); pn=pn.reshape(-1,3); ln=vn[li]
        for i,p in enumerate(me.polygons):
            if not s.sm[i]: ln[p.loop_start:p.loop_start+p.loop_total]=pn[i]
        me.normals_split_custom_set(ln.tolist())
        o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
        bpy.ops.export_scene.gltf(filepath=OUT+name+'.glb',use_selection=True,export_apply=False,export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_yup=True,export_materials='EXPORT')
        bpy.data.objects.remove(o); return sum(len(f)-2 for f in s.f)
def ico():
    import bmesh; o=[]
    for i in range(6):
        b=bmesh.new(); bmesh.ops.create_icosphere(b,subdivisions=max(1,i),radius=1); b.verts.ensure_lookup_table(); o.append((np.array([v.co[:] for v in b.verts]),[tuple(v.index for v in f.verts) for f in b.faces])); b.free()
    return o
L={}
def model(f): L[f.__name__]=f; return f
def curve(a,b,bend,n=9,seed=0):
    t=np.linspace(0,1,n)[:,None]; r=np.random.default_rng(seed); o=r.normal(size=3)*bend; return np.array(a)*(1-t)+np.array(b)*t+np.sin(t*np.pi)*o+np.sin(t*2*np.pi)*r.normal(size=3)*bend*.4
def trunk(m,h,r0,r1,bend,seed,roots=5,col='b08a68',grad='6d4c3c',mat='bark',flare=1.9):
    n=14; t=np.linspace(0,1,n); p=curve((0,0,-.3),(0,0,h),bend,n,seed); rad=r0*(1-t)+r1*t+r0*(flare-1)*np.exp(-t*h/ (r0*2.2)); m.tube(p,rad,mat,col,seg=14,wob=.09,seed=seed,grad=grad)
    g=np.random.default_rng(seed+5)
    for i in range(roots):
        a=i/roots*6.283+g.random()*.5; d=np.array([np.cos(a),np.sin(a),0]); l=r0*(2.6+g.random()*1.4); m.tube([d*r0*.6+[0,0,r0*1.5],d*r0*1.35+[0,0,r0*.6],d*l*.75+[0,0,r0*.16],d*l+[0,0,-r0*.3]],[r0*.42,r0*.4,r0*.25,r0*.08],mat,grad,seg=7)
    return p
def tree(name,h,r0,clumps,leaf,top,bot,seed,size=1.1,bend=.35,col='b08a68',grad='6d4c3c',nc=95):
    m=M(); p=trunk(m,h,r0,r0*.45,bend,seed,col=col,grad=grad); g=np.random.default_rng(seed)
    for (x,y,z,r) in clumps:
        c=np.array([x,y,z]); i=min(13,max(5,int(13*min(1,z/h)-3))); m.tube(curve(p[i],c-[0,0,r*.2],.12,6,seed),np.linspace(r0*.42,r0*.12,6),'bark',col,seg=7)
        m.blob(c,(r*.74,r*.74,r*.6),'solid_leaf',bot,sub=2,amp=.08,seed=seed,grad=bot); m.cards(c,(r,r,r*.8),int(nc*r*r/1.1)+40,size*.92,leaf,top,bot,seed=int(g.integers(9999)))
    return m
@model
def tree_oak_a(): return tree('',3.4,.34,[(0,0,5.2,1.7),(-1.5,.1,4.2,1.25),(1.55,-.2,4.4,1.3),(.4,-.9,3.9,1.0),(-.3,.9,4.4,1.1)],'leaves','ffffff','46603f',1)
@model
def tree_oak_b(): return tree('',4.4,.3,[(.5,0,6.2,1.45),(-1.1,.2,5.2,1.2),(1.7,-.3,5.1,1.05),(-.2,-.8,4.6,.9),(2.2,.3,4.0,.7)],'leaves_round','fff0c8','50683a',4,bend=.7)
@model
def tree_blossom(): return tree('',3.0,.27,[(0,0,4.5,1.5),(-1.4,-.2,3.8,1.05),(1.4,.1,3.7,1.15),(.3,-.9,3.4,.85)],'blossom','ffffff','d58ab8',7,bend=.6,col='8d6a6a',grad='4f3a44')
@model
def tree_teal(): return tree('',4.0,.3,[(0,0,5.7,1.55),(-1.3,0,4.7,1.1),(1.2,-.4,4.7,1.2)],'leaves_round','b4ead2','2f5f62',11,bend=.5,col='9a8fa8',grad='4f4a66')
@model
def tree_fir():
    m=M(); trunk(m,5.6,.24,.05,.1,3,roots=4)
    for i in range(6): r=1.75-i*.26; z=1.35+i*.82; m.lathe([(r*.86,z),(r*.5,z+.55),(.1,z+1.3)],'solid_leaf','24452f',seg=12,grad='16301f'); m.cards((0,0,z+.3),(r,r,.5),int(60*r)+12,.95,'needles','e8f4dc','3a5f4c',seed=i+30,up=.5)
    return m
@model
def tree_giant():
    m=M(); trunk(m,16,1.5,1.15,.7,21,roots=9,flare=2.0); g=np.random.default_rng(2)
    for i in range(5): a=i*1.4; z=8+i*1.6; e=np.array([np.cos(a)*4.4,np.sin(a)*2.5,z+2]); m.tube(curve((0,0,z),e,.5,8,i),np.linspace(.55,.18,8),'bark','a07d60',seg=9); m.cards(e,(2.6,2.2,1.5),130,1.9,'leaves','ffffff','5f8f6a',seed=i); m.blob(e,(2,1.7,1),'solid_leaf','4d7f4a',sub=2)
    for i in range(9): a=g.random()*6.28; z=1+g.random()*6; r=.35+.3*g.random(); p=np.array([np.cos(a)*1.55,np.sin(a)*1.55,z]); m.lathe([(.0,0),(r,.02),(r*.96,.1),(r*.5,.2),(0,.24)],'plain','f2a65e',seg=14,c=p,grad='b35d3a')
    return m
def cap(m,c,R,H,col,edge,mat='mushcap',seed=0,spots=12,scol='fff6dc',smat='plain',gill='f3dcc0'):
    pr=[(R*np.sin(t)**.85,H*np.cos(t)) for t in np.linspace(1e-3,np.pi/2,11)][::-1]; m.lathe([(R*.2,-H*.02),(R*.72,-H*.10),(R*.97,-H*.10)],mat.replace('mushcap','plain').replace('glow','glow'),gill,seg=26,c=c,grad='c79f86',cap=False); m.lathe([(R*.97,-H*.10),(R*1.03,-H*.03)]+pr,mat,col,seg=26,c=c,wob=.03,seed=seed,grad=edge)
    g=np.random.default_rng(seed)
    for i in range(spots):
        t=np.arccos(1-g.random()*.8); a=i*2.4+g.random()*.5; n=np.array([np.sin(t)**.85*np.cos(a),np.sin(t)**.85*np.sin(a),np.cos(t)]); p=n*[R,R,H]; q=R*(.07+.09*g.random()); nn=n/[R,R,H]; nn/=np.linalg.norm(nn); u=np.cross(nn,[.3,.5,.8]); u/=np.linalg.norm(u); w=np.cross(nn,u); m.blob(np.array(c)+p,(q,q,q*.35),smat,scol,sub=2,R=np.stack([u,w,nn],1))
def mush(R,H,h,col,edge,seed,mat='mushcap',**k):
    m=M(); m.lathe([(R*.34,-.2),(R*.36,.05),(R*.26,h*.35),(R*.2,h*.7),(R*.24,h)],'plain','fff3dc',seg=16,wob=.06,seed=seed,grad='cdb092'); m.lathe([(R*.24,h*.70),(R*.42,h*.62),(R*.45,h*.58),(R*.23,h*.66)],'plain','fff0d8',seg=18,cap=False); cap(m,(0,0,h),R,H,col,edge,mat,seed,**k); return m
@model
def mush_red(): return mush(.55,.42,.6,'f0463c','b3203a',1)
@model
def mush_big(): return mush(1.7,1.15,2.8,'ff7a45','c93a4a',2,spots=18)
@model
def mush_violet(): return mush(1.3,1.0,3.6,'b07af5','6a3fc0',3,spots=16,scol='c8fff4',smat='glow')
@model
def mush_glow():
    m=mush(.34,.3,.5,'5ff0e0','2a9fd8',4,mat='glow',spots=6,smat='glow'); i=len(m.v); q=mush(.22,.2,.32,'7af5c8','2ab0c8',5,mat='glow',spots=4,smat='glow')
    for a in range(len(q.v)): pass
    q.xf(0,rot(0,.2),(.42,-.1,0)); 
    for v,c,u,n in zip(q.v,q.c,q.uv,q.n): m.v.append(v);m.c.append(c);m.uv.append(u);m.n.append(n)
    mp=[m.mats.index(x) if x in m.mats else (m.mats.append(x) or len(m.mats)-1) for x in q.mats]
    m.f+= [[z+m.k for z in f] for f in q.f]; m.m+=[mp[x] for x in q.m]; m.sm+=q.sm; m.k+=q.k; return m
def house(col,edge,seed,h=2.3,R=2.1):
    m=M(); m.lathe([(1.45,-.3),(1.5,.1),(1.3,h*.5),(1.12,h*.85),(1.2,h+.2)],'plain','fff0d6',seg=28,wob=.05,seed=seed,grad='d8b48c'); cap(m,(0,0,h),R,1.65,col,edge,seed=seed,spots=20)
    m.box((.1,-1.32,.72),(.86,.24,1.5),'wood','c98a55',b=.12); m.tube([(-.45,-1.4,.0),(-.45,-1.42,1.1),(-.2,-1.42,1.52),(.1,-1.42,1.66),(.4,-1.42,1.52),(.65,-1.42,1.1),(.65,-1.4,.0)],.1,'rock','e8dcc8',seg=8); m.blob((.4,-1.48,.72),.06,'metal','ffd35a',sub=2)
    for x,y,z in((-.92,-.92,1.35),(1.0,-.82,1.4)): m.lathe([(.0,-.05),(.3,-.05),(.34,0),(.3,.08),(.0,.08)],'wood','a86a40',seg=18); a=math.atan2(x,-y); m.xf(len(m.v)-1,rot(math.pi/2,0,0)@np.eye(3)); m.xf(len(m.v)-1,rot(0,0,a),(x,y,z)); m.lathe([(0,0),(.25,0),(.25,.1),(0,.1)],'window','ffd77a',seg=18); m.xf(len(m.v)-1,rot(math.pi/2,0,0)); m.xf(len(m.v)-1,rot(0,0,a),(x*1.02,y*1.02,z))
    m.tube([(.9,.3,h+1.0),(1.0,.3,h+1.6),(1.0,.3,h+2.0)],[.22,.2,.26],'rock','c9b8a8',seg=10); m.box((.1,-1.75,.02),(1.1,.6,.16),'rock','d8d0c0',b=.07,amp=.05); return m
@model
def house_red(): return house('ef4b3f','a8213c',5)
@model
def house_blue(): return house('4a8ff0','2a4fb8',6,h=2.7,R=1.9)
@model
def house_yellow(): return house('ffb53a','d8662a',9,h=2.0,R=2.3)
def leafbush(leaf,top,bot,seed,berries=None):
    m=M(); g=np.random.default_rng(seed)
    for x,y,r in((0,0,.75),(.62,.1,.55),(-.6,-.1,.58),(.15,-.4,.5)): m.blob((x,y,r*.55),(r*.78,r*.78,r*.62),'solid_leaf',bot,sub=2,amp=.1); m.cards((x,y,r*.6),(r,r,r*.85),60,.62,leaf,top,bot,seed=int(g.integers(999)),wind=.6)
    if berries:
        for i in range(14): a=g.random()*6.28; t=g.random()*1.2; m.blob((np.cos(a)*np.sin(t)*1.0,np.sin(a)*np.sin(t)*.8,.35+.8*np.cos(t)),.075,'plain',berries,sub=2)
    return m
@model
def bush_a(): return leafbush('leaves','f0f6d8','3c5f38',1)
@model
def bush_b(): return leafbush('leaves_round','ffffff','42602f',2,'ff4f6a')
@model
def bush_c(): return leafbush('blossom','ffffff','b87ad0',3)
def blade(m,p0,d,L,w,mat,c0,c1,arch=.5,seg=5,wind=1):
    d=np.array(d,float); s=np.cross(d,[0,0,1]); s/=np.linalg.norm(s); t=np.linspace(0,1,seg); P=np.array(p0)+np.outer(t,d*L)+np.outer(-(t**2)*arch*L,[0,0,1]); W=w*np.sin(np.pi*(t*.86+.14))**.8; W[-1]=.004
    v=np.stack([P-s*W[:,None],P+[0,0,-w*.25],P+s*W[:,None]],1).reshape(-1,3); f=[]
    for i in range(seg-1):
        for j in(0,1): f.append((i*3+j,i*3+j+1,i*3+j+4,i*3+j+3))
    k=C(c0)*(1-np.repeat(t,3)[:,None])+C(c1)*np.repeat(t,3)[:,None]; m.add(v,f,mat,k,wind=np.repeat(t,3)*wind)
@model
def fern():
    m=M(); g=np.random.default_rng(1)
    for i in range(11): a=i*2.4; e=.75+g.random()*.5; blade(m,(0,0,0),(np.cos(a)*.8,np.sin(a)*.8,e),1.0+g.random()*.4,.11,'foliage','1f4a26','7fa84c',arch=.75,seg=7)
    return m
@model
def laubdach():     # nur für Schatten: lockere Zweige mit Lücken
    m=M(); g=np.random.default_rng(5)
    for i in range(5):
        a=i*1.257+g.random()*.6; l=1.4+g.random()*1.6; e=np.array([np.cos(a)*l,np.sin(a)*l,g.normal()*.3]); m.tube(curve((0,0,0),e,.2,5,i),np.linspace(.07,.02,5),'bark','806048',seg=5)
        for t in(.45,.75,1.0): m.cards(e*t,(.55,.55,.3),7,.95,'leaves','ffffff','ffffff',seed=i*7+int(t*9))
    return m
@model
def grass_tuft():
    m=M(); g=np.random.default_rng(3)
    for i in range(15): a=g.random()*6.28; k=g.random(); blade(m,(g.normal()*.13,g.normal()*.13,-.03),(np.cos(a)*(.25+.5*k),np.sin(a)*(.25+.5*k),1),.22+g.random()*.3,.0135,'grass','3d5a28',['93b552','a8c062','7ea34a','cdc684'][int(g.integers(4)) if i%5 else 3],arch=.2+.35*k,seg=4)
    return m
def flower(pet,cen,n,seed,glow=False,L=.62):
    m=M(); m.tube(curve((0,0,-.05),(.04,0,L),.05,6,seed),.018,'foliage','4f9a45',seg=5,wind=np.r_[np.repeat(np.linspace(0,1,6),5),0,1]); a0=0
    for i in range(2): a=i*3+1; blade(m,(0,0,.05),(np.cos(a),np.sin(a),.8),.3,.05,'foliage','3f8a40','8fd860',seg=5,wind=.4)
    V,F=[],[]; q=0
    for i in range(n):
        a=i/n*6.283; t=np.linspace(0,1,5); w=.085*np.sin(np.pi*(t*.8+.15)); r=.03+t*.2; z=L+.03*np.sin(t*3)+.05*t; d=np.array([np.cos(a),np.sin(a)]); s=np.array([-d[1],d[0]])
        for k in range(5):
            for sg in(-1,1): V.append([.04+d[0]*r[k]+s[0]*w[k]*sg,d[1]*r[k]+s[1]*w[k]*sg-.0,z[k]])
        F+=[(q+2*k,q+2*k+1,q+2*k+3,q+2*k+2) for k in range(4)]; q+=10
    m.add(np.array(V)@rot(.0).T,F,'petal_glow' if glow else 'foliage',pet,wind=1); m.blob((.04,0,L+.03),(.06,.06,.045),'glow' if glow else 'plain',cen,sub=2,wind=1); m.xf(len(m.v)-2,rot(.7),(0,L*.64*1.0,L*.235)); return m
@model
def flower_yellow(): return flower('ffd84a','ff9a3a',9,1)
@model
def flower_pink(): return flower('ff7ab5','ffe27a',6,2)
@model
def flower_blue(): return flower('6a9cff','fff3b0',7,3,L=.5)
@model
def flower_glow(): return flower('7affea','ffffff',6,4,glow=True,L=.75)
@model
def reed():
    m=M(); g=np.random.default_rng(8)
    for i in range(7):
        x,y=g.normal(size=2)*.16; h=1.0+g.random()*.6; m.tube([(x,y,-.3),(x*1.2,y,h*.5),(x*1.5,y,h)],.016,'foliage','6fae55',seg=5,wind=.5); m.lathe([(.0,0),(.05,.03),(.05,.24),(0,.28)],'plain','8a5a35',seg=8,c=(x*1.5,y,h-.12)); blade(m,(x,y,-.2),(g.normal()*.3,g.normal()*.3,1),1.1,.03,'foliage','3f8a45','a5e070',wind=.7)
    return m
@model
def lily():
    m=M(); 
    for x,y,r in((0,0,.55),(.85,.3,.38),(-.6,.5,.33)): a=np.linspace(.25,6.03,20); m.add([(x,y,.03)]+[(x+np.cos(t)*r,y+np.sin(t)*r,.06) for t in a],[(0,i,i+1) for i in range(1,20)],'plain','62c06a')
    for k,(n,r,z,c) in enumerate(((8,.3,.1,'ff9ac8'),(6,.2,.2,'ffd0e6'))):
        for i in range(n): a=i/n*6.283+k*.3; blade(m,(0,0,.06),(np.cos(a),np.sin(a),.4+k*.8),r,.07,'foliage','ff7ab0',c,arch=-.3,wind=0)
    m.blob((0,0,.14),.06,'glow','ffe27a',sub=2); return m
def rock(seed,s,am=.28,col='ffffff',moss=True):
    m=M(); g=np.random.default_rng(seed); v,f=ICO[4]; p=v.copy()
    for i in range(16): d=g.normal(size=3); d/=np.linalg.norm(d); h=.72+.2*g.random(); o=np.maximum(p@d-h,0); p-=o[:,None]*d
    p=p*np.array(s)*(1+.04*nz(v,5,seed))[:,None]; p[:,2]=np.maximum(p[:,2],-s[2]*.45); m.add(p,f,'rockmoss' if moss else 'rock',col,grad='a8a4b8'); return m
@model
def rock_a(): return rock(1,(1,.85,.75))
@model
def rock_b(): return rock(5,(.75,.7,1.05))
@model
def rock_c(): return rock(9,(1.7,1.1,.8))
@model
def rock_pillar(): return rock(14,(1.6,1.4,5.5))
def crystals(cols,seed,n=7,s=1):
    m=M(); g=np.random.default_rng(seed)
    for i in range(n):
        a=i*2.4; t=0 if i==0 else .25+.4*g.random(); h=(1.5 if i==0 else .55+.6*g.random())*s; r=h*.17; R=rot(0,0,a)@rot(0,t); pr=[(r*.7,-.2*h),(r,.1*h),(r*.92,.72*h),(.001,h)]; q=np.arange(6)/6*6.283
        P=np.array([[(x*np.cos(k),x*np.sin(k),z) for k in q] for x,z in pr]); v=[];f=[]
        for u in range(3):
            for w in range(6): b=len(v); v+=[P[u,w],P[u,(w+1)%6],P[u+1,(w+1)%6],P[u+1,w]]; f.append((b,b+1,b+2,b+3))
        m.add((np.array(v)@R.T)+[np.cos(a)*.22*(i>0)*s,np.sin(a)*.22*(i>0)*s,0],f,'crystal',cols[i%len(cols)],smooth=False)
    return m
@model
def crystal_blue(): return crystals(['6ae0ff','4a9cff','a0f0ff'],1)
@model
def crystal_pink(): return crystals(['ff8ae0','c06aff','ffc0f0'],2)
@model
def crystal_gold(): return crystals(['ffe27a','ffb84a'],3,5)
@model
def gem():
    m=M(); q=np.arange(8)/8*6.283; rs=[(.001,-.34),(.27,.06),(.17,.2),(.001,.2)]; v=[];f=[]
    P=np.array([[(x*np.cos(k),x*np.sin(k),z) for k in q] for x,z in rs])
    for u in range(3):
        for w in range(8): b=len(v); v+=[P[u,w],P[u,(w+1)%8],P[u+1,(w+1)%8],P[u+1,w]]; f.append((b,b+1,b+2,b+3))
    return m.add(v,f,'crystal','8af0ff',smooth=False)
def standup(m,i0=0): return m.xf(i0,rot(math.pi/2))
@model
def coin():
    m=M(); m.lathe([(0,-.05),(.2,-.05),(.22,-.075),(.27,-.07),(.285,0),(.27,.07),(.22,.075),(.2,.05),(0,.05)],'metal','ffd23f',seg=28); 
    for z in(-.05,.05):
        a=np.arange(10)/10*6.283; r=np.where(np.arange(10)%2==0,.15,.07); m.add([(0,0,z*1.7)]+[(np.sin(t)*q,np.cos(t)*q,z*1.1) for t,q in zip(a,r)],[(0,(i+1)%10+1,i+1) if z>0 else (0,i+1,(i+1)%10+1) for i in range(10)],'metal','fff0a0',smooth=False)
    return standup(m)
@model
def star():
    m=M(); a=np.arange(10)/10*6.283; r=np.where(np.arange(10)%2==0,.42,.2); ring=[(np.sin(t)*q,0,np.cos(t)*q) for t,q in zip(a,r)]; v=[(0,-.16,0),(0,.16,0)]+ring; f=[]
    for i in range(10): j=(i+1)%10; f+=[(0,2+i,2+j)[::-1],(1,2+i,2+j)]
    return m.add(v,f,'stargold','ffdf55',smooth=False)
@model
def key():
    m=M(); a=np.linspace(0,6.283,18,endpoint=False); m.tube([(np.cos(t)*.17,0,.35+np.sin(t)*.17) for t in np.r_[a,a[:1]]],.05,'metal','ffd23f',seg=8); m.tube([(0,0,.2),(0,0,-.4)],.05,'metal','ffd23f'); m.box((.1,0,-.36),(.18,.08,.08),'metal','ffd23f',b=.02); m.box((.08,0,-.2),(.14,.08,.07),'metal','ffd23f',b=.02); m.blob((0,0,.35),(.08,.05,.08),'crystal','ff5a7a',sub=2); return m
@model
def fossil():
    m=M(); t=np.linspace(0,5.2*np.pi,70); r=.05+.42*(t/t[-1])**1.5; m.tube(np.c_[np.cos(t)*r,np.zeros(70),np.sin(t)*r],.02+.12*(t/t[-1])**1.3*(1+.12*np.sin(t*7)),'plain','e8d3a8',seg=9,grad='b08a5a'); return m
@model
def chest_base():
    m=M(); m.box((0,0,.33),(1.2,.8,.66),'wood','d89a60',b=.06)
    for x in(-.5,0,.5): m.box((x,0,.33),(.12,.86,.7),'metal','ffc844',b=.03)
    m.box((0,0,.64),(1.26,.86,.09),'metal','ffc844',b=.03); m.box((0,-.44,.5),(.26,.08,.3),'metal','ffe27a',b=.05); m.blob((0,-.49,.5),(.05,.03,.07),'plain','4a2a20',sub=2); m.lathe([(0,.55),(.5,.55),(.45,.72),(0,.78)],'metal','ffd94a',sx=1,sy=.6,seg=16); return m
@model
def chest_lid():
    m=M(); a=np.linspace(0,np.pi,9)
    for x0,x1,r,mat,c in((-.6,.6,.4,'wood','d89a60'),(-.56,-.44,.44,'metal','ffc844'),(-.06,.06,.44,'metal','ffc844'),(.44,.56,.44,'metal','ffc844')):
        P=np.array([[(x,-np.cos(t)*r-.4,np.sin(t)*r*.8) for t in a] for x in(x0,x1)]); v=np.r_[P[0],P[1]]; f=[(i,i+1,i+10,i+9) for i in range(8)]; m.add(v,f+[tuple(range(9))[::-1],tuple(range(9,18))],mat,c,smooth=False)
    return m
@model
def pushstone():
    m=M(); m.box((0,0,.8),(1.6,1.6,1.6),'bricks','fff2dc',b=.13,amp=.015)
    for s in(-1,1): m.lathe([(0,0),(.42,0),(.46,.05),(.36,.08),(.3,.04),(0,.04)],'metal','ffc65a',seg=24); m.xf(len(m.v)-1,rot(math.pi/2),(0,s*.79 if s<0 else .82,.8))
    m.blob((0,-.84,.8),(.16,.07,.16),'crystal','ff9a4a',sub=2); return m
@model
def plate():
    m=M(); m.lathe([(0,0),(.95,0),(.95,.14),(.85,.2),(0,.2)],'metal','ffb45a',seg=28); m.lathe([(0,.2),(.5,.2),(.5,.24),(0,.24)],'glowtint','ffffff',seg=24); return m
@model
def plate_ring(): return M().lathe([(1.0,-.1),(1.25,-.1),(1.25,.1),(1.15,.16),(1.0,.14)],'bricks','e8e0d0',seg=28,cap=False)
@model
def lever_base(): m=M(); m.box((0,0,.2),(.8,.55,.4),'bricks','f0e6d4',b=.1); m.tube([(-.22,0,.4),(-.1,0,.52),(.1,0,.52),(.22,0,.4)],.09,'metal','ffc65a'); return m
@model
def lever_arm(): m=M(); m.tube([(0,0,0),(0,0,1.0)],[.06,.05],'metal','c9d3e0'); m.blob((0,0,1.08),.15,'plain','ff5a4a',sub=3); return m
@model
def wheel():
    m=M(); a=np.linspace(0,6.283,25); m.tube([(np.cos(t)*.62,0,np.sin(t)*.62) for t in a],.075,'wood','d89a60',seg=9)
    for i in range(6): t=i/6*6.283; d=np.array([np.cos(t),0,np.sin(t)]); m.tube([d*.1,d*.85],[.05,.045],'wood','c98a50',seg=8); m.blob(d*.87,.085,'metal','ffc65a',sub=2)
    m.lathe([(0,-.12),(.17,-.12),(.17,.12),(0,.12)],'metal','ffc65a',seg=16); m.xf(len(m.v)-1,rot(math.pi/2)); return m
@model
def wheel_stand(): m=M(); m.box((0,.25,.55),(.34,.24,1.3),'wood','b87a48',b=.06); m.box((0,.2,.06),(1.0,.7,.2),'bricks','e8dcc8',b=.07); m.tube([(0,.2,1.0),(0,-.1,1.0)],.07,'metal','c9d3e0'); return m
@model
def mirror_stand():
    m=M(); m.lathe([(0,0),(.55,0),(.55,.12),(.35,.2),(.12,.3),(.1,.75),(0,.75)],'metal','ffc65a',seg=20); m.tube([(np.cos(t)*.72,0,1.45+np.sin(t)*.72) for t in np.linspace(-np.pi,0,15)],.06,'metal','ffc65a'); return m
@model
def mirror_disc(): m=M(); m.lathe([(0,-.03),(.55,-.03),(.6,-.06),(.68,-.04),(.68,.04),(.6,.06),(.55,.03),(0,.03)],'metal','ffd98a',seg=30); m.lathe([(0,-.045),(.55,-.045),(.55,.045),(0,.045)],'mirror','dff6ff',seg=30); return m
@model
def emitter():
    m=M(); m.lathe([(0,-.1),(.7,-.1),(.6,.2),(.4,.35),(.34,.9),(.5,1.05),(.5,1.15),(0,1.15)],'bricks','e8e0f0',seg=18)
    for i in range(3): a=i*2.09+.5; m.tube([(np.cos(a)*.42,np.sin(a)*.42,1.05),(np.cos(a)*.6,np.sin(a)*.6,1.4),(np.cos(a)*.42,np.sin(a)*.42,1.75)],[.08,.06,.02],'metal','ffc65a')
    return m
@model
def orb(): return M().blob((0,0,0),.33,'glowtint','ffffff',sub=3)
@model
def pillar(): m=M(); m.box((0,0,.2),(1.3,1.3,.5),'bricks','ffffff',b=.08); m.lathe([(.5,.4),(.46,1),(.42,3.2),(.5,3.4)],'bricks','ffffff',seg=16,wob=.03); m.box((0,0,3.6),(1.2,1.2,.4),'bricks','ffffff',b=.08); return m
@model
def pillar_broken(): m=M(); m.box((0,0,.2),(1.3,1.3,.5),'bricks','ffffff',b=.08); m.lathe([(.5,.4),(.46,1),(.44,1.7),(.25,2.0),(.1,1.8)],'bricks','ffffff',seg=16,wob=.12,seed=3); m.lathe([(0,-.7),(.44,-.7),(.44,.6),(0,.7)],'bricks','ffffff',seg=16,wob=.05); m.xf(len(m.v)-1,rot(math.pi/2,0,.4),(1.4,-.3,.4)); return m
@model
def arch():
    m=M(); g=np.random.default_rng(4)
    for s in(-1,1):
        for i in range(4): m.box((s*1.75+g.normal()*.03,0,.45+i*.86),(1.0+g.random()*.12,1.1,.84),'bricks','ffffff',b=.1,amp=.02,seed=i)
    for i in range(7): a=(i+.5)/7*np.pi; m.box((np.cos(a)*1.8,0,3.65+np.sin(a)*1.7),(.86,1.15,.9),'bricks','ffffff',b=.1,R=rot(0,-(a-np.pi/2)),amp=.02,seed=i)
    m.blob((0,-.55,5.4),(.24,.16,.24),'crystal','6af0ff',sub=2); return m
@model
def gate():
    m=M(); m.box((0,0,2.0),(.9,2.6,4.0),'bricks','e8ddff',b=.12)
    for z in(.7,2.0,3.3): m.box((0,0,z),(1.0,2.7,.24),'metal','ffc65a',b=.05)
    m.blob((0,-1.36,2.0),(.3,.1,.3),'glowtint','ffffff',sub=2); return m
@model
def door():
    m=M(); 
    for s in(-1,1): m.tube([(s*1.0,0,-.1),(s*1.05,0,1.2),(s*.95,0,2.0)],[.2,.17,.16],'bark','c8a080',seg=10,wob=.1)
    m.tube([(np.cos(t)*.95,0,2.0+np.sin(t)*.8) for t in np.linspace(0,np.pi,12)],.17,'bark','c8a080',seg=10,wob=.1); a=np.linspace(0,np.pi,12); ring=[(-.85,0,0),(.85,0,0)]+[(np.cos(t)*.85,0,2.0+np.sin(t)*.7) for t in a]; m.add(np.array(ring)+[0,.05,0],[tuple(range(14))],'portal','ffffff',uv=[(x/1.7+.5,z/2.7) for x,_,z in ring],smooth=False)
    for i in range(7): t=i/6*np.pi; m.blob((np.cos(t)*1.12,-.05,2.05+np.sin(t)*.98),.09,'glowtint','ffffff',sub=2)
    return m
@model
def lantern(): m=M(); m.tube([(0,0,-.1),(0,0,2.2),(.12,0,2.55),(.5,0,2.6)],[.09,.07,.06,.04],'wood','a8703f'); m.lathe([(0,0),(.17,0),(.21,.06),(.21,.36),(.12,.46),(.03,.55)],'glow','ffc85a',seg=8,c=(.5,0,2.0)); m.lathe([(.23,0),(.25,.05),(.03,.2)],'metal','6a5a50',seg=8,c=(.5,0,2.36)); m.lathe([(0,0),(.22,0),(.2,.07)],'metal','6a5a50',seg=8,c=(.5,0,1.95)); return m
@model
def sign(): m=M(); m.tube([(0,0,-.2),(.03,0,1.5)],.07,'wood','a8703f'); m.box((.1,-.08,1.2),(1.25,.1,.5),'wood','e0a868',b=.04,R=rot(0,-.05)); return m
@model
def stall():
    m=M(); 
    for x in(-1.4,1.4):
        for y in(-.6,.6): m.tube([(x,y,-.1),(x,y,2.4+.25*(y>0))],.07,'wood','b87a48')
    m.box((0,-.5,.5),(2.9,.7,1.0),'wood','d89a60',b=.05); m.box((0,-.5,1.03),(3.1,.9,.1),'wood','e8b878',b=.04)
    n=8
    for i in range(n): x0,x1=-1.7+i*3.4/n,-1.7+(i+1)*3.4/n; c=['ff5a5a','fff3e0'][i%2]; y=np.array([1.0,.3,-.4,-1.1,-1.15]); z=np.array([2.75,2.72,2.6,2.35,2.1]); m.add([(x,a,b) for a,b in zip(y,z) for x in(x0,x1)],[(2*k,2*k+2,2*k+3,2*k+1) for k in range(4)],'cloth',c)
    for i,(c,x) in enumerate(zip(['ff6a4a','ffc83a','8ad04a','b07aff','ff8ac0'],np.linspace(-1.1,1.1,5))):
        for k in range(5): m.blob((x+(k%3-1)*.13,-.55+(k//3)*.14,1.16+(k==4)*.13),.09,'plain',c,sub=2)
    return m
@model
def campfire():
    m=M(); 
    for i in range(9): a=i/9*6.283; m.blob((np.cos(a)*.75,np.sin(a)*.75,.08),(.2,.17,.16),'rock','e0d8d0',sub=2,amp=.1,seed=i)
    for i in range(5): a=i/5*6.283; m.tube([(np.cos(a)*.6,np.sin(a)*.6,.05),(-np.cos(a)*.08,-np.sin(a)*.08,.62)],.075,'bark','8a6048',seg=8)
    m.blob((0,0,.06),(.45,.45,.1),'glow','ff7a2a',sub=2); return m
@model
def log(): m=M(); m.tube([(-1.1,0,.3),(0,0,.33),(1.1,0,.3)],[.33,.31,.33],'bark','c09a78',seg=14,wob=.06,cap=False); [m.lathe([(0,0),(.32,0),(.32,.02),(0,.03)],'plain','ecc890',seg=16) and m.xf(len(m.v)-1,rot(0,s*math.pi/2),(s*1.09,0,.3)) for s in(-1,1)]; return m
@model
def stump(): m=M(); trunk(m,.55,.45,.42,.02,5,roots=6,flare=1.35); m.lathe([(0,0),(.43,0),(.42,.04),(0,.05)],'plain','ecc890',seg=16,c=(0,0,.53)); return m
@model
def plank_bridge():
    m=M(); g=np.random.default_rng(3)
    for i in range(5): m.box((-.8+i*.4,0,-.08+g.normal()*.012),(.36,2.3,.14),'wood','d8a068',b=.04,R=rot(0,0,g.normal()*.03))
    for y in(-1.05,1.05): m.tube([(-1,y,-.18),(1,y,-.18)],.06,'wood','a8703f'); m.tube([(-1,y,.9),(0,y,.8),(1,y,.9)],.035,'plain','e8cf9a',seg=6); m.tube([(-1,y,-.2),(-1,y,1.0)],.06,'wood','a8703f')
    return m
@model
def lift(): 
    m=M(); m.box((0,0,-.15),(3.0,2.2,.3),'wood','e0a868',b=.08)
    for x in(-1.45,1.45): m.box((x,0,-.15),(.16,2.3,.38),'metal','ffc65a',b=.04)
    m.blob((0,-1.12,-.15),(.18,.08,.18),'crystal','6af0ff',sub=2); return m
@model
def cannon_base():
    m=M(); m.box((0,0,.35),(2.0,1.1,.4),'wood','c98a55',b=.08)
    for y in(-.68,.68):
        for x in(-.6,.6): m.lathe([(0,-.1),(.4,-.1),(.44,0),(.4,.1),(0,.1)],'wood','e0a868',seg=20); m.xf(len(m.v)-1,rot(math.pi/2),(x,y,.4)); m.lathe([(0,-.14),(.14,-.14),(.14,.14),(0,.14)],'metal','ffc65a',seg=12); m.xf(len(m.v)-1,rot(math.pi/2),(x,y,.4))
        m.box((0,y*.62,.95),(.7,.16,1.0),'wood','b87a48',b=.07)
    return m
@model
def cannon_barrel():
    m=M(); m.lathe([(0,-1.0),(.35,-.95),(.52,-.7),(.55,-.3),(.46,.5),(.42,1.3),(.56,1.4),(.6,1.6),(.55,1.75),(.4,1.75),(.38,1.2),(0,1.2)],'metal','5ac0d8',seg=26)
    for z,r in((-.55,.58),(.1,.53),(.8,.48)): m.lathe([(r-.05,z-.09),(r,z-.07),(r,z+.07),(r-.05,z+.09)],'metal','ffc65a',seg=26,cap=False)
    m.blob((0,0,-1.05),.2,'metal','ffc65a',sub=2); m.lathe([(0,1.15),(.36,1.15),(.3,1.25),(0,1.25)],'glowtint','ffffff',seg=20); m.xf(0,rot(0,math.pi/2)); return m
def drum(sym,col):
    m=M(); m.lathe([(0,0),(.62,0),(.6,.1),(.52,.5),(.6,.95),(.66,1.0),(.6,1.08),(0,1.06)],'wood',col,seg=24); m.lathe([(0,1.06),(.56,1.07),(0,1.1)],'plain','fff0d0',seg=24); m.lathe([(.60,.88),(.68,.9),(.68,1.0),(.62,1.02)],'metal','ffc65a',seg=24,cap=False); return m
@model
def totem_drum(): return drum('','e08a50')
@model
def thorns():
    m=M(); g=np.random.default_rng(6)
    for i in range(7):
        y=g.normal()*.35; p=curve((g.normal()*.4,y,-.2),(g.normal()*.5,y,4.1),.55,16,i); m.tube(p,.13+.05*g.random(),'plain','7a4a8a',seg=8,grad='4a2f5a')
        for k in range(1,15): d=g.normal(size=3); d/=np.linalg.norm(d); q=p[k]; m.tube([q,q+d*.32],[.07,.004],'plain','e08ab8',seg=5)
    return m
@model
def vine():
    m=M(); z=np.linspace(0,1,14); 
    for k in(0,2.09,4.19): m.tube(np.c_[np.cos(z*6.283+k)*.16,np.sin(z*6.283+k)*.16,z],.1,'plain','5fbf4a',seg=8,grad='4fae45',cap=False)
    for i in range(3): a=i*2.2+.4; blade(m,(np.cos(a)*.2,np.sin(a)*.2,.15+i*.3),(np.cos(a),np.sin(a)*.6,.45),.75,.2,'foliage','3f9a45','a8ec70',arch=.4,seg=6,wind=.5)
    return m
@model
def sprout():
    m=M(); m.lathe([(0,0),(.6,0),(.5,.16),(.2,.26),(0,.28)],'dirt','ffffff',seg=16,wob=.08); m.tube([(0,0,.2),(.05,0,.5),(.0,0,.75)],[.06,.05,.03],'foliage','7fd85a',seg=8)
    for s in(-1,1): blade(m,(0,0,.7),(s,0,.6),.5,.15,'foliage','4fae4a','b8f57a',arch=.6,seg=6,wind=.8)
    return m
@model
def cloudplat():
    m=M(); 
    for x,y,z,r in((0,0,-.35,.62),(-.75,.1,-.35,.5),(.75,-.05,-.35,.52),(-.35,-.5,-.38,.45),(.4,-.5,-.36,.46),(-1.2,0,-.36,.34),(1.2,.05,-.36,.35),(0,.5,-.35,.5)): m.blob((x,y,z),(r*1.1,r,r*.72),'cloudmat','ffffff',sub=3,flat=-.3,grad='c0b8ff')
    return m
@model
def nut():
    m=M(); m.blob((0,0,0),(1.5,1.5,1.6),'wood','c07a3f',sub=4); m.lathe([(1.62,.5),(1.7,.62),(1.5,1.15),(1.0,1.6),(.3,1.8),(.12,1.85),(.12,2.2),(0,2.25)],'plain','8a5a35',seg=28,wob=.03)
    for r,z in((1.68,.75),(1.45,1.2),(1.0,1.55)):
        for i in range(int(r*11)): a=i/int(r*11)*6.283; m.blob((np.cos(a)*r,np.sin(a)*r,z),.13,'plain','a8764a',sub=1)
    return m
@model
def nest(): 
    m=M(); g=np.random.default_rng(2)
    for i in range(26): a=g.random()*6.28; b=a+1.6; r=.6+g.normal()*.05; z=.12+g.random()*.22; m.tube([(np.cos(a)*r,np.sin(a)*r,z),(np.cos((a+b)/2)*r*1.12,np.sin((a+b)/2)*r*1.12,z+.05),(np.cos(b)*r,np.sin(b)*r,z)],.045,'wood','c99a60',seg=5)
    return m
@model
def checkpoint():
    m=M(); m.lathe([(0,-.1),(.55,-.1),(.5,.15),(.3,.25),(0,.25)],'bricks','f0e8dc',seg=18); m.tube([(0,0,.2),(0,0,2.5)],[.07,.05],'wood','d89a60'); m.blob((0,0,2.58),.12,'metal','ffd23f',sub=2); return m
@model
def flag():
    x=np.linspace(0,1.1,9); z=np.array([0,.35,.7]); v=[(a,0,b*(1-.35*a/1.1)+.12*a) for b in z for a in x]; f=[(r*9+i,r*9+i+1,r*9+i+10,r*9+i+9) for r in range(2) for i in range(8)]; return M().add(v,f,'flag','ffffff',uv=[(a/1.1,b/.7) for b in z for a in x],wind=np.tile(x/1.1,3))
@model
def portal_ring():
    m=M(); 
    for i in range(14): a=i/14*6.283; m.box((np.cos(a)*2.05,0,np.sin(a)*2.05),(.62,.8,.98),'bricks','f0e6ff',b=.09,R=rot(0,-a),amp=.02,seed=i)
    for i in range(7): a=i/7*6.283+.4; m.blob((np.cos(a)*2.05,-.42,np.sin(a)*2.05),(.15,.07,.15),'glowtint','ffffff',sub=2)
    return m
@model
def feather_bird():
    m=M(); m.blob((0,0,0),(.16,.09,.1),'plain','ffffff',sub=2); m.blob((.15,0,.07),.075,'plain','ffffff',sub=2); m.tube([(.21,0,.07),(.29,0,.05)],[.025,.004],'plain','ffa53a',seg=6)
    for s in(-1,1): m.add([(.08,s*.06,.03),(-.1,s*.06,.03),(-.12,s*.42,.05),(.0,s*.46,.05)],[(0,1,2,3)],'wing','ffffff',wind=np.array([0,0,1,1.]))
    m.add([(-.13,-.05,.02),(-.13,.05,.02),(-.33,.07,.04),(-.33,-.07,.04)],[(0,1,2,3)],'plain','e0e0f0'); return m
@model
def butterfly():
    m=M(); m.tube([(-.08,0,0),(.08,0,.01)],[.012,.016],'plain','4a3a4a',seg=6)
    for s in(-1,1):
        for x,l,w in((.06,.2,.1),(-.05,.15,.08)): a=np.linspace(0,6.283,10,endpoint=False); v=[(x+np.cos(t)*w,s*(.01+l/2+np.sin(t)*l/2),0) for t in a]; m.add(v,[tuple(range(10))],'wing','ffffff',wind=np.array([abs(p[1])*4 for p in v]))
    return m
@model
def fish():
    m=M(); m.blob((0,0,0),(.28,.09,.15),'plain','ff9a3a',sub=3,grad='ffe0a0'); m.add([(-.22,0,0),(-.45,0,.16),(-.38,0,0),(-.45,0,-.16)],[(0,1,2,3)],'wing','ff6a3a',wind=np.array([0,1,.7,1.])); m.add([(.08,0,.13),(-.12,0,.13),(-.16,0,.26)],[(0,1,2)],'plain','ff6a3a')
    for s in(-1,1): m.blob((.18,s*.07,.04),.028,'plain','202030',sub=1)
    return m
@model
def shard():
    m=crystals(['8affff','c0a0ff','ffffff'],8,1,1.1); return m
SCAN={'rock_a','rock_b','rock_c','stump','fern','flower_yellow','flower_pink','flower_blue','mondfels'}   # kommen aus make_scans.py
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); ICO=ico(); os.makedirs(OUT,exist_ok=True); names=sys.argv[1:] or [n for n in L if n not in SCAN]; tot=0
    import io,contextlib
    for n in names:
        try:
            with contextlib.redirect_stdout(io.StringIO()): t=L[n]().export(n)
            print(n,t,end='  '); tot+=t
        except Exception as e: import traceback; print('\nFEHLER',n); traceback.print_exc(limit=-2)
    print('\nDreiecke gesamt',tot)
