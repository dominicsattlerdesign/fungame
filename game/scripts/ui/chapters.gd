class_name Chapters extends WindowBase
## Kapitelauswahl: links die Welten, rechts ihre Kapitel (Sammelobjekte bleiben gesammelt).
func build():
	title("Welche Reise soll es sein?"); var hb0 := Ui.hbox(0); hb0.alignment = BoxContainer.ALIGNMENT_CENTER; first = Ui.button("Weiter: " + Game.LEVELS[Game.data.level].name, func(): Game.goto_level(Game.data.level, Game.data.checkpoint), 900); hb0.add_child(first); box.add_child(hb0)
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 26); g.add_theme_constant_override("v_separation", 16); box.add_child(g)
	for w in Game.WORLDS:
		var offen: bool = w[2] < Game.data.unlocked; var pn := Ui.panel(COL[w[0]] if offen else Color("cfc8dc"), 30, 14); pn.custom_minimum_size.x = 800; g.add_child(pn); var h := Ui.hbox(14); pn.add_child(h); var bn: String = BILD[w[0]]; if Game.data.artefakte.has("splitter" if bn == "koenig" else "splitter_" + bn): bn += "_froh"
		var ic := Ui.tex(bn, 120); h.add_child(ic); if not offen: ic.modulate = Color(0.12, 0.08, 0.25, 0.35)
		var v := Ui.vbox(6); h.add_child(v); v.add_child(Ui.label(w[1] if offen else "???", 34)); var r := Ui.hbox(10); v.add_child(r)
		for k in w[3]:
			var i: int = w[2] + k; var ok: bool = i < Game.data.unlocked; var b := Ui.button(("%d" % (i + 1)) if w[3] > 2 else "Kapitel %d" % (i + 1), func(): Game.goto_level(i), 188 if w[3] > 2 else 288); b.custom_minimum_size.y = 72; b.disabled = not ok; b.focus_mode = Control.FOCUS_ALL if ok else Control.FOCUS_NONE; r.add_child(b)
			if ok: b.focus_entered.connect(func(): info.text = "Kapitel %d: %s%s" % [i + 1, Game.LEVELS[i].name, "  (geschafft)" if Game.data.done.has(Game.LEVELS[i].id) else ""])
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; box.add_child(info); var hb := Ui.hbox(0); hb.alignment = BoxContainer.ALIGNMENT_CENTER; hb.add_child(Ui.button("Zurück", close, 300)); box.add_child(hb)
var info := Ui.label("Wählt eine Welt!", 32)
const BILD := {"wald": "koenig", "meer": "krake", "dino": "trex", "wolken": "uhrmacher", "zucker": "kaiserin", "weltall": "putzbot"}
const COL := {"wald": Color("d4f0b8"), "meer": Color("b8e8fa"), "dino": Color("ffe0b0"), "wolken": Color("dce6ff"), "zucker": Color("ffd8ec"), "weltall": Color("dccfff")}
