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

Die drei Kapitel wurden mit `scenes/level_builder.tscn` erzeugt. **Achtung:** Ein erneuter Lauf überschreibt Handänderungen an `levels/`.

## Neue Welt
Neue Mood-Voreinstellung, Baumarten/Farben am `Backdrop`, Musikstück in `audio/music`, Kreaturenbilder in `art/sprites`, Karten in `Game.CARDS`. Eine neue Welt braucht zusätzlich ihre eigene Bewegungsmechanik in `player.gd`.
