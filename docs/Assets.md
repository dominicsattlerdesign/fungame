# Asset-Liste

Alle Inhalte sind für dieses Projekt entstanden oder frei lizenziert. Es wurden keine fremden Spielfiguren verwendet.

| Bereich | Herkunft | Quelle / Werkzeug |
|---|---|---|
| Mika und Luma (Gliedmaßen, 4 Gesichter) | KI-generierter Figurenbogen (Higgsfield), danach zerlegt und mit Gelenken versehen | `art_src/mika_bogen.png`, `luma_bogen.png` → `tools/make_heroes.py` |
| 9 Kreaturen, König Grummelpilz | KI-generiert (Higgsfield), freigestellt | `art_src/kreaturen_bogen.png`, `koenig.png` → `tools/make_creatures.py` |
| 3D-Modelle (Bäume, Pilze, Tore, Mechanik …) | selbst per Skript in Blender gebaut | `tools/make_models.py` |
| Texturen (Gras, Fels, Rinde, Wasser …) | selbst per Skript erzeugt | `tools/make_textures.py` |
| Symbole, Fragenbilder | selbst per Skript gezeichnet | `tools/make_icons.py` |
| App-Symbol | aus den Porträts | `tools/make_icon.py` |
| Musik und Geräusche | selbst per Skript synthetisiert | `tools/make_audio.py` |
| Fragen | selbst geschrieben | `tools/make_fragen.py` → `game/data/fragen.json` |
| Schrift Fredoka | SIL Open Font License 1.1 | `game/art/fonts/OFL.txt` |

Vor einem Verkauf die Nutzungsbedingungen des Bildgenerators für das eigene Konto prüfen.

Die Skripte brauchen Python 3 mit `numpy`, `scipy`, `pillow`, für Modelle zusätzlich `bpy`, für Ton `ffmpeg`.
Danach das Projekt einmal in Godot öffnen, damit die Dateien neu importiert werden.
