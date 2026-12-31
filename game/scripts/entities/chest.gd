@tool
class_name Chest extends Entity
## Schatztruhe. reward: "coins:15", "kostuem:m3", "karte:fuchs", "gem:3" – mehrere durch Komma.
@export var reward := "coins:15"
@export var locked := false
@export var hidden := false
var lid: Node3D
var open := false
var root: Node3D
func build(): root = Node3D.new(); add_child(root); Mat.inst("chest_base", root); lid = Mat.inst("chest_lid", root, Vector3(0, 0.66, -0.4))
func start():
	add_to_group("interact")
	if Game.taken(uid()): open = true; lid.rotation.x = -1.9
	elif hidden: root.visible = false; add_to_group("reveal")
func reveal(): if not root.visible: root.visible = true; Fx.sparkle(self, global_position + Vector3(0, 0.6, 0), Color("8affea")); Snd.sfx("success", -6)
func can_use(_p, _g) -> bool: return not open and root.visible
func prompt(_g) -> String: return "Öffnen" if not locked or Game.data.schluessel > 0 else "Verschlossen – Schlüssel suchen!"
func use(_p):
	if locked and Game.data.schluessel < 1: Snd.sfx("wrong"); return
	if locked: Game.data.schluessel -= 1
	open = true; Game.take(uid()); Snd.sfx("chest"); create_tween().tween_property(lid, "rotation:x", -1.9, 0.5).set_trans(Tween.TRANS_BACK); Fx.confetti(self, global_position + Vector3(0, 0.8, 0.2)); await lvl.wait(0.45)
	for r in reward.split(","):
		var v := r.get_slice(":", 1)
		match r.get_slice(":", 0):
			"coins": Game.add_coin(int(v)); lvl.stats.coins += int(v); Snd.sfx("coin"); Game.toast.emit("+%s Münzen" % v, "muenze"); Fx.burst(self, global_position + Vector3(0, 0.9, 0.3), "p_star", Color("ffd23f"), int(v), 1.0, {"size": 0.3, "v0": 3.0, "v1": 6.0, "spread": 35.0, "grav": Vector3(0, -10, 0), "add": false})
			"gem": Game.data.gems += int(v); lvl.stats.gems += int(v); Snd.sfx("crystal"); Game.toast.emit("+%s Kristalle" % v, "kristall")
			"kostuem": Game.unlock_costume(v)
			"karte": Game.card(v)
	Game.changed.emit()
