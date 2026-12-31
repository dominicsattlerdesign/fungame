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
- **Welten:** `Welt` liefert Texturen, Pflanzen und Farben je Welt; `Level` hält Wasserlinie (`swim_y`), Deckenhöhe und Schwerkraft.
- **Speichern** (`user://spielstand.json`) schreibt erst in eine Nebendatei und benennt dann um.
- **Kamera** hält beide im Bild. Wer zu weit zurückbleibt, fliegt als Blase nach.

Windows-Speicherort: `%APPDATA%\Weltenspringer`.
