# Architektur und Projektstruktur

```
game/                Godot-Projekt
  scripts/core/      Eingabe (Inp), Ton (Snd), Quiz, Spielstand (Game), Level, Spieler, Gliederpuppe, Kamera, Effekte
  scripts/world/     Gelände, Hintergrund, Licht/Wetter, Tiere und Partikel, Materialbibliothek
  scripts/entities/  alle Spielobjekte (Platte, Tor, Aufzug, Quiz, Kreaturen, König …)
  scripts/ui/        Menüs, HUD, Dialog, Album, Laden
  scripts/tools/     Level-Generatoren (Welt 1, Welten 2–6)
  levels/            Kapitel als normale, im Editor bearbeitbare Szenen
  data/fragen.json   Quizfragen
  shaders/ art/ audio/
  tests/             Spieltest-Bot, Systemtest, Bildschirmfotos
tools/               Python-Generatoren für Texturen, Modelle, Audio, Symbole, Figuren, Fragen
```

## Prinzipien
- **Flags verbinden Objekte.** Eine Platte setzt `platte1`, ein Tor wartet darauf. Neue Rätsel entstehen ohne neuen Code. Dauerhaft Gelöstes liegt im Spielstand.
- **Objekte bauen sich selbst** in `build()`; dank `@tool` sind sie im Editor sichtbar. `start()` läuft nur im Spiel.
- **Eingabe pro Spieler:** Spiellogik fragt nur `Inp.just(spieler, aktion)`. Kein Objekt kennt Geräte.
- **Figuren** sind 2D-Gliederpuppen in der 3D-Welt. Jede Animation ist eine Pose in `puppet.gd`; Übergänge werden weich überblendet.
- **Kostüme** färben die Kleidung um (`COSTUMES` in `game.gd`) und tauschen den ganzen Kopf gegen einen gemalten mit Kopfbedeckung (`kopf_<id>.png`, Maße in `kopf.json`).
- **Zusatzabschnitte:** `sammeltor()`, `zweiwege()`, `sortieren()`, `arena()`, `waage()`, `parcours()`, `riffsuche()`, `labyrinth()` im `level_builder.gd` fügen an einer flachen Stelle einen Abschnitt ein. Aufrufe in aufsteigender x-Reihenfolge; `g()`, `deck()` und `insel()` teilen sich dort selbst. `Level.strecken` beschreibt die Abschnitte für den Spieltest. Kontrollpunkt-Nummern sind Zehntel (0.5 wird 5).
- **Höhe:** `steig()` und `kletterweg()` im `level_builder.gd` setzen Kletterstrecken; alles dahinter rückt um `versatz` nach oben.
- **Quiztüren** haben eine Lesephase: Antworten zählen erst danach (`quiz_gate.gd`).
- **Welten:** `Welt` liefert Texturen, Pflanzen und Farben je Welt; `Level` hält Wasserlinie (`swim_y`), Deckenhöhe und Schwerkraft.
- **Speichern** (`user://spielstand.json`) schreibt erst in eine Nebendatei und benennt dann um.
- **Kamera** hält beide im Bild. Wer zu weit zurückbleibt, fliegt als Blase nach.
- **Licht:** `mood.gd` steuert je Stimmung Sonne, HDRI-Himmel (`HDR`), Farbkorrektur (`LOOK`, wird als 3D-Farbtabelle berechnet), Lichtnebel, Umgebungsverdeckung und Tiefenunschärfe. Die Stufe `quality` 0–2 schaltet die teuren Teile ab; bei weniger als 40 Bildern/s geht das Spiel selbst eine Stufe herunter.
- **Schattenmuster:** `laubdach.gd` hängt unsichtbare Blätter bzw. Wolken über den Weg, die nur Schatten werfen.
- **Materialien:** Normal-Maps, prozedurales Rauschen (`common.gdshaderinc`) gegen Kachelmuster, Lichtdurchleitung (`sss`) in `model.gdshader`.
- **Shader** werden in `game.gd` beim Start übersetzt. Nicht entfernen: Beim Nachladen im laufenden Bild blieb die Engine sonst gelegentlich stehen.

Windows-Speicherort: `%APPDATA%\Weltenspringer`.
