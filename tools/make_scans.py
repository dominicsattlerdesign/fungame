"""Fotogescannte CC0-Materialien und -Modelle von Poly Haven für das Spiel aufbereiten.
Aufruf: python3 tools/make_scans.py QUELLORDNER [tex] [mod]
QUELLORDNER/t/<name>.jpg, <name>_nor_gl.jpg, <name>_ao.jpg (1k)   QUELLORDNER/m/<name>/a.gltf samt Beidateien
Quelle: https://polyhaven.com (Lizenz CC0). Verwendete Namen stehen unten."""
import sys,os,glob,numpy as np
from PIL import Image
from scipy import ndimage as ni
S=sys.argv[1]; T=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../game/art/textures/'); MO=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../game/art/models/')
C=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],float)/255
L=lambda p:np.asarray(Image.open(p).convert('RGB')).astype(float)/255
def sv(a,n): Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)).save(T+n+'.png',optimize=True)
# Zieltextur: Quelle, Zielfarbe (Mittelwert), Anteil der Farbanpassung, Kontrast
TEX=dict(grass=('forrest_ground_01','6f8a3e',.75,1.05),dirt=('forest_ground_04','8a6c4c',.7,1.15),rock=('rock_face_03','96918a',.8,1.15),rock_dino=('cliff_side','a8683f',.3,1.0),rock_wolken=('marble_cliff_01','b9b2a8',.6,.95),
 riff=('coral_fort_wall_01','8f938f',.4,1.1),bark=('bark_brown_02','7a6550',.6,1.1),wood=('weathered_brown_planks','96704c',.7,1.1),bricks=('castle_wall_slates','a39e90',.5,1.05),pflaster=('cobblestone_floor_08','c2bdb4',.4,1.0),sand=('sand_01','cbb68c',.6,1.1),mond=('rock_boulder_dry','8d87a0',.9,1.0))
if 'tex' in sys.argv[2:]:
    for n,(q,ziel,k,kon) in TEX.items():
        a=L(f'{S}/t/{q}.jpg'); ao=L(f'{S}/t/{q}_ao.jpg').mean(-1) if os.path.exists(f'{S}/t/{q}_ao.jpg') else np.ones(a.shape[:2]); m=a.mean((0,1)); z=C(ziel)
        # großflächige Helligkeitsflecken abschwächen, damit sich die Kachelung nicht zeigt
        lf=ni.gaussian_filter(a.mean(-1),90,mode='wrap'); a=a*(lf.mean()/lf)[...,None]**.7
        g=(z/m)**k*(z.mean()/m.mean())**(1-k); a=((a*g-z)*kon+z)*(1-.55*(1-ao))[...,None]; a*=z.mean()/a.mean(); sv(a,n); sv(L(f'{S}/t/{q}_nor_gl.jpg'),n+'_n'); print(n,a.mean((0,1)).round(2))
# Modell: Ziel -> (Quelle, Teil des Objektnamens, Zielbreite in m, Dreiecke, Einsinken)
MOD=dict(rock_a=('rock_moss_set_01','rock03',2.3,1500,.12),rock_b=('rock_moss_set_01','rock04',2.1,1700,.12),rock_c=('rock_moss_set_01','rock05',3.5,2000,.14),mondfels=('moon_rock_01','LOD2',2.4,1500,.1),stump=('tree_stump_01','',1.9,2600,.04),
 fern=('fern_02','_02_b',1.9,2400,.02),fern_klein=('fern_02','_02_d',1.2,800,.02),blattpflanze=('calathea_orbifolia_01','_01_b',1.6,3400,.03),flower_yellow=('flower_gazania','_f_LOD0',1.0,1500,.02),flower_pink=('flower_gazania','_g_LOD0',1.0,1500,.02),flower_blue=('flower_gazania','_h_LOD0',1.0,1600,.02))
if 'mod' in sys.argv[2:]:
    import bpy; done=set()
    for n,(q,teil,breite,tri,tief) in MOD.items():
        bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f'{S}/m/{q}/a.gltf')
        o=[o for o in bpy.data.objects if o.type=='MESH' and teil in o.name][0]
        for x in list(bpy.data.objects):
            if x is not o: bpy.data.objects.remove(x)
        bpy.context.view_layer.objects.active=o; o.select_set(True); o.parent=None; bpy.ops.object.transform_apply(location=False,rotation=True,scale=True); o.location=(0,0,0)
        cnt=sum(len(p.vertices)-2 for p in o.data.polygons)
        if cnt>tri: d=o.modifiers.new('d','DECIMATE'); d.ratio=tri/cnt; bpy.ops.object.modifier_apply(modifier='d')
        v=np.array([x.co for x in o.data.vertices]); lo,hi=v.min(0),v.max(0); s=breite/max(hi[0]-lo[0],hi[1]-lo[1]); H=(hi[2]-lo[2])*s; v=(v-[(lo[0]+hi[0])/2,(lo[1]+hi[1])/2,lo[2]])*s; v[:,2]-=tief*H
        for x,c in zip(o.data.vertices,v): x.co=c
        for a in list(o.data.color_attributes): o.data.color_attributes.remove(a)
        o.name=n; o.data.name=n; mt=bpy.data.materials.new('scan_'+n if n.startswith('flower') else 'scan_'+q); o.data.materials.clear(); o.data.materials.append(mt)
        bpy.ops.export_scene.gltf(filepath=MO+n+'.glb',export_format='GLB',use_selection=True,export_yup=True,export_materials='EXPORT',export_image_format='NONE'); print('MODELL',n,sum(len(p.vertices)-2 for p in o.data.polygons),(hi-lo).round(2)*s)
        if q not in done:
            done.add(q); f=lambda k:glob.glob(f'{S}/m/{q}/textures/*_{k}_1k.*')[0]; a=L(f('diff'))
            if q=='tree_stump_01': a*=1.15
            sv(a,'scan_'+q); sv(L(f('nor_gl')),'scan_'+q+'_n')
