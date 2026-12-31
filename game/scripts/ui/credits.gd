extends Node3D
## Abspann nach dem ersten Weltenabenteuer.
const T := "Der erste Sternsplitter ist gefunden!\n\nDer Zauberwald leuchtet wieder.\nKönig Grummelpilz kichert.\nUnd das Portal schimmert schon nach Salzwasser …\n\nWohin springt ihr als Nächstes?\n\n\nDIE WELTENSPRINGER\nDas Geheimnis des Zauberwaldes\n\nHelden: Mika und Luma\nWeisheit: Professor Eulalius\nMode: Händler Nussbaum\nGarten: Igelina Blütenstich\nMusik: Quakmeister Willi (alle Lieder: Quak)\nGähnen: die Schnarchschnecke\n\nSchrift: Fredoka (SIL Open Font License)\nGemacht mit der Godot Engine\n\n\nDanke, dass ihr zusammen gespielt habt!"
var l: Label
func _ready():
	var v := Vista.new(); v.preset = "zauber"; add_child(v); Snd.music("village"); var c := CanvasLayer.new(); add_child(c); var r := Control.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.theme = Ui.theme(); c.add_child(r); r.add_to_group("modal")
	l = Ui.label(T, 46, Color.WHITE, 16, Color("3a2a78")); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.position = Vector2(60, 1080); l.size.x = 1100; r.add_child(l); var b := Ui.button("Zum Hauptmenü", func(): Game.change("res://scenes/main_menu.tscn"), 400); b.position = Vector2(1460, 950); r.add_child(b); b.grab_focus()
func _process(d): l.position.y = maxf(l.position.y - d * 62, 1000 - l.size.y)
