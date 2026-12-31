class_name Ui
## Gemeinsamer Stil für alle Oberflächen: Schrift, Farben, Knöpfe, Tafeln.
const INK := Color("2a1f4a")
const CREAM := Color("fff6e2")
const GOLD := Color("ffc83a")
static var _th: Theme
static func bold() -> Font: return load("res://art/fonts/Fredoka-Bold.ttf")
static func medium() -> Font: return load("res://art/fonts/Fredoka-Medium.ttf")
static func box(c: Color, r := 26, border := 6, bc := INK, shadow := 8, m := 18) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_border_width_all(border); s.border_color = bc; s.shadow_color = Color(0.1, 0.06, 0.2, 0.35); s.shadow_size = shadow; s.shadow_offset = Vector2(0, shadow * 0.6); s.set_content_margin_all(m); s.anti_aliasing_size = 1.2; return s
static func theme() -> Theme:
	if _th: return _th
	var t := Theme.new(); t.default_font = medium(); t.default_font_size = 34; t.set_color("font_color", "Label", INK)
	for st in [["normal", CREAM], ["hover", Color("ffe9a8")], ["pressed", Color("ffc83a")], ["disabled", Color("c9c2d4")]]: var b := box(st[1], 30, 6, INK, 6, 14); b.content_margin_left = 34; b.content_margin_right = 34; t.set_stylebox(st[0], "Button", b)
	var f := box(Color(0, 0, 0, 0), 34, 9, Color("ff8a2a"), 0, 0); f.draw_center = false; f.set_expand_margin_all(7); t.set_stylebox("focus", "Button", f); t.set_font("font", "Button", bold()); t.set_font_size("font_size", "Button", 38)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]: t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", Color("8a8298")); t.set_stylebox("panel", "PanelContainer", box(CREAM, 38, 7, INK, 14, 34))
	var sl := box(Color("cdbfe6"), 12, 4, INK, 0, 9); t.set_stylebox("slider", "HSlider", sl); t.set_stylebox("grabber_area", "HSlider", box(GOLD, 12, 4, INK, 0, 9)); t.set_stylebox("grabber_area_highlight", "HSlider", box(Color("ff8a2a"), 12, 4, INK, 0, 9)); t.set_stylebox("focus", "HSlider", f)
	_th = t; return t
static func label(t: String, size := 34, col := INK, outline := 0, ocol := INK) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", bold() if size >= 36 or outline > 0 else medium()); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", col)
	if outline > 0: l.add_theme_constant_override("outline_size", outline); l.add_theme_color_override("font_outline_color", ocol)
	return l
static func tex(n: String, size := 64.0) -> TextureRect: var r := TextureRect.new(); r.texture = load("res://art/sprites/%s.png" % n); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; r.custom_minimum_size = Vector2(size, size); return r
static func button(t: String, cb: Callable, w := 0.0) -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size = Vector2(w, 82); b.pressed.connect(func(): Snd.sfx("ui_ok"); cb.call()); b.focus_entered.connect(func(): Snd.sfx("ui_move", -8); b.pivot_offset = b.size / 2; b.create_tween().tween_property(b, "scale", Vector2(1.05, 1.05), 0.1)); b.focus_exited.connect(func(): b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.1)); b.mouse_entered.connect(b.grab_focus); return b
static func vbox(sep := 18) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
static func hbox(sep := 18) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
static func panel(c := CREAM, r := 38, m := 34) -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", box(c, r, 7, INK, 12, m)); return p
static func center(p: Control, dim := 0.55) -> Control:
	var root := Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.theme = theme(); var bg := ColorRect.new(); bg.color = Color(0.10, 0.07, 0.24, dim); bg.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(bg); var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(cc); cc.add_child(p); return root
static func pop(c: Control): c.pivot_offset = c.size / 2; c.scale = Vector2(0.7, 0.7); var t := c.create_tween(); t.tween_property(c, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
static func portrait(n: String, size := 150.0) -> TextureRect: return tex("portrait%s" % n.right(1) if n.begins_with("hero") else n, size)
