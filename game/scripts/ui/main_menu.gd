extends Node3D
## Hauptmenü mit lebendiger 3D-Kulisse.
var ui := CanvasLayer.new()
var root := Control.new()
var box := Ui.vbox(14)
var first: Button
var logo: Control
var t := 0.0
func _ready():
	Game.state = "menu"; add_child(Vista.new()); add_child(ui); root.theme = Ui.theme(); root.set_anchors_preset(Control.PRESET_FULL_RECT); ui.add_child(root); root.add_to_group("modal"); Snd.music("menu")
	logo = Control.new(); logo.position = Vector2(110, 60); root.add_child(logo); var a := Ui.label("Die", 74, Color("fff3c8"), 26, Color("3a2a78")); a.position = Vector2(30, 0); logo.add_child(a); var b := Ui.label("Weltenspringer", 128, Color("ffc83a"), 40, Color("3a2a78")); b.position = Vector2(0, 58); logo.add_child(b); var c := Ui.label("Sechs Welten, zwei Helden, ein Portal", 40, Color.WHITE, 18, Color("3a2a78")); c.position = Vector2(20, 222); logo.add_child(c); var s := Ui.tex("ui_stern", 110); s.position = Vector2(900, -6); s.size = Vector2(110, 110); s.pivot_offset = Vector2(55, 55); s.name = "St"; logo.add_child(s)
	box.position = Vector2(130, 385); root.add_child(box)
	if Game.has_save(): first = Ui.button("Spiel fortsetzen", _continue, 520); box.add_child(first)
	var n := Ui.button("Neues Abenteuer", _new, 520); box.add_child(n); if first == null: first = n
	for x in [["Charakterauswahl", func(): _win(CharSelect.new())], ["Sammelalbum", func(): _win(Album.new())], ["Einstellungen", func(): _win(Options.new())], ["Spiel verlassen", func(): Game.save(); get_tree().quit()]]: box.add_child(Ui.button(x[0], x[1], 520))
	var pads := Ui.label("", 28, Color.WHITE, 12); pads.position = Vector2(130, 1010); root.add_child(pads); var up := func(): pads.text = "Spieler 1: %s      Spieler 2: %s" % [Inp.device_name(0), Inp.device_name(1)] + ("      A: Auswählen   B: Zurück" if Inp.dev[0][0].begins_with("joy") or Inp.dev[1][0].begins_with("joy") else "")
	up.call(); Inp.devices_changed.connect(up); pads.tree_exiting.connect(func(): Inp.devices_changed.disconnect(up)); first.grab_focus()
	box.modulate.a = 0; var tw := create_tween(); tw.tween_interval(0.3); tw.tween_property(box, "modulate:a", 1.0, 0.6)
func _process(d): t += d; logo.position.y = 60 + sin(t * 1.2) * 6; logo.get_node("St").rotation = sin(t * 0.8) * 0.35
func _win(w: WindowBase): w.back = get_viewport().gui_get_focus_owner(); root.add_child(w)
func _continue():
	if Game.data.unlocked > 1: _win(Chapters.new())
	else: Game.goto_level(Game.data.level, Game.data.checkpoint)
func _new():
	if not Game.has_save() or Game.data.done.is_empty() and Game.data.checkpoint == 0: _start(); return
	var c := Confirm.new(); c.text = "Wirklich neu anfangen?\nEuer alter Spielstand wird dabei überschrieben."; c.yes = _start; _win(c)
func _start(): Game.new_game(); var w := CharSelect.new(); w.go = true; _win(w)
