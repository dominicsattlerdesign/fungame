class_name Options extends WindowBase
func row(t: String, c: Control): var h := Ui.hbox(30); var l := Ui.label(t, 34); l.custom_minimum_size.x = 470; h.add_child(l); c.custom_minimum_size.x = 480; c.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(c); box.add_child(h)
func slider(k: String, bus: Array) -> HSlider: var s := HSlider.new(); s.min_value = 0; s.max_value = 1; s.step = 0.05; s.value = Game.settings[k]; s.custom_minimum_size.y = 40; s.value_changed.connect(func(v): Game.settings[k] = v; Game.apply_settings(); if k == "effekte": Snd.sfx("coin")); return s
func toggle(k: String, on := "An", off := "Aus") -> Button:
	var b: Button = Ui.button(on if Game.settings[k] else off, func(): pass); b.custom_minimum_size.y = 62; b.pressed.connect(func(): Game.settings[k] = not Game.settings[k]; b.text = on if Game.settings[k] else off; Game.apply_settings(); if Level.me and is_instance_valid(Level.me) and Level.me.hud: Level.me.hud.refresh()); return b
func build():
	title("Einstellungen"); box.add_theme_constant_override("separation", 9); first = slider("musik", []); row("Musik", first); row("Geräusche", slider("effekte", []))
	var q := ["Schnell", "Schön", "Wunderschön"]; var b: Button = Ui.button(q[Game.settings.quality], func(): pass); b.custom_minimum_size.y = 62; b.pressed.connect(func(): Game.settings.auto = false; Game.settings.quality = (Game.settings.quality + 1) % 3; b.text = q[Game.settings.quality]; Game.apply_settings()); row("Grafik", b)
	row("Vollbild", toggle("fullscreen")); row("Leichter Modus (keine Herzen verlieren)", toggle("easy")); row("Texte vorlesen", toggle("vorlesen")); row("Gamepad-Rütteln", toggle("rumble"))
	var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 34); g.add_theme_constant_override("v_separation", 0); var pn := Ui.panel(Color("e9defa"), 26, 14); pn.add_child(g); box.add_child(pn)
	var fill := func():
		for c in g.get_children(): c.queue_free()
		for t in ["Steuerung", "Spieler 1: " + Inp.device_name(0), "Spieler 2: " + Inp.device_name(1)]: g.add_child(Ui.label(t, 25, Color("5a3ab0")))
		for a in [["Springen / Doppelsprung", "jump"], ["Benutzen, Ziehen", "interact"], ["Besondere Fähigkeit", "ability"], ["Angriff", "attack"], ["Räuberleiter / Zauberlicht", "bumper"], ["Jubeln", "cheer"], ["Lachen", "laugh"]]: g.add_child(Ui.label(a[0], 25)); g.add_child(Ui.label(Inp.glyph(0, a[1]), 25)); g.add_child(Ui.label(Inp.glyph(1, a[1]) + ({"jump": " / Umschalt", "interact": " / Enter", "ability": " / Rücktaste", "attack": " / Minus", "bumper": " / Punkt"}.get(a[1], "") if Inp.dev[1][0] == "kb2" else ""), 25))
	fill.call(); var h := Ui.hbox(20); h.alignment = BoxContainer.ALIGNMENT_CENTER; box.add_child(h); h.add_child(Ui.button("Geräte tauschen", func(): Inp.swap(); fill.call(), 380)); h.add_child(Ui.button("Fertig", close, 300))
func close(): Game.save_settings(); super.close()
