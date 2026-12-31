class_name CharSelect extends WindowBase
## Wer spielt wen? Beide Spieler sehen ihre Figur, Gerät und Fähigkeiten.
var go := false
var row := Ui.hbox(36)
const INFO := ["Entdecker mit Riesenkraft\n· schiebt und zieht Felsen\n· zerschlägt Risssteine\n· springt besonders weit\n· wirft Luma hoch", "Magierin mit Sternenstab\n· zaubert Wolkenplattformen\n· weckt Kristalle und Pflanzen\n· findet Verstecktes\n· schwebt sanft nach unten"]
func build():
	title("Wer springt mit?"); box.add_child(row); fill(); var h := Ui.hbox(24); h.alignment = BoxContainer.ALIGNMENT_CENTER; box.add_child(h)
	first = Ui.button("Los geht's!" if go else "Fertig", _ok, 340)
	h.add_child(first); h.add_child(Ui.button("Figuren tauschen", func(): Game.data.roles.reverse(); fill(), 400)); h.add_child(Ui.button("Geräte tauschen", func(): Inp.swap(); fill(), 380)); h.add_child(Ui.button("Garderobe", _dress, 300))
func _ok():
	Game.save()
	if go: Game.goto_level(0)
	else: close()
func _dress(): var s := Shop.new(); s.free = true; s.back = first; s.tree_exited.connect(func(): if is_inside_tree(): fill()); add_child(s)
func fill():
	for c in row.get_children(): c.queue_free()
	for p in 2:
		var h: int = Game.hero_of(p); var pn := Ui.panel(Game.COLORS[h].lightened(0.72), 40, 22); row.add_child(pn); var v := Ui.vbox(8); pn.add_child(v); var t := Ui.label("Spieler %d  ·  %s" % [p + 1, Inp.device_name(p)], 32, Color("5a3ab0")); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t); var hb := Ui.hbox(18); v.add_child(hb); var hv := HeroView.new(); hv.setup(h, Vector2(330, 430)); hb.add_child(hv); hv.pup.play("cheer", 1.0); var w := Ui.vbox(10); w.custom_minimum_size.x = 420; hb.add_child(w); w.add_child(Ui.label(Game.HEROES[h], 64, Game.COLORS[h].darkened(0.35))); w.add_child(Ui.label(INFO[h], 28)); w.add_child(Ui.label("Fähigkeit: %s     Angriff: %s" % [Inp.glyph(p, "ability"), Inp.glyph(p, "attack")], 26, Color("7a6aa0")))
