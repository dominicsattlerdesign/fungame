@tool
class_name Mover extends Entity
## Bewegliche Plattform (Holz/Seerose/Pilz). bounce > 0: Trampolin-Pilz. need_flag: bewegt sich erst danach. travel Null = steht fest.
@export var model := "lift"
@export var travel := Vector3(0, 0, 0)
@export var period := 5.0
@export var phase := 0.0
@export var width := 3.0
@export var bounce := 0.0
@export var need_flag := ""
@export var drop := false       ## sinkt beim Draufstehen
@export var hidden := false     ## erst nach Idas Zauberlicht sichtbar
var b: AnimatableBody3D
var m: MeshInstance3D
var t := 0.0
var sink := 0.0
var home := Vector3.ZERO
var shown := true
func build():
	b = AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 4; b.collision_mask = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(width, 0.3, 2.4); c.shape = s; c.position.y = -0.15; b.add_child(c); add_child(b); b.add_to_group("oneway"); b.set_meta("fest", [width, 0.3]); b.set_meta("top", func(): return b.global_position.y)
	m = Mat.inst(model, b)
	match model:
		"lift": m.scale = Vector3(width / 3.0, 1, 1)
		"mush_big": var k := width / 3.4; m.scale = Vector3.ONE * k; m.position = Vector3(0, -3.85 * k, -0.95)
		"mush_violet": var k := width / 2.6; m.scale = Vector3.ONE * k; m.position = Vector3(0, -4.5 * k, -0.9)
		"log": m.scale = Vector3(width / 2.2, 1.3, 1.6); m.position.y = -0.82
		"deck": m.scale = Vector3(width / 2.0, 0.45, 0.85); m.position.y = -0.22
		"cloudplat": m.scale = Vector3.ONE * width / 2.8
	t = phase * period
func start(): if hidden: shown = false; b.visible = false; b.collision_layer = 0; add_to_group("reveal"); Fx.emitter(self, Vector3(0, 0.3, 0), "p_spark", Color("8affea"), 5, 1.6, {"size": 0.28, "v0": 0.1, "v1": 0.5, "grav": Vector3.ZERO, "box": Vector3(width / 2, 0.3, 0.5)})
func reveal(): if not shown: shown = true; b.visible = true; b.collision_layer = 4; b.scale = Vector3.ONE * 0.05; create_tween().tween_property(b, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK); Snd.sfx("success", -6); Fx.sparkle(self, global_position, Color("8affea"))
func _physics_process(d):
	if ed(): return
	if need_flag == "" or lvl.flag(need_flag): t += d
	var k := 0.5 - 0.5 * cos(t / period * TAU); var on := false
	for p in lvl.players:
		if p.alive() and absf(p.global_position.x - b.global_position.x) < width / 2 + 0.2 and absf(p.global_position.y - b.global_position.y) < 0.18 and p.velocity.y <= 0.1 and shown:
			on = true
			if bounce > 0 and p.mode == "normal": p.boost(bounce); Snd.sfx("bubble"); m.scale.y *= 0.6; create_tween().tween_property(m, "scale:y", m.scale.x, 0.5).set_trans(Tween.TRANS_ELASTIC)
	sink = move_toward(sink, 1.0 if on and drop else 0.0, d * (0.55 if on else 0.4)); b.position = travel * k + Vector3(0, -sink * (6.0 if drop and sink > 0.75 else 0.35) if drop else sin(t * 1.7) * 0.05, 0)
