class_name Chapters extends WindowBase
## Kapitelauswahl: weiterspielen oder ein geschafftes Kapitel erneut besuchen (Sammelobjekte bleiben gesammelt).
func build():
	title("Welche Reise soll es sein?"); first = Ui.button("Weiter: " + Game.LEVELS[Game.data.level].name, func(): Game.goto_level(Game.data.level, Game.data.checkpoint), 760); box.add_child(first)
	for i in Game.LEVELS.size():
		var ok: bool = i < Game.data.unlocked; var b := Ui.button("Kapitel %d: %s" % [i + 1, Game.LEVELS[i].name if ok else "noch verschlossen"], func(): Game.goto_level(i), 760); b.disabled = not ok; b.focus_mode = Control.FOCUS_ALL if ok else Control.FOCUS_NONE; box.add_child(b)
	var hb := Ui.hbox(0); hb.alignment = BoxContainer.ALIGNMENT_CENTER; hb.add_child(Ui.button("Zurück", close, 300)); box.add_child(hb)
