extends Node
## Lädt alle Skripte und meldet Übersetzungsfehler.
func _ready():
	var bad := walk("res://scripts") + walk("res://tests"); print("ERGEBNIS Skripte: ", "OK" if bad == 0 else "%d FEHLER" % bad); get_tree().quit(bad)
func walk(d: String) -> int:
	var n := 0
	for f in DirAccess.get_files_at(d): if f.ends_with(".gd"): var s = load(d + "/" + f); if s == null or not s.can_instantiate(): n += 1; print("KAPUTT ", f)
	for x in DirAccess.get_directories_at(d): n += walk(d + "/" + x)
	return n
