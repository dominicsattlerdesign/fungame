#!/usr/bin/env python3
"""Baut aus art_src/kostueme_bogen.png (15 gemalte Köpfe mit Kopfbedeckung) fertige Kostümköpfe:
je Kostüm ein Atlas mit fünf Gesichtsausdrücken -> game/art/sprites/kopf_<id>.png + kopf.json"""
import json, sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from scipy.optimize import minimize
ID = ['m1', 'm3', 'm4', 'm5', 'm6', 'm7', 'm8', 'm9', 'l3', 'l4', 'l5', 'l6', 'l7', 'l8', 'l9']
SP = 'game/art/sprites/'; B = Image.open('art_src/kostueme_bogen.png').convert('RGB'); W, H = B.size; cw, ch = W / 5, H / 3
K = 0.8                                      # Zielauflösung gegenüber dem Kopf im Figurenatlas
L, T, R_, U = 270, 560, 330, 50              # Leinwand um den Halspunkt (in Kopfpixeln): links, oben, rechts, unten
# Gesichtsfläche relativ zum Halspunkt
POLY = {0: [(-38, -218), (20, -250), (80, -232), (135, -262), (160, -215), (166, -120), (150, -55), (110, -18), (60, -12), (10, -32), (-30, -62), (-62, -95), (-70, -140), (-58, -190)],
        1: [(-45, -152), (-10, -176), (40, -160), (75, -165), (92, -120), (88, -50), (50, -2), (15, 4), (-30, -14), (-70, -42), (-90, -80), (-80, -120)]}
info = {h: json.load(open(SP + 'hero%d.json' % h)) for h in (0, 1)}; atlas = {h: Image.open(SP + 'hero%d.png' % h).convert('RGBA') for h in (0, 1)}
def kopf(h, e):   # Originalkopf auf Leinwand, Maßstab 1, Halspunkt bei (L,T)
    d = info[h]['parts']['head%d' % e]; r = d['r']; c = Image.new('RGBA', (L + R_, T + U)); c.paste(atlas[h].crop((r[0], r[1], r[0] + r[2], r[1] + r[3])), (round(L - d['p'][0]), round(T - d['p'][1]))); return np.asarray(c).astype(float)
def polymaske(h):
    from PIL import ImageDraw
    m = Image.new('L', (L + R_, T + U)); ImageDraw.Draw(m).polygon([(L + x, T + y) for x, y in POLY[h]], fill=255); return np.asarray(m) > 0
def warp(img, s, dx, dy, x0=0., y0=0., order=1):   # Leinwand <- Bogen
    yy, xx = np.mgrid[0:T + U, 0:L + R_].astype(float); X = (xx - L) * s + dx; Y = (yy - T) * s + dy
    return np.stack([ndi.map_coordinates(img[..., c], [Y, X], order=order, mode='nearest') for c in range(img.shape[2])], -1)
def shift(a, dx, dy): return np.stack([ndi.shift(a[..., c], (dy, dx), order=1) for c in range(a.shape[2])], -1)
yy0, xx0 = np.mgrid[0:T + U, 0:L + R_]; INNEN = {0: (xx0 > L - 25) & (xx0 < L + 140) & (yy0 > T - 205) & (yy0 < T - 45), 1: (xx0 > L - 50) & (xx0 < L + 75) & (yy0 > T - 140) & (yy0 < T - 20)}   # Augen, Nase, Mund
FENSTER = {'m5': (1269, 297, 74, 73), 'm9': (905, 738, 84, 70)}; S0 = W / 2300.0; out = {}
K0 = {0: 0.7913669, 1: 0.8303571}; X0 = {0: 65, 1: 44}; Y0 = {0: 177, 1: 222}
for n, cid in enumerate(ID):
    h = 0 if cid[0] == 'm' else 1; cx, cy = n % 5, n // 5; d0 = info[h]['parts']['head0']
    a = np.asarray(B.crop((int(cx * cw), int(cy * ch), int((cx + 1) * cw), int((cy + 1) * ch)))).astype(float)
    # Hintergrund vom Rand her entfernen, nur das größte Stück behalten
    bg = np.median(np.concatenate([a[:6].reshape(-1, 3), a[-6:].reshape(-1, 3)]), 0); near = np.abs(a - bg).max(-1) < {'m8': 15, 'm9': 24}.get(cid, 36); lab, k = ndi.label(near); rand = set(lab[0]) | set(lab[-1]) | set(lab[:, 0]) | set(lab[:, -1]); rand.discard(0)
    if cid == 'l9': rand |= {i for i in range(1, k + 1) if (lab == i).sum() > 40 and np.nonzero(lab == i)[0].mean() < ch * .55}   # Durchblick im Planetenring
    fg = ~np.isin(lab, list(rand)); fg = ndi.binary_opening(fg, iterations=1); lab, k = ndi.label(fg); gr = ndi.sum(fg, lab, range(1, k + 1)); fg = lab == 1 + int(np.argmax(gr)); fg = ndi.gaussian_filter(ndi.binary_erosion(fg, iterations=1).astype(float), 1.1) > 0.5
    # Farben über den Rand hinausziehen, damit beim Skalieren kein grauer Saum entsteht
    ix = ndi.distance_transform_edt(~ndi.binary_erosion(fg, iterations=1), return_distances=False, return_indices=True); rgb = a[ix[0], ix[1]]; rgba = np.dstack([rgb, np.clip((ndi.gaussian_filter(fg.astype(float), 0.9) - 0.5) * 1.6 + 0.5, 0, 1) * 255.0])
    # Gesicht auf den Originalkopf einpassen
    o0 = kopf(h, 0); pm = polymaske(h); g = lambda q: ndi.gaussian_filter(q, (2, 2, 0)); og = g(o0[..., :3]); sg = g(rgba[..., :3])
    s1 = K0[h] * S0; px = (X0[h] + d0['p'][0] * K0[h]) * S0; py = (Y0[h] + d0['p'][1] * K0[h]) * (H / 1728.0); ys, xs = np.nonzero(pm & INNEN[h]); ys = ys[::7]; xs = xs[::7]; ref = og[ys, xs]
    def kosten(v):
        X = (xs - L) * v[0] * s1 + px + v[1]; Y = (ys - T) * v[0] * s1 + py + v[2]
        return np.mean([np.minimum(np.abs(ndi.map_coordinates(sg[..., c], [Y, X], order=1, mode='nearest') - ref[:, c]), 90).mean() for c in range(3)])
    best = min(((kosten((z, x, y)), z, x, y) for z in ((0.74, 0.78, 0.82, 0.86, 0.9) if cid in ('m5', 'm9') else (0.9, 0.95, 1.0, 1.05)) for x in range(-25, 26, 5) for y in range(-42, 37, 6)))
    r = minimize(kosten, best[1:], method='Nelder-Mead', options={'initial_simplex': [best[1:], (best[1] + .03, *best[2:]), (best[1], best[2] + 3, best[3]), (best[1], best[2], best[3] + 3)], 'maxiter': 160}); z, x, y = r.x
    G = warp(rgba, z * s1, px + x, py + y); print(cid, 'Passung %.1f  Maßstab %.3f  Versatz %.1f %.1f' % (r.fun, z, x, y))
    # Hautfläche im neuen Kopf: nur dort kommt das Gesicht des jeweiligen Ausdrucks hinein (Helmrand und Haare bleiben frei)
    haut = np.median((G[T - 112:T - 92, L + 10:L + 50, :3] if h == 0 else G[T - 72:T - 58, L - 35:L - 5, :3]).reshape(-1, 3), 0)
    sk = (np.abs(G[..., :3] - haut).max(-1) < 92) & (G[..., 0] > G[..., 2] + 35) & pm; sk = ndi.binary_opening(sk, iterations=2); lab, k = ndi.label(sk); gr = ndi.sum(sk, lab, range(1, k + 1)); sk = lab == 1 + int(np.argmax(gr))
    sk = ndi.binary_fill_holes(ndi.binary_closing(np.pad(sk, 30), iterations=30))[30:-30, 30:-30] & pm
    if cid in FENSTER:   # Helme: nur durch die runde Öffnung
        fx, fy, rx, ry = FENSTER[cid]; Z = z * s1; ex = L + (fx - cx * cw - px - x) / Z; ey = T + (fy - cy * ch - py - y) / Z; sk = (((xx0 - ex) / (rx / Z)) ** 2 + ((yy0 - ey) / (ry / Z)) ** 2 < 1) & pm
    face = ndi.gaussian_filter(ndi.binary_erosion(sk, iterations=5).astype(float), 3.0)[..., None]
    bl = []
    for e in range(5):
        o = kopf(h, e)
        # kleine Lageunterschiede der Ausdrücke am Nasenbereich ausgleichen
        if e in (1, 2, 3):
            y0, y1, x0, x1 = (T - 150, T - 95, L + 40, L + 140) if h == 0 else (T - 100, T - 60, L - 5, L + 60); f0 = ndi.gaussian_filter(o0[..., :3], (1, 1, 0))[y0:y1, x0:x1]; f1 = ndi.gaussian_filter(o[..., :3], (1, 1, 0))
            _, sx, sy = min((np.abs(f1[y0 - j:y1 - j, x0 - i:x1 - i] - f0).mean(), i, j) for i in range(-9, 10) for j in range(-9, 10)); o = shift(o, sx, sy)
        m = face * (o[..., 3:] / 255.0) if e else face * 0.0
        c = G.copy(); c[..., :3] = c[..., :3] * (1 - m) + o[..., :3] * m; bl.append(c)
    al = np.max([b[..., 3] for b in bl], 0) > 30; yy, xx = np.nonzero(al); bx = (max(0, xx.min() - 4), max(0, yy.min() - 4), min(L + R_, xx.max() + 5), min(T + U, yy.max() + 5))
    w, hh = round((bx[2] - bx[0]) * K), round((bx[3] - bx[1]) * K); A = Image.new('RGBA', (w * 3, hh * 2))
    for e, c in enumerate(bl): A.paste(Image.fromarray(np.clip(c, 0, 255).astype(np.uint8)).crop(bx).resize((w, hh), Image.LANCZOS), (e % 3 * w, e // 3 * hh))
    A.save(SP + 'kopf_%s.png' % cid, optimize=True); out[cid] = {'w': w, 'h': hh, 'k': K, 'p': [round((L - bx[0]) * K, 1), round((T - bx[1]) * K, 1)], 'size': [w * 3, hh * 2]}
json.dump(out, open(SP + 'kopf.json', 'w'), indent=1)
