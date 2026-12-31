"""Große Texturen für die Grafikkarte komprimieren (S3TC, für den Export) oder unkomprimiert lassen (Entwicklung ohne Grafikkarte).
Aufruf: python3 tools/texturen_komprimieren.py an|aus   danach: godot --headless --path game --import"""
import glob,re,sys,os
from PIL import Image
an=sys.argv[1]=='an'; D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../game/art/')
for f in glob.glob(D+'textures/*.png.import'):
    if Image.open(f[:-7]).width<1024: continue
    s=open(f).read()
    for k,v in (('compress/mode','2' if an else '0'),('compress/high_quality','false'),('compress/normal_map','2'),('mipmaps/generate','true'),('detect_3d/compress_to','0')): s=re.sub(re.escape(k)+r'=\w+',f'{k}={v}',s)
    open(f,'w').write(s)
for f in glob.glob(D+'himmel/*.exr.import')+glob.glob(D+'himmel/*.hdr.import'):
    s=open(f).read(); s=re.sub(r'compress/mode=\w+',f"compress/mode=0",s); s=re.sub(r'compress/high_quality=\w+','compress/high_quality=true',s); s=re.sub(r'mipmaps/generate=\w+','mipmaps/generate=true',s); s=re.sub(r'detect_3d/compress_to=\w+','detect_3d/compress_to=0',s); open(f,'w').write(s)
