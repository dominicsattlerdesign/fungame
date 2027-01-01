# Tests

Alle Befehle im Ordner `game` ausführen. Die Tests benutzen den Spielstand des angemeldeten Nutzers: **eigenen Spielstand vorher sichern** (`%APPDATA%/Weltenspringer`).

| Test | Befehl | prüft |
|---|---|---|
| Skriptprüfung | `godot --headless res://tests/pruefe_skripte.tscn` | alle Skripte übersetzen fehlerfrei |
| Systemtest (unter 1 Minute) | `godot --headless --fixed-fps 60 res://tests/system.tscn` | Eingaben zweier Gamepads getrennt, Gamepad + Tastatur, geteilte Tastatur, Fragen und Mischung, Laden aller Kapitel, Herzen, Blase, leichter Modus, Speichern/Laden, defekter Spielstand, Vollständigkeit der Sammelobjekte, alle Sterne der Welten 2–6 und schwierige Sterne der Welt 1 erreichbar, höchstens wenige davon mit einfachem Doppelsprung, Neuladen aller Kapitel mit gelösten Rätseln. Zum Aufteilen: `-- teil=0` und `-- teil=1` gleichzeitig |
| Menütest | `godot --headless --fixed-fps 60 res://tests/menue.tscn` | alle Menüs nur mit Controller bedienbar, einzeln für Gamepad 1 und 2. **Löscht den Spielstand** |
| Spieltest-Bot | `godot --headless --fixed-fps 60 res://tests/bot.tscn -- level=0` (0 bis 12; `bis=2` endet am Kontrollpunkt 2, `easy` leichter Modus; `tausch` vertauscht die Rollen, `cp=3` startet am Kontrollpunkt) | spielt ein Kapitel nur über Spieleingaben komplett durch: alle Pflichträtsel, Quiz, Verfolgung, Boss, Portal |
| Bildschirmfotos | `godot res://tests/shots.tscn -- level=0 xs=8,47` (`x:y` für eine Höhe; `menu=strecken` alle Zusatzabschnitte, `menu=boss nur=froh` der gerettete Boss) | Ansicht einzelner Stellen, Bilder im Benutzerordner |
| Posen | `godot res://tests/puppen.tscn` | alle Animationszustände beider Figuren; mit `-- kostueme` alle 20 Kostüme |

**Durchsichtige Stellen:** `godot --path game --fixed-fps 60 res://tests/loecher.tscn -- --fenster level=0` (0–12) fährt ein Kapitel ab und meldet Lücken im Gelände; Bilder der Fundstellen liegen als `loch_*.jpg` im Speicherordner. Braucht ein Fenster, nicht `--headless`.

## Von Hand zu prüfen
- zwei echte Controller am Windows-PC (Vibration, An- und Abstecken im Spiel)
- Bildrate auf der Zielgrafikkarte (Einstellungen > Grafik)
- Klang und Lautstärke
- Spielen mit Kindern: Verständlichkeit, Schwierigkeit, Spielzeit
