@tool
class_name Scherbe extends Entity
## Lichtscherbe für ein Sammeltor: setzt "flag". Alle mit demselben "satz" gehören zusammen ("2 von 3").
@export var flag := "scherbe1"
@export var satz := PackedStringArray()
@export var farbe := Color("ffd75a")
@export var need_flag := ""      ## erst sichtbar, wenn dieses Flag gesetzt ist (z. B. Fels zerschlagen)
@export var hidden := false      ## erst nach Idas Zauberlicht sichtbar
var m: Node3D
var t := 0.0
var got := false
func build(): m = Mat.inst("shard", self, Vector3.ZERO, 0.62); m.set_instance_shader_parameter("icol", farbe); light(farbe, 1.6, 5.0, Vector3(0, 0, 0.9)); t = position.x
func start():
	if lvl.flag(flag): got = true; queue_free(); return
	Fx.emitter(self, Vector3.ZERO, "p_spark", farbe, 7, 1.3, {"size": 0.3, "v0": 0.2, "v1": 0.7, "grav": Vector3.ZERO, "ball": 0.5})
	if hidden: visible = false; add_to_group("reveal")
	elif need_flag != "": visible = lvl.flag(need_flag)
func reveal(): if hidden and not visible: _zeig()
func _zeig(): visible = true; scale = Vector3.ONE * 0.1; create_tween().tween_property(self, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK); Fx.sparkle(self, global_position, farbe); Snd.sfx("success", -6)
func _process(d):
	t += d; m.position.y = sin(t * 2.2) * 0.14; m.rotation.y = t * 1.8
	if ed() or got: return
	if not visible:
		if need_flag != "" and lvl.flag(need_flag): _zeig()
		return
	for p in lvl.players: if p.alive() and p.global_position.distance_to(global_position - Vector3(0, 0.8, 0)) < 1.35: _nimm(p); return
func _nimm(p: Player):
	got = true; lvl.set_flag(flag, true, true); var n := 0; for q in satz: if lvl.flag(q): n += 1
	Snd.sfx("crystal"); Snd.sfx("success", -6); Fx.sparkle(lvl, global_position, farbe); p.pup.play("cheer", 0.8); lvl.hud.hint("Lichtscherbe %d von %d!" % [n, satz.size()] + (" Das Lichttor geht auf!" if n >= satz.size() else ""), 3.0)
	var tw := create_tween().set_parallel(); tw.tween_property(self, "scale", Vector3.ZERO, 0.35); tw.tween_property(self, "position:y", position.y + 2.0, 0.35); tw.chain().tween_callback(queue_free)
