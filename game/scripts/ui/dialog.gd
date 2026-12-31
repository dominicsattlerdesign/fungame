class_name Dialog extends CanvasLayer
## Sprechblasen-Dialog mit Portraet, Schreibmaschineneffekt und optionalem Vorlesen.
var active := false
var root := Control.new()
var panel: PanelContainer
var name_l: Label
var text_l: Label
var pic: Control
var picbox := CenterContainer.new()
var hint_l: Label
var skip_t := 0.0
func _ready():
	layer = 20; root.theme = Ui.theme(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.visible = false; root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	panel = Ui.panel(Ui.CREAM, 44, 30); panel.position = Vector2(310, 770); panel.size = Vector2(1300, 250); root.add_child(panel); var h := Ui.hbox(30); panel.add_child(h); picbox.custom_minimum_size = Vector2(200, 190); h.add_child(picbox); var v := Ui.vbox(6); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v)
	name_l = Ui.label("", 40, Color("c4502a")); v.add_child(name_l); text_l = Ui.label("", 37); text_l.add_theme_font_override("font", Ui.medium()); text_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; text_l.custom_minimum_size = Vector2(980, 110); text_l.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(text_l)
	hint_l = Ui.label("", 26, Color("7a6aa0")); hint_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; v.add_child(hint_l)
func press() -> bool:
	for p in 2: if Inp.just(p, "jump") or Inp.just(p, "interact"): return true
	return false
func run(lines: Array):
	while active: await get_tree().process_frame
	active = true; Level.me.cut = true; root.visible = true
	for p in Level.me.players: p.velocity.x = 0
	for i in lines.size():
		var l: Array = lines[i]; name_l.text = l[1]; text_l.text = l[2]; text_l.visible_characters = 0; hint_l.text = "[%s]  weiter" % Inp.glyph(0, "jump"); hint_l.modulate.a = 0
		for c in picbox.get_children(): c.queue_free()
		picbox.add_child(Ui.portrait(l[0], 190)); Ui.pop(panel); Snd.sfx(l[3] if l.size() > 3 else "talk_hero", -4); Game.speak(l[2]); await get_tree().physics_frame
		for p in Level.me.players: p.pup.state = "talk" if (l[1] == "Mika" and p.hero == 0) or (l[1] == "Luma" and p.hero == 1) else "idle"
		var k := 0.0
		while k < l[2].length():
			await get_tree().physics_frame; k += 0.85; text_l.visible_characters = int(k)
			if press() and k > 6: k = 1e6
		text_l.visible_characters = -1; hint_l.modulate.a = 1; await get_tree().physics_frame
		while not press(): await get_tree().physics_frame
		Snd.sfx("ui_ok", -6)
	root.visible = false; active = false; Level.me.cut = false; await get_tree().physics_frame
