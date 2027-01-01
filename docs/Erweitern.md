# Erweitern

## Fragen
`game/data/fragen.json` ergänzen. Oder ohne Neubau des Spiels: beliebige `*.json` mit gleichem Aufbau nach `%APPDATA%\Weltenspringer\fragen\` legen.

```json
{"fragen": [{"kategorie": "Tiere", "alter": "6-8", "schwierigkeit": 1,
  "frage": "Welches Tier bellt?", "antworten": ["Hund", "Fisch", "Igel"], "richtig": 0,
  "erklaerung": "Wuff!", "tipp": "Es wedelt mit dem Schwanz.",
  "bild": "frage_dreieck", "ton": "tier_hund"}]}
```
Immer drei Antworten, `richtig` zählt ab 0. `tipp`, `bild` (aus `art/sprites`) und `ton` (aus `audio/sfx`) sind freiwillig. Fehlerhafte Einträge werden übersprungen und gemeldet.

## Level
1. Szene mit Wurzel `Level` anlegen, dazu `Mood`, `Backdrop`, `Life`, `Ground`.
2. Objekte hinzufügen und im Inspektor über Flag-Namen verbinden.
3. In `scripts/core/game.gd` unter `LEVELS` eintragen.

Welt 1 wurde mit `scenes/level_builder.tscn` erzeugt, Welt 2–6 mit `scenes/welten_builder.tscn` (einzeln: `-- nur=meer1`). **Achtung:** Ein erneuter Lauf überschreibt Handänderungen an `levels/`.

## Neue Welt
1. `scripts/world/welt.gd`: Eintrag mit Texturen, Bäumen, Kleinkram und Farben. `mood.gd`: Lichtstimmung.
2. `Game.LEVELS` und `Game.WORLDS` ergänzen, Farbe und Bild in `ui/chapters.gd`, Schlusstext in `ui/hud.gd` (`SPL`), Umgebungsgeräusch in `level.gd` (`_umgebung`).
3. Boss: Eintrag in `BossWelt.D` (Dialoge, Tipps, Belohnungen) und seine Angriffe in `_attack()`. Dazu ein Bild `<name>_froh.png` für die Zeit nach der Rettung.
4. Karten, Kostüme, Erfolge in `game.gd`; Bild `art/sprites/<name>.png`.

## Vor dem Export
1. `python3 tools/texturen_komprimieren.py an`, dann `godot --headless --path game --import`: große Texturen werden für die Grafikkarte komprimiert (weniger Grafikspeicher).
2. Exportieren.
3. Mit `aus` und erneutem Import zurück. Im Repository liegt der Stand `aus`. Nicht auf BC7 („high quality") umstellen: Ohne Grafikkarte lässt sich der Export dann nicht prüfen.

## Gefahrenstrecken und feste Plattformen
- `sturm(x, y, länge, "regen"|"roll", modell, ruf)`: Dinge fallen auf rote Kreise oder rollen den Kindern entgegen. Weglaufen vor etwas gibt es im Spiel nicht mehr.
- `stoppen(x, y, checkpoint, modell, "nuss"|"kugel", titel, bild)`: Ein Riesending wird gemeinsam aufgehalten. Ida vereist es, Theo schlägt Risse hinein (4 Runden, leicht 3). Wie jeder Abschnitt **vor** dem Gelände aufrufen, das es teilt.
- Plattformen sind von allen Seiten fest (Metadatum `fest` = Breite, Dicke). Nur Idas Wolken und die Seerosen im Quizteich lassen sich von unten durchspringen. Zwischen zwei übereinanderliegenden Vorsprüngen braucht es seitlich mindestens 1,4 m Platz zum Hochspringen.
- Fotos und Prüfung aller Quizkarten: `tests/shots.tscn -- --fenster level=7 menu=fragen`.
