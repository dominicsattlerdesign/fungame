class_name Album extends WindowBase
func section(t: String): box.add_child(Ui.label(t, 34, Color("c4502a")))
func build():
	title("Sammelalbum"); var inv := Ui.hbox(36); inv.alignment = BoxContainer.ALIGNMENT_CENTER; box.add_child(inv)
	for k in [["ui_muenze", Game.data.coins], ["ui_kristall", Game.data.gems], ["ui_stern", "%d/%d" % [Game.data.stars, Game.LEVELS.size() * 3]], ["ui_schluessel", Game.data.schluessel]]: var b := Ui.hbox(8); b.add_child(Ui.tex(k[0], 52)); b.add_child(Ui.label(str(k[1]), 38)); inv.add_child(b)
	var info := Ui.label("Wähle eine Karte aus!", 30); info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; info.custom_minimum_size = Vector2(1500, 46); info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	section("Kreaturen  %d/%d" % [Game.data.karten.size(), Game.CARDS.size()]); var g := GridContainer.new(); g.columns = 16; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8); box.add_child(g)
	for id in Game.CARDS:
		var has: bool = Game.data.karten.has(id); var b := Button.new(); b.custom_minimum_size = Vector2(98, 92); var t := Ui.tex(id + "_froh" if has and ResourceLoader.exists("res://art/sprites/%s_froh.png" % id) else id, 72); t.set_anchors_preset(Control.PRESET_FULL_RECT); t.offset_left = 7; t.offset_right = -7; t.offset_top = 6; t.offset_bottom = -6; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t); if not has: t.modulate = Color(0.12, 0.08, 0.25, 0.35)
		b.focus_entered.connect(func(): info.text = "%s: %s" % [Game.CARDS[id].name, Game.CARDS[id].text] if has else "Noch nicht entdeckt. Schaut euch gut um!"; Snd.sfx("ui_move", -8)); b.mouse_entered.connect(b.grab_focus); g.add_child(b); if first == null: first = b
	box.add_child(info); var two := Ui.hbox(60); box.add_child(two)
	for k in [["Pflanzen", Game.PLANTS, "pflanzen", "ui_blume"], ["Fossilien", Game.FOSSILS, "fossilien", "ui_fossil"]]:
		var v := Ui.vbox(4); two.add_child(v); v.add_child(Ui.label("%s  %d/%d" % [k[0], Game.data[k[2]].size(), k[1].size()], 34, Color("c4502a"))); var gr := GridContainer.new(); gr.columns = 3; gr.add_theme_constant_override("h_separation", 22); v.add_child(gr)
		for id in k[1]: var h := Ui.hbox(6); var has: bool = Game.data[k[2]].has(id); h.add_child(Ui.tex(k[3], 44)); h.add_child(Ui.label(k[1][id] if has else "???", 26)); h.modulate.a = 1.0 if has else 0.4; gr.add_child(h)
	section("Erfolge  %d/%d" % [Game.data.erfolge.size(), Game.ERFOLGE.size()]); var e := GridContainer.new(); e.columns = 5; e.add_theme_constant_override("h_separation", 26); box.add_child(e)
	for id in Game.ERFOLGE: var h := Ui.hbox(8); var has: bool = Game.data.erfolge.has(id); h.add_child(Ui.tex("ui_pokal", 40)); var v := Ui.vbox(-6); v.add_child(Ui.label(Game.ERFOLGE[id].get_slice("|", 0), 23)); v.add_child(Ui.label(Game.ERFOLGE[id].get_slice("|", 1), 18, Color("7a6aa0"))); h.add_child(v); h.modulate.a = 1.0 if has else 0.4; e.add_child(h)
	var hb := Ui.hbox(0); hb.alignment = BoxContainer.ALIGNMENT_CENTER; hb.add_child(Ui.button("Zurück", close, 300)); box.add_child(hb)
