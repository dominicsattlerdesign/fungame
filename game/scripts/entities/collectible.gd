@tool
class_name Collectible extends Entity
## Sammelobjekt. kind: coin | gem | star | key | pflanze:<id> | fossil:<id> | karte:<id>
@export var kind := "coin"
@export var hidden := false
var m: Node3D
var t := 0.0
var got := false
var shown := true
func build():
	var k := kind.get_slice(":", 0); var id := kind.get_slice(":", 1)
	match k:
		"coin": m = Mat.inst("coin", self, Vector3.ZERO, 1.15)
		"gem": m = Mat.inst("gem", self, Vector3.ZERO, 1.2); m.set_instance_shader_parameter("icol", Color.WHITE)
		"star": m = Mat.inst("star", self, Vector3.ZERO, 1.45); light(Color("ffd86a"), 1.2, 4.5, Vector3(0, 0, 0.8))
		"key": m = Mat.inst("key", self, Vector3.ZERO, 1.3); light(Color("ffd86a"), 0.8, 3.0, Vector3(0, 0, 0.8))
		"pflanze": m = Mat.inst({"glockenblume": "flower_blue", "sonnenauge": "flower_yellow", "funkelfarn": "flower_glow", "himbeere": "bush_b", "schirmpilz": "mush_glow"}.get(id, "flower_pink"), self, Vector3(0, -0.6, 0), 1.7 if id != "himbeere" else 0.8)
		"fossil": m = Mat.inst("fossil", self, Vector3.ZERO, 1.1)
		"karte": m = Sprite3D.new(); m.texture = load("res://art/sprites/ui_karte.png"); m.pixel_size = 0.0065; m.shaded = false; m.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS; add_child(m); light(Color("c9a0ff"), 0.9, 3.0, Vector3(0, 0, 0.8))
	t = position.x * 0.4
func start():
	if kind != "coin" and Game.taken(uid()) or kind == "coin" and Game.taken(uid()): got = true; queue_free(); return
	if hidden: shown = false; visible = false; add_to_group("reveal")
func reveal(): if not shown: shown = true; visible = true; scale = Vector3.ONE * 0.1; create_tween().tween_property(self, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK); Fx.sparkle(self, global_position, Color("8affea")); Snd.sfx("success", -8)
func _process(d):
	t += d; m.position.y = sin(t * 2.6) * 0.09 - (0.6 if kind.begins_with("pflanze") else 0.0); if not kind.begins_with("karte"): m.rotation.y = t * 2.4
	else: m.rotation.y = sin(t * 1.5) * 0.5
	if ed() or got or not shown: return
	for p in lvl.players: if p.alive() and p.global_position.distance_to(global_position - Vector3(0, 0.8, 0)) < (1.05 if kind == "coin" else 1.25): collect(p); return
func collect(p: Player):
	got = true; Game.take(uid()); var k := kind.get_slice(":", 0); var id := kind.get_slice(":", 1)
	match k:
		"coin": Game.add_coin(); lvl.stats.coins += 1; Snd.sfx("coin", -6); Fx.burst(lvl, global_position, "p_spark", Color("ffd75a"), 8, 0.45, {"size": 0.3, "v0": 1.0, "v1": 3.0, "damp": 3.0})
		"gem": Game.data.gems += 1; lvl.stats.gems += 1; Snd.sfx("crystal"); Fx.sparkle(lvl, global_position, Color("7af0ff"))
		"star":
			Game.data.stars += 1; lvl.stats.stars += 1; Snd.sfx("star"); Fx.confetti(lvl, global_position); p.pup.play("cheer", 1.0); Game.toast.emit("Ein Stern! %d von %d" % [Game.data.stars, Game.LEVELS.size() * 3], "stern")
			if Game.data.stars >= Game.LEVELS.size() * 3: Game.erfolg("sterne")
		"key": Game.data.schluessel += 1; Snd.sfx("pickup"); Fx.sparkle(lvl, global_position); Game.toast.emit("Ein Schlüssel! Wo ist die Truhe?", "schluessel")
		"pflanze": Game.add_to("pflanzen", id, "Gefunden: " + Game.PLANTS[id], "blume"); Snd.sfx("pickup"); Fx.sparkle(lvl, global_position, Color("a8ff8a")); lvl.set_flag("pflanze_" + id, true, true)
		"fossil": Game.add_to("fossilien", id, "Fossil: " + Game.FOSSILS[id], "fossil"); Snd.sfx("pickup"); Fx.sparkle(lvl, global_position)
		"karte": Game.card(id); Fx.sparkle(lvl, global_position, Color("d0a0ff"))
	Game.changed.emit(); set_process(false); var tw := create_tween(); tw.tween_property(self, "scale", Vector3.ZERO, 0.12); tw.tween_callback(queue_free)
