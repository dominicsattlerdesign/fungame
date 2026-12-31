class_name Shop extends WindowBase
## Garderobe (free = true, nur Freigeschaltetes) bzw. Laden (Kaufen mit Münzen).
signal closed
var free := false
var views := [null, null]
var coins: Label
var list := {}
func build():
	title("Garderobe" if free else "Nussbaums Modelädchen"); if not free: var ch := Ui.hbox(10); ch.alignment = BoxContainer.ALIGNMENT_CENTER; ch.add_child(Ui.tex("ui_muenze", 52)); coins = Ui.label("", 40); ch.add_child(coins); box.add_child(ch)
	var h := Ui.hbox(40); box.add_child(h)
	for hr in 2:
		var pn := Ui.panel(Game.COLORS[hr].lightened(0.75), 34, 18); h.add_child(pn); var v := Ui.hbox(16); pn.add_child(v); var hv := HeroView.new(); hv.setup(hr, Vector2(300, 440)); v.add_child(hv); views[hr] = hv; var l := Ui.vbox(10); v.add_child(l); l.add_child(Ui.label(Game.HEROES[hr], 40))
		for id in Game.COSTUMES:
			if Game.COSTUMES[id].hero != hr: continue
			var b: Button = Ui.button("", func(): pick(id), 440); b.custom_minimum_size.y = 68; b.add_theme_font_size_override("font_size", 28); b.focus_entered.connect(func(): views[hr].pup.dress(id)); l.add_child(b); list[id] = b; if first == null: first = b
	var hb := Ui.hbox(0); hb.alignment = BoxContainer.ALIGNMENT_CENTER; hb.add_child(Ui.button("Fertig", close, 320)); box.add_child(hb); refresh()
func refresh():
	if coins: coins.text = str(Game.data.coins)
	for id in list:
		var c: Dictionary = Game.COSTUMES[id]; var has: bool = Game.data.costumes.has(id); list[id].text = c.name + ("  (an)" if Game.data.wear[c.hero] == id else ("" if has else ("  –  %d Münzen" % c.preis if c.preis > 0 else "  –  Geschenk vom König")))
func pick(id: String):
	var c: Dictionary = Game.COSTUMES[id]
	if not Game.data.costumes.has(id):
		if free or c.preis < 0 or Game.data.coins < c.preis:
			Snd.sfx("wrong")
			list[id].text = "Noch gesperrt" if free or c.preis < 0 else "Zu wenig Münzen!"; await get_tree().create_timer(0.9).timeout
			if is_inside_tree(): refresh()
			return
		Game.data.coins -= c.preis; Game.data.costumes.append(id); Snd.sfx("star")
	Game.data.wear[c.hero] = id; views[c.hero].pup.dress(id); views[c.hero].pup.play("cheer", 1.2); Game.save(); Game.changed.emit(); refresh()
func close(): closed.emit(); if free: super.close()
