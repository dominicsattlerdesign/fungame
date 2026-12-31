extends Node
## Fragen-Datenbank. Erweitern: einfach data/fragen.json ergänzen – oder zusätzliche JSON-Dateien nach user://fragen/ legen.
var all: Array = []
var asked: Array = []
func _ready():
	_load("res://data/fragen.json"); DirAccess.make_dir_absolute("user://fragen")
	for f in DirAccess.get_files_at("user://fragen"): if f.ends_with(".json"): _load("user://fragen/" + f)
func _load(p: String):
	var t := FileAccess.get_file_as_string(p); var d = JSON.parse_string(t)
	if d == null or not d.has("fragen"): push_warning("Fragen-Datei fehlerhaft: " + p); return
	for q in d.fragen:
		var e := check(q)
		if e == "": all.append(q)
		else: push_warning("Frage übersprungen (%s): %s" % [e, q.get("frage", "?")])
func check(q: Dictionary) -> String:
	for k in ["kategorie", "alter", "schwierigkeit", "frage", "antworten", "richtig", "erklaerung"]: if not q.has(k): return "Feld fehlt: " + k
	if q.antworten.size() != 3: return "genau 3 Antworten nötig"
	if int(q.richtig) < 0 or int(q.richtig) > 2: return "richtig muss 0-2 sein"
	return ""
## Liefert eine Frage mit gemischten Antworten. diff: 1..3, filter: "bild", "ton" oder Kategorie
func next(diff := 1, filter := "") -> Dictionary:
	var ok := func(q, strict): return (not strict or int(q.schwierigkeit) <= diff) and (filter == "" and not q.has("ton") or filter == "bild" and q.has("bild") or filter == "ton" and q.has("ton") or q.kategorie == filter)
	var c := all.filter(func(q): return ok.call(q, true) and not asked.has(q.frage + str(q.antworten)))
	if c.is_empty(): asked.clear(); c = all.filter(func(q): return ok.call(q, true))
	if c.is_empty(): c = all.filter(func(q): return ok.call(q, false))
	if c.is_empty(): c = all
	var q: Dictionary = c.pick_random(); asked.append(q.frage + str(q.antworten)); var o := [0, 1, 2]; o.shuffle(); var r := q.duplicate(true)
	r.antworten = o.map(func(i): return q.antworten[i]); r.richtig = o.find(int(q.richtig)); return r
