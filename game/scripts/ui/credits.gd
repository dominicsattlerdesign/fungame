extends Node3D
## Abspann: alle Freunde feiern am großen Weltenportal.
const T := "Alle sechs Sternsplitter leuchten!\n\nDas große Weltenportal steht wieder offen,\nund alle Welten sind miteinander verbunden.\n\nKönig Grummelpilz kichert.\nKrakovius tanzt mit Quirina.\nRexi pfeift durch die Zahnlücke.\nMeister Tickotack hat seinen Zettel gefunden.\nDie Kaiserin putzt sich die Zähne. Mit Musik!\nUnd Wischbert 3000 hat jetzt sehr, sehr viele Freunde.\n\n\nDIE WELTENSPRINGER\n\nHelden\nTheo und Ida\n\nWeisheit\nProfessor Eulalius\n\nMode\nHändler Nussbaum\n\nGarten\nIgelina Blütenstich\n\nSeefahrt\nKapitänin Schaumkrönchen\n\nWettervorhersage\nOma Brontina\n\nReitunterricht\nTrixi\n\nStrom und Antrieb\nTurbo Hamsterle\n\nBackstube\nMeister Zimtbart\n\nBlubb\nBlubb\n\nKäse\nAstromaus Selene\n\nMusik\nQuakmeister Willi (alle Lieder: Quak)\n\nGähnen\ndie Schnarchschnecke\n\n\nSchrift: Fredoka (SIL Open Font License)\nGemacht mit der Godot Engine\n\n\nDanke, dass ihr zusammen gespielt habt!\nHaltet weiter zusammen."
var l: Label
func _ready():
	var v := Vista.new(); v.preset = "zauber"; add_child(v); Snd.music("finale"); _freunde(v); var c := CanvasLayer.new(); add_child(c); var r := Control.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.theme = Ui.theme(); c.add_child(r); r.add_to_group("modal")
	l = Ui.label(T, 46, Color.WHITE, 16, Color("3a2a78")); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.position = Vector2(60, 1080); l.size.x = 1100; r.add_child(l); var b := Ui.button("Zum Hauptmenü", func(): Game.change("res://scenes/main_menu.tscn"), 400); b.position = Vector2(1460, 950); r.add_child(b); b.grab_focus()
func _process(d): l.position.y = maxf(l.position.y - d * 62, 1000 - l.size.y)

var fr: Array = []
func _freunde(v: Node3D):
	var x := 6.0
	for a in [["koenig_froh", 3.2, -3.4], ["krake_froh", 3.4, -3.8], ["eule", 1.5, 0.2], ["trex_froh", 3.8, -3.8], ["igel", 1.0, 1.4], ["frosch", 1.0, 1.0], ["trike", 2.0, -0.6], ["uhrmacher_froh", 3.2, -3.6], ["hamster", 1.1, 1.3], ["lebkuchen", 1.5, 0.4], ["kaiserin_froh", 3.4, -3.2], ["mondmaus", 1.4, 1.2], ["putzbot_froh", 2.8, -2.4], ["alien", 1.5, 0.9]]:
		var s := CreatureSprite.new(); v.add_child(s); s.setup(a[0], a[1]); s.position = Vector3(x, 0.1, a[2]); s.facing = 1.0 if x < 17 else -1.0; s.breathe = 2.2; fr.append(s); x += 1.45
var ct := 0.0
func _physics_process(d):
	ct -= d; for i in fr.size(): fr[i].position.y = 0.1 + absf(sin(Time.get_ticks_msec() * 0.004 + i * 1.3)) * 0.28
	if ct < 0: ct = 2.6; Fx.confetti(self, Vector3(randf_range(8, 24), randf_range(4, 7), 0))
