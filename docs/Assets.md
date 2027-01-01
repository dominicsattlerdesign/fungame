# Asset-Liste

Alle Inhalte sind für dieses Projekt entstanden oder frei lizenziert. Es wurden keine fremden Spielfiguren verwendet.

| Bereich | Herkunft | Quelle / Werkzeug |
|---|---|---|
| Theo und Ida (Gliedmaßen, 4 Gesichter + Blinzeln) | KI-generierter Figurenbogen (Higgsfield), danach zerlegt und mit Gelenken versehen | `art_src/theo_bogen.png`, `ida_bogen.png` → `tools/make_heroes.py` |
| 15 Kostümköpfe (Hüte, Helme, Kapuzen, je 5 Gesichter) | KI-generiert (Higgsfield), freigestellt, Gesichtsausdrücke der Originalköpfe eingepasst | `art_src/kostueme_bogen.png` → `tools/make_kostueme.py` |
| 9 Kreaturen, König Grummelpilz | KI-generiert (Higgsfield), freigestellt | `art_src/kreaturen_bogen.png`, `koenig.png` → `tools/make_creatures.py` |
| Verwandelte Bosse (`*_froh.png`), trauriger Krakovius | aus den Bossbildern selbst übermalt | `art_src/bosse/` → `tools/make_bosse_froh.py` |
| Kreaturen und Bosse der Welten 2–6 | KI-generiert (Higgsfield), freigestellt | `art_src/welten_bogen.png`, `bosse_bogen.png` → `tools/make_creatures_welten.py` |
| 3D-Modelle (Bäume, Pilze, Tore, Mechanik …) | selbst per Skript in Blender gebaut | `tools/make_models.py`, `make_models_welten.py` |
| Texturen (Gras, Fels, Rinde, Wasser …) | selbst per Skript erzeugt, soweit nicht gescannt | `tools/make_textures.py`, `make_textures_welten.py` |
| Gescannte Böden, Felsen, Rinde, Farne, Blumen, Baumstumpf | Poly Haven, CC0 (frei, auch gewerblich, ohne Namensnennung) | polyhaven.com → `tools/make_scans.py` (Quellnamen stehen im Skript) |
| Himmel (7 HDRI-Aufnahmen) | Poly Haven, CC0 | polyhaven.com → `tools/make_himmel.py` (Quellnamen stehen im Skript) |
| Symbole, Fragenbilder | selbst per Skript gezeichnet | `tools/make_icons.py`, `make_icons_welten.py` |
| App-Symbol | aus den Porträts | `tools/make_icon.py` |
| Musik und Geräusche | selbst per Skript synthetisiert | `tools/make_audio.py`, `make_audio_welten.py` |
| Fragen | selbst geschrieben | `tools/make_fragen.py` → `game/data/fragen.json` |
| Schrift Fredoka | SIL Open Font License 1.1 | `game/art/fonts/OFL.txt` |

Vor einem Verkauf die Nutzungsbedingungen des Bildgenerators für das eigene Konto prüfen.

Die Skripte brauchen Python 3 mit `numpy`, `scipy`, `pillow`, für Modelle zusätzlich `bpy`, für Ton `ffmpeg`.
Danach das Projekt einmal in Godot öffnen, damit die Dateien neu importiert werden.
