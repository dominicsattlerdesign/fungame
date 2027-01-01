"""Malt die Boss-Bilder um: <name>_froh.png = nachdem ihm geholfen wurde. Krakovius lacht schon im Original, er bekommt ein trauriges Kampfbild.
Aufruf: python3 tools/make_bosse_froh.py   (Vorlagen: art_src/bosse/*.png = Originale)"""
import os, math, colorsys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as ndi
from scipy.sparse import lil_matrix, csr_matrix
from scipy.sparse.linalg import spsolve
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); SRC = ROOT + '/art_src/bosse/'; OUT = ROOT + '/game/art/sprites/'
Z = 4; rng = np.random.default_rng(5)

def lade(n): return Image.open(SRC + n + '.png').convert('RGBA')
def mask(im, polys):
    m = Image.new('L', im.size, 0); d = ImageDraw.Draw(m)
    for p in polys: d.polygon(p, fill=255) if len(p) != 4 or isinstance(p[0], tuple) else d.ellipse(p, fill=255)
    return np.array(m) > 0
def fuellen(im, polys):
    """Übermalt Flächen weich aus ihrem Rand heraus (Laplace), mit der Malstruktur der Umgebung."""
    a = np.array(im).astype(float); M = mask(im, polys); lab, k = ndi.label(M)
    for i in range(1, k + 1):
        ys, xs = np.nonzero(lab == i); idx = -np.ones(M.shape, int); idx[ys, xs] = np.arange(len(ys)); n = len(ys); r = []; c = []; v = []; b = np.zeros((n, 3))
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            j = idx[ys + dy, xs + dx]; q = j >= 0; r += list(np.nonzero(q)[0]); c += list(j[q]); v += [-1.0] * int(q.sum()); b[~q] += a[(ys + dy)[~q], (xs + dx)[~q], :3]
        A = csr_matrix((v + [4.0] * n, (r + list(range(n)), c + list(range(n)))), shape=(n, n)); f = np.stack([spsolve(A, b[:, h]) for h in range(3)], 1)
        nz = ndi.gaussian_filter(rng.normal(size=M.shape), 1.6); nz = nz / nz.std() * 2.2; a[ys, xs, :3] = np.clip(f + nz[ys, xs, None], 0, 255)
    return Image.fromarray(a.astype('uint8'), 'RGBA')
class Pinsel:
    """Zeichnet vierfach vergrößert und rechnet weich herunter."""
    def __init__(s, im): s.im = im; s.l = Image.new('RGBA', (im.width * Z, im.height * Z), (0, 0, 0, 0)); s.d = ImageDraw.Draw(s.l)
    def kurve(s, p, n=60):
        p = np.array(p, float); t = np.linspace(0, 1, n)[:, None]
        if len(p) == 3: return (1 - t) ** 2 * p[0] + 2 * t * (1 - t) * p[1] + t ** 2 * p[2]
        return (1 - t) ** 3 * p[0] + 3 * t * (1 - t) ** 2 * p[1] + 3 * t ** 2 * (1 - t) * p[2] + t ** 3 * p[3]
    def strich(s, p, w, c, spitz=0.35):
        q = s.kurve(p)
        for i, (x, y) in enumerate(q): r = w / 2 * (spitz + (1 - spitz) * math.sin(math.pi * i / (len(q) - 1)) ** 0.6); s.d.ellipse([(x - r) * Z, (y - r) * Z, (x + r) * Z, (y + r) * Z], fill=c)
    def form(s, pts, c, rand=None, w=0):
        q = [(x * Z, y * Z) for x, y in pts]; s.d.polygon(q, fill=c)
        if rand: s.d.line(q + q[:2], fill=rand, width=int(w * Z), joint='curve')
    def oval(s, x, y, rx, ry, c, rand=None, w=0): s.d.ellipse([(x - rx) * Z, (y - ry) * Z, (x + rx) * Z, (y + ry) * Z], fill=c, outline=rand, width=int(w * Z))
    def maskiert(s, innen, malen):
        """malen(p) nur innerhalb der Form innen"""
        m = Image.new('L', s.l.size, 0); ImageDraw.Draw(m).polygon([(x * Z, y * Z) for x, y in innen], fill=255); p = Pinsel(s.im); malen(p); s.l.paste(p.l, (0, 0), Image.fromarray(np.minimum(np.array(m), np.array(p.l)[..., 3]))); s.d = ImageDraw.Draw(s.l)
    def fertig(s, weich=0.0, nur_figur=False):
        l = s.l.resize(s.im.size, Image.LANCZOS)
        if weich: l = l.filter(ImageFilter.GaussianBlur(weich))
        if nur_figur: a = np.array(l); a[..., 3] = np.minimum(a[..., 3], np.array(s.im)[..., 3]); l = Image.fromarray(a)
        return Image.alpha_composite(s.im, l)
def wangen(im, orte, c=(255, 90, 100, 105)):
    p = Pinsel(im)
    for x, y, r in orte: p.oval(x, y, r, r * 0.72, c)
    return p.fertig(r * 0.28, True)
def farbe(im, von, bis, dreh, satt=1.0, hell=1.0, box=None):
    """Dreht Farbtöne zwischen von und bis (Grad)"""
    a = np.array(im); h = np.array(im.convert('RGB').convert('HSV')).astype(float); g = h[..., 0] / 255 * 360; m = ((g >= von) & (g <= bis) & (h[..., 1] > 50)).astype(float)
    if box: b = np.zeros_like(m); b[box[1]:box[3], box[0]:box[2]] = 1; m *= b
    m = ndi.gaussian_filter(m, 0.8)[..., None]; h[..., 0] = ((g + dreh) % 360) / 360 * 255; h[..., 1] = np.clip(h[..., 1] * satt, 0, 255); h[..., 2] = np.clip(h[..., 2] * hell, 0, 255)
    n = np.array(Image.fromarray(h.astype('uint8'), 'HSV').convert('RGB')); a[..., :3] = (a[..., :3] * (1 - m) + n * m).astype('uint8'); return Image.fromarray(a)
def blume(p, x, y, r, c, mitte=(255, 214, 80, 255), rand=(90, 40, 50, 255)):
    for q in range(2):
        for i in range(5): w = i * 2 * math.pi / 5 - 1.57; e = r * (0.56 if q == 0 else 0.5); p.oval(x + math.cos(w) * r * 0.55, y + math.sin(w) * r * 0.55, e, e, rand if q == 0 else c)
    p.oval(x, y, r * 0.36, r * 0.36, rand); p.oval(x, y, r * 0.28, r * 0.28, mitte); p.oval(x - r * 0.45, y - r * 0.6, r * 0.13, r * 0.1, (255, 255, 255, 150))
def herz(p, x, y, r, c, rand=(110, 20, 50, 255)):
    t = np.linspace(0, 2 * math.pi, 50)
    for k, q in ((1.16, rand), (1.0, c)): p.form([(x + 16 * math.sin(a) ** 3 * r / 16 * k, y - (13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)) * r / 16 * k) for a in t], q)
    p.oval(x - r * 0.42, y - r * 0.38, r * 0.2, r * 0.14, (255, 255, 255, 170))
def mund(p, links, rechts, tief, oben, ink, w=4, zunge=True, zaehne=True, luecke=None):
    """Offener lachender Mund: Winkel links/rechts, Tiefe, Durchhang der Oberlippe"""
    mx = (links[0] + rechts[0]) / 2; my = (links[1] + rechts[1]) / 2; br = rechts[0] - links[0]
    o = list(p.kurve([links, (mx, my + oben), rechts])); u = list(p.kurve([rechts, (rechts[0] - br * 0.06, my + tief * 1.25), (links[0] + br * 0.16, my + tief * 1.35), links])); f = o + u; p.form(f, (110, 22, 34, 255))
    def innen(q):
        if zunge: q.oval(mx + br * 0.02, my + tief * 1.02, br * 0.3, tief * 0.42, (236, 98, 106, 255)); q.strich([(mx, my + tief * 0.72), (mx + 1, my + tief * 0.85), (mx, my + tief)], 2, (190, 60, 75, 255))
        if zaehne:
            z = [(x, y) for x, y in o]; q.form(z + [(x, y + tief * 0.24 * math.sin(math.pi * i / (len(z) - 1)) ** 0.5) for i, (x, y) in list(enumerate(z))[::-1]], (255, 252, 240, 255))
            if luecke: q.oval(luecke, my + oben * 0.5 + tief * 0.12, br * 0.055, tief * 0.24, (110, 22, 34, 255))
    p.maskiert(f, innen); g = f + f[:2]; p.d.line([(x * Z, y * Z) for x, y in g], fill=ink, width=int(w * Z), joint='curve')
    for e, s in ((links, -1), (rechts, 1)): p.strich([(e[0] + s * 5, e[1] - 6), (e[0] + s * 3, e[1] + 1), (e[0] - s * 3, e[1] + 4)], w, ink)
def lachauge(p, x, y, b, ink, w=7, neig=0): p.strich([(x - b, y + b * 0.42 + neig), (x, y - b * 0.95), (x + b, y + b * 0.42 - neig)], w, ink, 0.45)
def stueck(im, poly):
    m = mask(im, [poly]); a = np.array(im); a[..., 3] = np.minimum(a[..., 3], (ndi.gaussian_filter(m.astype(float), 0.8) * 255).astype('uint8')); return Image.fromarray(a)

def koenig():
    im = lade('koenig'); K = lambda x, y: (x / 1.0667, 330 + y / 1.0667); P = lambda *q: [K(x, y) for x, y in q]; ink = (62, 34, 24, 255)
    bl = P((366, 104), (384, 94), (420, 92), (484, 130), (482, 152), (430, 142), (374, 138)); br = P((508, 150), (520, 124), (560, 94), (584, 100), (584, 134), (540, 142)); brauen = [(stueck(im, bl), K(426, 120), 38, (-4, -6)), (stueck(im, br), K(548, 122), -40, (4, -6))]
    im = fuellen(im, [P((362, 100), (376, 92), (424, 91), (470, 108), (512, 112), (560, 92), (580, 96), (584, 150), (572, 172), (528, 172), (512, 150), (492, 148), (470, 174), (404, 176), (384, 146), (366, 140)), P((428, 270), (440, 232), (484, 206), (534, 210), (566, 244), (546, 266), (480, 280))])
    for s, m, w, v in brauen: im = Image.alpha_composite(im, s.rotate(w, Image.BICUBIC, center=m, translate=v))
    im = wangen(im, [(*K(392, 186), 26), (*K(560, 180), 17)]); p = Pinsel(im); lachauge(p, *K(432, 158), 25, ink, 8); lachauge(p, *K(546, 156), 18, ink, 8); mund(p, K(442, 236), K(556, 234), 46, 12, ink, 4)
    im = p.fertig(); im = farbe(im, 255, 320, 92, 1.5, 1.45)   # finsterer Umhang wird sonnig rot-gold
    a = np.array(im); h = np.array(im.convert('RGB').convert('HSV')); st = (h[..., 0] > 105) & (h[..., 0] < 150) & (h[..., 1] > 60); st[140:] = False; st = ndi.binary_dilation(ndi.binary_closing(st, iterations=5), iterations=5); st[96:] = False; a[st] = 0; im = Image.fromarray(a)
    p = Pinsel(im); blume(p, 246, 62, 40, (255, 150, 190, 255))
    for x, y, r, c in ((150, 262, 38, (255, 214, 96, 255)), (560, 232, 32, (150, 205, 255, 255)), (88, 400, 30, (255, 170, 210, 255)), (404, 210, 30, (255, 245, 235, 255)), (655, 388, 28, (255, 190, 90, 255))): blume(p, x, y, r, c, rand=(120, 30, 40, 255))
    p.fertig().save(OUT + 'koenig_froh.png')

def krake():
    im = lade('krake'); K = lambda x, y: (300 + x / 1.3913, 120 + y / 1.3913); P = lambda *q: [K(x, y) for x, y in q]; ink = (52, 26, 84, 255); froh = im
    # traurig: Mund, Brauen, Lider, Tränen, kalte Farbe
    im = fuellen(im, [P((305, 285), (330, 270), (360, 292), (440, 298), (475, 286), (486, 300), (470, 350), (410, 392), (360, 372), (326, 320)), P((166, 78), (180, 40), (226, 12), (276, 20), (280, 44), (220, 52), (186, 84)), P((480, 20), (500, 8), (552, 36), (562, 74), (540, 70), (490, 46)), P((118, 250), (200, 236), (276, 262), (284, 310), (250, 356), (160, 356), (116, 320)), P((506, 262), (560, 250), (606, 252), (600, 320), (560, 345), (508, 316))])
    p = Pinsel(im); p.strich([K(160, 62), K(214, 40), K(262, 4)], 17, ink, 0.3); p.strich([K(498, 2), K(528, 36), K(572, 54)], 15, ink, 0.3); p.strich([K(330, 352), K(396, 290), K(462, 348)], 9, ink, 0.4); p.strich([K(316, 348), K(330, 358), K(342, 350)], 5, ink); p.strich([K(452, 348), K(464, 356), K(476, 346)], 5, ink)
    for b in (((172, 118), (238, 82), (322, 148)), ((462, 140), (520, 82), (566, 126))): q = list(p.kurve([K(*b[0]), K(b[1][0], b[1][1] - 34), K(*b[2])])); p.form(q + [K(*b[2]), K(b[1][0], b[1][1] + 62), K(*b[0])], (112, 76, 168, 255)); p.strich([K(*b[0]), K(b[1][0], b[1][1] + 66), K(*b[2])], 7, ink, 0.5)
    for x, y, r in ((208, 288, 17), (200, 340, 12), (540, 284, 15)): cx, cy = K(x, y); t = np.linspace(0, 2 * math.pi, 40); [p.form([(cx + r * k * math.sin(a) * math.sin(a / 2) ** 0.9, cy - r * 1.35 * k * math.cos(a)) for a in t], c) for k, c in ((1.18, (36, 70, 150, 255)), (1.0, (120, 205, 255, 255)))]; p.oval(cx - r * 0.25, cy + r * 0.35, r * 0.18, r * 0.3, (255, 255, 255, 220))
    im = p.fertig(); im = farbe(im, 225, 345, -28, 0.85, 0.82); im.save(OUT + 'krake.png')
    # froh: Original mit Herzaugen und Rose
    im = froh; p = Pinsel(im); herz(p, *K(286, 212), 27, (255, 70, 120, 255)); herz(p, *K(511, 207), 24, (255, 70, 120, 255)); im = p.fertig(); p = Pinsel(im)
    p.strich([(828, 372), (842, 330), (836, 262)], 9, (60, 130, 70, 255), 0.8); p.form([(842, 318), (880, 296), (892, 312), (862, 332)], (92, 180, 84, 255), (40, 90, 50, 255), 3)
    for r, c in ((36, (120, 16, 44, 255)), (32, (236, 48, 84, 255))): p.oval(834, 246, r, r * 0.92, c)
    p.strich([(812, 240), (834, 206), (856, 240)], 5, (150, 20, 54, 255)); p.strich([(820, 256), (846, 262), (850, 236)], 5, (150, 20, 54, 255)); p.strich([(826, 246), (834, 232), (842, 246)], 5, (150, 20, 54, 255)); p.oval(820, 230, 5, 4, (255, 190, 205, 200)); p.fertig().save(OUT + 'krake_froh.png')

def trex():
    im = lade('trex'); K = lambda x, y: (300 + x / 0.8939, y / 0.8939); P = lambda *q: [K(x, y) for x, y in q]; ink = (84, 34, 14, 255)
    im = fuellen(im, [P((56, 196), (110, 150), (176, 152), (170, 190), (146, 214), (180, 216), (206, 224), (200, 246), (140, 250), (126, 300), (70, 296), (56, 240)), P((120, 380), (160, 372), (196, 338), (250, 346), (276, 342), (284, 400), (250, 440), (190, 440), (150, 420), (118, 404)), P((258, 226), (292, 230), (312, 262), (306, 284), (286, 276), (262, 248)), P((136, 128), (170, 112), (240, 112), (290, 140), (268, 172), (214, 190), (164, 172)), P((346, 92), (368, 72), (402, 62), (420, 74), (410, 92), (374, 104)), P((126, 340), (132, 290), (170, 254), (224, 250), (270, 274), (304, 318), (296, 350), (250, 334), (200, 346), (150, 366), (132, 362))])
    im = fuellen(im, [[(430, 96), (452, 78), (500, 62), (566, 68), (632, 112), (640, 142), (600, 138), (548, 116), (486, 110), (440, 122)], [(578, 258), (604, 258), (604, 282), (578, 282)], [(616, 314), (646, 318), (640, 346), (618, 342)], [(458, 460), (494, 460), (494, 488), (458, 488)], [(350, 262), (440, 236), (470, 250), (440, 268), (420, 330), (360, 330)]])
    im = wangen(im, [(*K(118, 232), 52)], (255, 70, 60, 110)); p = Pinsel(im); x, y = K(214, 138)
    for (x, y), r in ((K(212, 140), 46), (K(384, 84), 27)):
        p.oval(x, y, r * 1.0, r * 1.12, ink); p.oval(x, y, r * 0.9, r * 1.02, (255, 255, 252, 255)); p.oval(x + r * 0.16, y + r * 0.06, r * 0.66, r * 0.8, (74, 36, 20, 255)); p.oval(x + r * 0.18, y + r * 0.24, r * 0.5, r * 0.52, (150, 84, 34, 255)); p.oval(x + r * 0.16, y + r * 0.04, r * 0.38, r * 0.48, (30, 14, 10, 255)); p.oval(x + r * 0.36, y - r * 0.3, r * 0.24, r * 0.28, (255, 255, 255, 255)); p.oval(x - r * 0.1, y + r * 0.42, r * 0.11, r * 0.11, (255, 255, 255, 220))
    # breites Lachen mit Zahnlücke
    o = list(p.kurve([K(126, 250), K(168, 306), K(250, 332), K(322, 346)])); u = list(p.kurve([K(322, 346), K(300, 402), K(170, 410), K(126, 250)])); f = o + u; p.form(f, (112, 24, 32, 255))
    def innen(q):
        q.oval(*K(232, 392), 74, 34, (236, 100, 104, 255))
        for i in (8, 17, 36, 45): a, b = o[i], o[min(i + 9, 59)]; q.form([a, ((a[0] + b[0]) / 2 - 3, (a[1] + b[1]) / 2 + 32), b], (255, 250, 232, 255), ink, 2)
    p.maskiert(f, innen); p.d.line([(a * Z, b * Z) for a, b in f + f[:2]], fill=ink, width=5 * Z, joint='curve'); p.strich([K(112, 258), K(124, 240), K(142, 242)], 7, ink)
    p.strich([K(160, 78), K(206, 56), K(254, 78)], 9, ink, 0.3); p.fertig().save(OUT + 'trex_froh.png')

def uhrmacher():
    im = lade('uhrmacher'); K = lambda x, y: (200 + x / 1.5238, y / 1.5238); P = lambda *q: [K(x, y) for x, y in q]; ink = (66, 36, 26, 255)
    im = fuellen(im, [P((312, 268), (334, 260), (368, 264), (376, 288), (362, 314), (330, 316), (314, 300)), P((442, 250), (462, 242), (478, 250), (482, 270), (470, 284), (446, 272))]); im = wangen(im, [(*K(300, 346), 21), (*K(500, 322), 12)])
    p = Pinsel(im); lachauge(p, *K(342, 288), 14, ink, 6, 1); lachauge(p, *K(461, 266), 8, ink, 5); mund(p, K(396, 384), K(474, 380), 30, 8, ink, 3, zaehne=False)
    # lachendes Zifferblatt und ein Merkzettel gegen das Vergessen
    x, y = 664, 648; gold = (122, 82, 30, 255)
    p.oval(x, y, 72, 78, (252, 244, 222, 255)); lachauge(p, x - 27, y - 16, 15, gold, 8); lachauge(p, x + 29, y - 18, 15, gold, 8); mund(p, (x - 36, y + 12), (x + 38, y + 8), 36, 12, gold, 4)
    z = [(322, 470), (424, 452), (440, 548), (336, 566)]; p.form([(a + 5, b + 6) for a, b in z], (40, 24, 20, 120)); p.form(z, (255, 232, 96, 255), (150, 110, 30, 255), 3); im = p.fertig(); from PIL import ImageFont
    t = Image.new('RGBA', (400, 400), (0, 0, 0, 0)); d = ImageDraw.Draw(t); fo = ImageFont.truetype(ROOT + '/game/art/fonts/Fredoka-Bold.ttf', 84); d.text((200, 120), 'NICHT', fo, anchor='mm', font=fo, fill=(92, 50, 30, 255)) if False else d.text((200, 130), 'HEUTE:', font=fo, anchor='mm', fill=(92, 50, 30, 255)); d.text((200, 250), 'FROH!', font=ImageFont.truetype(ROOT + '/game/art/fonts/Fredoka-Bold.ttf', 104), anchor='mm', fill=(214, 60, 70, 255))
    t = t.resize((106, 106), Image.LANCZOS).rotate(9, Image.BICUBIC); im.alpha_composite(t, (328, 456)); im.save(OUT + 'uhrmacher_froh.png')

def kaiserin():
    im = lade('kaiserin'); K = lambda x, y: (200 + x / 1.7778, 150 + y / 1.7778); P = lambda *q: [K(x, y) for x, y in q]; ink = (110, 34, 58, 255)
    im = fuellen(im, [P((246, 340), (276, 300), (318, 300), (372, 330), (398, 336), (422, 332), (476, 296), (494, 300), (524, 334), (512, 386), (446, 408), (420, 384), (398, 384), (372, 410), (304, 412), (252, 386)), P((354, 490), (366, 460), (410, 438), (446, 446), (466, 478), (446, 482), (376, 494))])
    im = wangen(im, [(*K(292, 438), 23), (*K(506, 420), 14)], (255, 80, 110, 115)); p = Pinsel(im); lachauge(p, *K(326, 376), 23, ink, 7); lachauge(p, *K(466, 372), 18, ink, 7); p.strich([K(284, 324), K(320, 290), K(362, 312)], 5, (196, 84, 130, 255)); p.strich([K(434, 310), K(466, 288), K(494, 314)], 5, (196, 84, 130, 255))
    for a, b in (((280, 384), (266, 378)), ((284, 374), (272, 364)), ((506, 376), (518, 368))): p.strich([K(*a), K((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), K(*b)], 4, ink)
    mund(p, K(346, 438), K(470, 432), 42, 12, ink, 4); im = p.fertig(); q = Pinsel(im); x, y = K(440, 462)
    for r, w in ((11, 0), (11, 90)): q.strich([(x - r * math.cos(math.radians(w)), y - r * math.sin(math.radians(w))), (x, y), (x + r * math.cos(math.radians(w)), y + r * math.sin(math.radians(w)))], 5, (255, 255, 255, 255), 0.1)
    im = q.fertig()
    # Lutscher weg, Zahnbürste her
    a = np.array(im); yy, xx = np.mgrid[0:im.height, 0:im.width]; weg = ((xx - 722) ** 2 + (yy - 457) ** 2 < 78 ** 2) | ((xx > 690) & (yy > 470) & (yy < 600) & (xx > 700)); weg |= (xx > 690) & (yy > 560) & (yy < 625); a[weg] = 0; im = Image.fromarray(a); p = Pinsel(im); ob = (24, 96, 110, 255); tk = (64, 206, 214, 255)
    ax, ay, bx, by = 676, 560, 738, 300; L = math.hypot(bx - ax, by - ay); ux, uy = (bx - ax) / L, (by - ay) / L; nx, ny = -uy, ux
    def R(s0, s1, n0, n1): return [(ax + ux * s + nx * n, ay + uy * s + ny * n) for s, n in ((s0, n0), (s1, n0), (s1, n1), (s0, n1))]
    p.form(R(-6, L + 6, -13, 13), ob); p.form(R(-2, L + 2, -9, 9), tk); p.form(R(L * 0.1, L * 0.55, -6, -2), (190, 250, 250, 255)); p.form(R(L * 0.64, L * 1.01, -48, -9), ob); [p.form(R(L * 0.66 + i * 15, L * 0.66 + i * 15 + 12, -44, -12), (255, 255, 255, 255) if i % 2 == 0 else (150, 220, 255, 255)) for i in range(6)]
    for i, (s, n, r) in enumerate(((0.7, -52, 17), (0.82, -60, 21), (0.95, -54, 18), (0.76, -66, 12), (0.9, -74, 13))): X, Y = ax + ux * L * s + nx * n, ay + uy * L * s + ny * n; p.oval(X, Y, r + 2, r + 2, (130, 190, 220, 255)); p.oval(X, Y, r, r, (245, 252, 255, 255)); p.oval(X - r * 0.3, Y - r * 0.35, r * 0.25, r * 0.2, (255, 255, 255, 255))
    im = p.fertig(); h = lade('kaiserin').crop((640, 545, 700, 625)); im.alpha_composite(h, (640, 545)); im.save(OUT + 'kaiserin_froh.png')

def putzbot():
    im = lade('putzbot'); K = lambda x, y: (380 + x / 1.4545, 240 + y / 1.4545); P = lambda *q: [K(x, y) for x, y in q]
    im = fuellen(im, [P((128, 200), (166, 176), (240, 176), (292, 178), (292, 260), (270, 330), (210, 340), (160, 320), (140, 268)), P((396, 176), (424, 168), (470, 184), (516, 214), (512, 260), (498, 310), (450, 318), (404, 280)), P((258, 356), (290, 316), (350, 296), (404, 306), (440, 350), (420, 366), (350, 346), (292, 374))])
    a = np.array(im).astype(float); h = np.array(im.convert('RGB').convert('HSV')); s = (h[..., 0] > 138) & (h[..., 0] < 165) & (h[..., 1] > 150); s[:280] = False; s = ndi.gaussian_filter(ndi.binary_closing(s, iterations=3).astype(float), 1.0)[..., None]; a[..., :3] = a[..., :3] * (1 - s) + np.clip(a[..., :3] * np.array([0.9, 1.3, 1.12]) + np.array([10, 42, 20]), 0, 255) * s; im = Image.fromarray(a.astype('uint8'))
    glut = Pinsel(im); w = (210, 255, 255, 130)
    def gesicht(p, c, d): lachauge(p, *K(228, 262), 36, c, 15 + d); lachauge(p, *K(446, 250), 32, c, 15 + d); p.strich([K(262, 316), K(344, 420), K(424, 306)], 14 + d, c, 0.55)
    gesicht(glut, w, 12); im = glut.fertig(4); p = Pinsel(im); gesicht(p, (255, 255, 255, 255), 0); p.oval(*K(176, 336), 20, 12, (255, 140, 180, 190)); p.oval(*K(496, 322), 17, 11, (255, 140, 180, 190)); im = p.fertig()
    im = farbe(im, 190, 225, -25, 1.15, 1.12)
    p = Pinsel(im); a = np.array(im); alt = lade('putzbot'); ys, xs = np.nonzero(np.array(alt)[:60, :, 3] > 100); herz(p, xs.mean(), 30, 30, (255, 84, 120, 255))
    # bunte Wimpel über der Stirn
    k = p.kurve([(338, 236), (545, 268), (752, 214)], 9); p.strich([(338, 236), (545, 268), (752, 214)], 5, (90, 60, 90, 255), 1.0)
    for i in range(8): (x0, y0), (x1, y1) = k[i], k[i + 1]; p.form([(x0 + 4, y0), (x1 - 4, y1), ((x0 + x1) / 2, (y0 + y1) / 2 + 42)], [(255, 196, 64, 255), (255, 106, 130, 255), (110, 216, 120, 255), (176, 130, 255, 255)][i % 4], (80, 50, 80, 255), 2.5)
    p.fertig().save(OUT + 'putzbot_froh.png')
if __name__ == '__main__':
    import sys
    for f in (koenig, krake, trex, uhrmacher, kaiserin, putzbot):
        if len(sys.argv) < 2 or f.__name__ in sys.argv: f()
