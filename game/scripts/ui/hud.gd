class_name Hud extends CanvasLayer
var busy := false
var root := Control.new()
var hearts: Array = [[], []]
var cl := {}
var hint_p: PanelContainer
var hint_l: Label
var hint_t := 0.0
var toasts := Ui.vbox(10)
var qz: PanelContainer
var qz_q: Label
var qz_n: Label
var qz_bar: ProgressBar
var qz_info: Label
var qz_pic := CenterContainer.new()
var qz_who: Label
var boss_b: Control
var boss_h := Ui.hbox(4)
var boss_i: TextureRect
var boss_n: Label
var frames: Array = []
var luft: Array = []
func _ready():
	layer = 10; root.theme = Ui.theme(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	for p in 2:
		var h: int = Game.hero_of(p); var pn := Ui.panel(Game.COLORS[h].lightened(0.72), 34, 10); pn.position = Vector2(28, 24) if p == 0 else Vector2(1920 - 28 - 330, 24); pn.size = Vector2(330, 104); root.add_child(pn); var hb := Ui.hbox(8); pn.add_child(hb); hb.add_child(Ui.portrait("hero%d" % h, 84)); var v := Ui.vbox(-2); hb.add_child(v); v.add_child(Ui.label("%d  %s" % [p + 1, Game.HEROES[h]], 32, Game.COLORS[h].darkened(0.45))); var hh := Ui.hbox(2); v.add_child(hh); frames.append(pn)
		var ab := ProgressBar.new(); ab.show_percentage = false; ab.max_value = 1; ab.custom_minimum_size = Vector2(300, 24); ab.add_theme_stylebox_override("background", Ui.box(Color("c8dcee"), 12, 4, Ui.INK, 0, 0)); ab.add_theme_stylebox_override("fill", Ui.box(Color("5ad8ff"), 12, 4, Ui.INK, 0, 0)); ab.position = pn.position + Vector2(15, 122); ab.visible = false; root.add_child(ab); luft.append(ab)
		for i in 3: var t := Ui.tex("ui_herz", 46); hh.add_child(t); hearts[p].append(t)
	var mid := Ui.hbox(26); mid.alignment = BoxContainer.ALIGNMENT_CENTER; mid.position = Vector2(560, 28); mid.size = Vector2(800, 70); root.add_child(mid)
	for k in [["coins", "ui_muenze"], ["gems", "ui_kristall"], ["stars", "ui_stern"]]: var b := Ui.hbox(8); b.add_child(Ui.tex(k[1], 58)); var l := Ui.label("0", 44, Color.WHITE, 14); b.add_child(l); mid.add_child(b); cl[k[0]] = l
	hint_p = Ui.panel(Color(1, 0.965, 0.886, 0.96), 34, 20); hint_p.visible = false; root.add_child(hint_p); hint_l = Ui.label("", 34); hint_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hint_p.add_child(hint_l)
	toasts.position = Vector2(1390, 170); toasts.size = Vector2(500, 10); toasts.alignment = BoxContainer.ALIGNMENT_BEGIN; root.add_child(toasts)
	_quiz_ui(); boss_b = Ui.panel(Color("e6d4ff"), 30, 12); boss_b.position = Vector2(690, 112); boss_b.visible = false; root.add_child(boss_b); var bh := Ui.hbox(14); boss_b.add_child(bh); boss_i = Ui.tex("koenig", 70); bh.add_child(boss_i); boss_n = Ui.label("König Grummelpilz", 34); bh.add_child(boss_n); bh.add_child(boss_h)
	Game.changed.connect(refresh)
func _quiz_ui():
	qz = Ui.panel(Color("fff6e2"), 40, 22); qz.visible = false; qz.position = Vector2(360, 112); qz.custom_minimum_size = Vector2(1200, 0); root.add_child(qz); var h := Ui.hbox(26); qz.add_child(h); qz_pic.custom_minimum_size = Vector2(170, 170); h.add_child(qz_pic); var v := Ui.vbox(8); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v); var t := Ui.hbox(20); v.add_child(t); qz_who = Ui.label("", 30, Color("c4502a")); t.add_child(qz_who); qz_n = Ui.label("", 30, Color("7a6aa0")); t.add_child(qz_n)
	qz_q = Ui.label("", 42); qz_q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; qz_q.custom_minimum_size = Vector2(920, 0); v.add_child(qz_q); qz_bar = ProgressBar.new(); qz_bar.show_percentage = false; qz_bar.custom_minimum_size = Vector2(0, 26); qz_bar.max_value = 1; qz_bar.add_theme_stylebox_override("background", Ui.box(Color("d8cdee"), 13, 4, Ui.INK, 0, 0)); qz_bar.add_theme_stylebox_override("fill", Ui.box(Color("7ae85a"), 13, 4, Ui.INK, 0, 0)); v.add_child(qz_bar); qz_info = Ui.label("", 28, Color("5a4a9a")); qz_info.custom_minimum_size = Vector2(920, 0); v.add_child(qz_info)
	for i in 3: var sp := Ui.panel(QuizGate.COL[i].lightened(0.62), 26, 10); sp.visible = false; root.add_child(sp); var sl := Ui.label("", 36); sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; sl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; sl.custom_minimum_size = Vector2(SCHILD - 60.0, 0); sp.add_child(sl); signs.append(sp); var pf := Polygon2D.new(); pf.visible = false; root.add_child(pf); root.move_child(pf, 0); pfeile.append(pf)
var signs: Array = []
var sign_of: QuizGate = null
var marks: Array = []
func _spot(w: Vector3) -> Vector2: return Level.me.cam.cam.unproject_position(w) * Vector2(1920, 1080) / Vector2(get_viewport().get_visible_rect().size)
## Spielernummer und Tastenhinweis über jeder Figur
func _marks():
	if Level.me.players.size() < 2: return
	if marks.is_empty():
		for i in 2:
			var b := Ui.panel(Game.COLORS[Game.hero_of(i)].lightened(0.1), 22, 4); b.custom_minimum_size = Vector2(44, 44); var n := Ui.label(str(i + 1), 28, Color.WHITE, 8); n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_child(n)
			var t := Ui.panel(Color(1, 0.965, 0.886, 0.96), 24, 10); t.add_child(Ui.label("", 28)); marks.append([b, t]); root.add_child(b); root.add_child(t); root.move_child(b, 0); root.move_child(t, 1)
	for i in 2:
		var p: Player = Level.me.players[i]; var c := _spot(p.global_position + Vector3(0, 2.15, 0)); var show: bool = not Level.me.cut and not Level.me.dialog.active; var b: Control = marks[i][0]; var t: Control = marks[i][1]; var l: Label = t.get_child(0)
		b.visible = show; b.position = c - Vector2(22, 44); t.visible = show and p.prompt.text != ""
		if l.text != p.prompt.text: l.text = p.prompt.text; t.reset_size()
		if t.visible: t.position = c - Vector2(t.size.x / 2, 104 + (70 if i == 1 and marks[0][1].visible and absf(marks[0][1].position.x + marks[0][1].size.x / 2 - c.x) < (t.size.x + marks[0][1].size.x) / 2 else 0)); t.position.x = clampf(t.position.x, 10, 1910 - t.size.x)

## Antwortschilder: gleich breit, nebeneinander, immer ganz im Bild und unter der Frage. Eine Spitze zeigt auf die passende Tür.
const SCHILD := 400.0
func quiz_signs(g: QuizGate):
	var an: bool = qz.visible and g.active and g.labels[0].text != ""; var h := 0.0; var tuer: Array = []
	if an: qz.reset_size()   # Zeilenumbrüche ändern die Höhe erst nach dem Anzeigen
	for i in 3:
		var l: Label3D = g.labels[i]; var s: PanelContainer = signs[i]; s.visible = an; l.visible = false; pfeile[i].visible = an
		if not an: continue
		var t: Label = s.get_child(0); if t.text != l.text: t.text = l.text; t.add_theme_font_size_override("font_size", 36 if l.text.length() < 30 else 32)
		s.custom_minimum_size = Vector2(SCHILD, 0); s.size = Vector2(SCHILD, 0); h = maxf(h, s.get_combined_minimum_size().y); tuer.append(_spot(l.global_position))
	if not an: return
	var oben := maxf(qz.position.y + qz.size.y + 14.0, tuer[1].y - h - 26.0); var mitte := clampf(tuer[1].x, SCHILD * 1.5 + 40.0, 1920.0 - SCHILD * 1.5 - 40.0); oben = minf(oben, 1060.0 - h)
	for i in 3:
		var s: PanelContainer = signs[i]; s.size = Vector2(SCHILD, h); s.position = Vector2(mitte + (i - 1) * (SCHILD + 16.0) - SCHILD / 2, oben); s.pivot_offset = s.size / 2; s.scale = Vector2.ONE * (1.0 + (g.labels[i].scale.x - 1.0) * 0.25); s.z_index = 1 if g.labels[i].scale.x > 1.01 else 0; s.modulate = Color(0.55, 0.55, 0.6, 0.85) if g.dead[i] else Color.WHITE
		var c: float = s.position.x + SCHILD / 2; var u := oben + h - 3.0; var z := Vector2(clampf(tuer[i].x, 20.0, 1900.0), maxf(tuer[i].y + 24.0, u + 30.0)); pfeile[i].polygon = PackedVector2Array([Vector2(c - 24, u), Vector2(c + 24, u), z]); pfeile[i].color = QuizGate.COL[i].lightened(0.35) if not g.dead[i] else Color(0.5, 0.5, 0.55)
var pfeile: Array = []
func refresh():
	if Level.me == null or Level.me.players.size() < 2: return
	for p in 2:
		for i in 3: hearts[p][i].texture = load("res://art/sprites/%s.png" % ("ui_herz" if i < Level.me.players[p].hearts else "ui_herz_leer")); hearts[p][i].visible = not Game.settings.easy
	for k in cl: if cl[k].text != str(Game.data[k]): cl[k].text = str(Game.data[k]); cl[k].pivot_offset = cl[k].size / 2; cl[k].scale = Vector2(1.35, 1.35); cl[k].create_tween().tween_property(cl[k], "scale", Vector2.ONE, 0.25)
func _process(d):
	_marks()
	if Level.me.players.size() == 2: for i in 2: var p: Player = Level.me.players[i]; luft[i].visible = p.swim and not Game.settings.easy and p.air < 0.97; luft[i].value = p.air; luft[i].modulate = Color(1, 0.5, 0.5) if p.air < 0.3 and fmod(p.air * 60, 1.0) < 0.5 else Color.WHITE
	if Level.me.dialog and Level.me.dialog.active: hint_t = 0; hint_p.visible = false
	if hint_t > 0:
		hint_t -= d; hint_p.visible = true; hint_p.modulate.a = move_toward(hint_p.modulate.a, 1.0, d * 6); hint_p.reset_size(); hint_p.position = Vector2(960 - hint_p.size.x / 2, 1040 - hint_p.size.y)
	elif hint_p.visible: hint_p.modulate.a -= d * 4; if hint_p.modulate.a <= 0: hint_p.visible = false
func hint(t: String, dur := 4.0):
	if Level.me.dialog and Level.me.dialog.active: return
	if hint_l.text != t: Game.speak(t) if dur > 1.5 else null; hint_p.modulate.a = 0.0 if not hint_p.visible else 0.6
	var lang := hint_l.get_theme_font("font").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, hint_l.get_theme_font_size("font_size")).x > 1380.0   # lange Hinweise auf zwei Zeilen umbrechen
	hint_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if lang else TextServer.AUTOWRAP_OFF; hint_l.custom_minimum_size.x = 1180.0 if lang else 0.0
	hint_l.text = t; hint_t = maxf(dur, 0.5)
func toast(t: String, ic := "stern"):
	var p := Ui.panel(Color("fff0b8"), 28, 12); var h := Ui.hbox(12); p.add_child(h); h.add_child(Ui.tex("ui_" + ic, 56)); var l := Ui.label(t, 30); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 380; h.add_child(l); toasts.add_child(p); p.modulate.a = 0; var tw := p.create_tween(); tw.tween_property(p, "modulate:a", 1.0, 0.25); tw.tween_interval(3.2); tw.tween_property(p, "modulate:a", 0.0, 0.4); tw.tween_callback(p.queue_free)
func saved(): var l := Ui.label("Gespeichert!", 32, Color.WHITE, 12); l.position = Vector2(50, 140); root.add_child(l); var tw := l.create_tween(); tw.tween_interval(1.4); tw.tween_property(l, "modulate:a", 0.0, 0.5); tw.tween_callback(l.queue_free)
func title_card(t: String):
	var l := Ui.label(t, 104, Color("fff3c8"), 30, Color("3a2a78")); l.set_anchors_preset(Control.PRESET_FULL_RECT); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.offset_top = -260; root.add_child(l); l.modulate.a = 0; var tw := l.create_tween(); tw.tween_interval(0.7); tw.tween_property(l, "modulate:a", 1.0, 0.5); tw.tween_interval(2.0); tw.tween_property(l, "modulate:a", 0.0, 0.7); tw.tween_callback(l.queue_free)
# --- Quiz
func quiz_show(q: Dictionary, who: String, n: int, m: int):
	qz.visible = true; qz_who.text = who + " fragt:"; qz_n.text = "Frage %d von %d  ·  %s" % [n, m, q.kategorie]; qz_q.text = q.frage; qz_q.add_theme_color_override("font_color", Ui.INK); qz_bar.visible = true
	for c in qz_pic.get_children(): c.queue_free()
	qz_pic.add_child(Ui.tex(q.bild if q.has("bild") else ("ui_ton" if q.has("ton") else "eule"), 165)); qz.reset_size(); Ui.pop(qz)
## Lesezeit: blauer Balken läuft ab, Knopf zum früheren Start
func quiz_lesen(t: float, ges: float, ok: Array):
	qz_bar.value = t / ges; qz_bar.modulate = Color(0.55, 0.85, 1.6); qz_info.visible = true; qz_info.text = "Erst lesen! Noch %d Sekunden.   Fertig gelesen?  %d: [%s]%s   %d: [%s]%s" % [ceili(t), 1, Inp.glyph(0, "interact"), " ok" if ok[0] else "", 2, Inp.glyph(1, "interact"), " ok" if ok[1] else ""]
func quiz_los(): qz_bar.value = 0; qz_bar.modulate = Color.WHITE; qz_info.text = "Jetzt wählen! Stellt euch beide 3 Sekunden zu eurer Antwort."; Ui.pop(qz_info)
func quiz_progress(sel: int, k: float, at: Array): qz_bar.value = k; if qz.visible and sel < 0 and (at[0] >= 0) != (at[1] >= 0) or (at[0] != at[1] and at[0] >= 0 and at[1] >= 0): hint("Entscheidet gemeinsam: Stellt euch beide zur selben Antwort!", 0.6)
func quiz_result(ok: bool, t: String): qz_q.text = ("Richtig! " if ok else "") + t; qz_q.add_theme_color_override("font_color", Color("2a8a3a") if ok else Color("b8452a")); qz_bar.visible = false; qz_info.visible = false; qz_who.text = ""; qz_n.text = ""; qz.reset_size(); Ui.pop(qz)
func quiz_hide(): qz.visible = false
func boss(hp: int, name_ := "", bild := "", voll := 3):
	if name_ != "": boss_n.text = name_; boss_i.texture = load("res://art/sprites/%s.png" % bild); boss_b.reset_size(); boss_b.position.x = 960 - boss_b.size.x / 2
	boss_b.visible = hp >= 0; for c in boss_h.get_children(): c.queue_free()
	for i in voll: boss_h.add_child(Ui.tex("ui_herz" if i < hp else "ui_herz_leer", 56 if voll < 4 else 46))
	await get_tree().process_frame; boss_b.reset_size(); boss_b.position.x = 960 - boss_b.size.x / 2
# --- Fenster
func open(c: Control) -> Control: busy = true; get_tree().paused = true; c.process_mode = Node.PROCESS_MODE_ALWAYS; c.add_to_group("modal"); add_child(c); return c
func close(c: Control): c.queue_free(); await get_tree().physics_frame; await get_tree().physics_frame; get_tree().paused = false; busy = false
func pause():
	Snd.sfx("ui_ok"); var p := Ui.panel(); var v := Ui.vbox(18); p.add_child(v); var w := open(Ui.center(p)); w.set_meta("cancel", func(): Snd.sfx("ui_back"); close(w)); var t := Ui.label("Pause", 64); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	var b := Ui.button("Weiterspielen", func(): close(w), 520); v.add_child(b)
	v.add_child(Ui.button("Zum letzten Kontrollpunkt", func(): await close(w); Level.me.both_down(), 520))
	v.add_child(Ui.button("Sammelalbum", func(): var a := Album.new(); a.back = b; w.add_child(a), 520)); v.add_child(Ui.button("Einstellungen", func(): var o := Options.new(); o.back = b; w.add_child(o), 520))
	v.add_child(Ui.button("Speichern und zum Menü", func(): Game.save(); Game.change("res://scenes/main_menu.tscn"), 520)); b.grab_focus()
func shop(): var s := Shop.new(); open(s); await s.closed; await close(s); for p in Level.me.players: p.pup.dress()
const SPL := {"wald3": "Der erste Sternsplitter gehört euch!\nWeiter geht es ins Unterwasserreich.", "meer2": "Der zweite Sternsplitter! Krakovius ist verliebt.\nAls Nächstes: das Dino-Tal!", "dino2": "Der dritte Sternsplitter! Rexi pfeift durch die Zahnlücke.\nAuf in die Wolkenstadt!", "wolken2": "Der vierte Sternsplitter! Alle Uhren gehen wieder.\nMhm, was duftet da? Das Süßigkeitenland!", "zucker2": "Der fünfte Sternsplitter! Die Kaiserin putzt Zähne.\nJetzt fehlt nur noch einer: im Weltraum!", "weltall2": "ALLE SECHS Sternsplitter!\nDas große Weltenportal leuchtet wieder!"}
func summary(i: int):
	var s: Dictionary = Level.me.stats; var p := Ui.panel(); p.custom_minimum_size = Vector2(980, 0); var v := Ui.vbox(20); p.add_child(v); var w := open(Ui.center(p, 0.35)); var t := Ui.label("Geschafft!", 84, Color("e8662a")); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t); var last := i + 1 >= Game.LEVELS.size()
	var st := Ui.label(SPL[Game.LEVELS[i].id] if SPL.has(Game.LEVELS[i].id) else "Kapitel „%s“ ist geschafft." % Game.LEVELS[i].name, 36); st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(st); var g := Ui.hbox(44); g.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(g)
	for k in [["ui_muenze", str(s.coins)], ["ui_kristall", str(s.gems)], ["ui_stern", "%d/3" % s.stars], ["ui_ok", "%d Quiz" % s.quiz]]: var b := Ui.vbox(2); b.add_child(Ui.tex(k[0], 100)); var l := Ui.label(k[1], 44); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_child(l); g.add_child(b)
	var tm := Ui.label("Gemeinsame Zeit: %d:%02d Minuten" % [int(s.time) / 60, int(s.time) % 60], 30, Color("7a6aa0")); tm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(tm); var hb := Ui.hbox(24); hb.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(hb); var f: Button
	if not last: f = Ui.button("Nächstes Kapitel", func(): Game.goto_level(i + 1), 420); hb.add_child(f)
	else: f = Ui.button("Zum Abspann", func(): Game.change("res://scenes/credits.tscn"), 420); hb.add_child(f)
	hb.add_child(Ui.button("Zum Menü", func(): Game.change("res://scenes/main_menu.tscn"), 320)); f.grab_focus(); await get_tree().process_frame; Ui.pop(p)
