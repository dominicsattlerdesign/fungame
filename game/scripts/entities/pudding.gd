@tool
class_name Pudding extends Entity
## Wackelpudding-Trampolin: federt jeden. Haut Mika mit dem Bodenschlag drauf, während Luma darauf steht, fliegt sie besonders hoch.
@export var width := 3.4
@export var bounce := 13.5
@export var super_ := 26.5
@export var farbe := Color("ff7ac0")
var m: MeshInstance3D
var b: StaticBody3D
var hit_r := 0.8
var wackel := 0.0
func build():
	b = StaticBody3D.new(); b.collision_layer = 4; b.collision_mask = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(width, 0.9, 2.4); c.shape = s; c.position.y = -0.45; b.add_child(c); add_child(b); m = Mat.inst("matte", self, Vector3(0, -0.45, 0)); m.scale = Vector3(width, 2.6, 1.0); m.set_instance_shader_parameter("icol", farbe); light(farbe, 0.7, 4.0, Vector3(0, 0.8, 1))
func start(): add_to_group("smash")
func auf(p) -> bool: return p.alive() and p.mode == "normal" and absf(p.global_position.x - global_position.x) < width / 2 + 0.3 and absf(p.global_position.y - global_position.y) < 0.25
func _physics_process(d):
	if ed(): return
	wackel = lerpf(wackel, 0, 1 - exp(-d * 5)); m.scale.y = 2.6 * (1.0 + wackel * sin(Time.get_ticks_msec() * 0.03) * 0.5)
	for p in lvl.players:
		# stehen bleiben mit "nach unten", sonst federt es bei jeder Landung
		if auf(p) and p.velocity.y <= 0.1 and p.is_on_floor() and p.ax().y > -0.5: p.boost(bounce); wackel = 1.0; Snd.sfx("bubble", -3)
func smash(q):
	wackel = 1.5; var o: Player = q.partner()
	if o.alive() and o.mode == "normal" and absf(o.global_position.x - global_position.x) < width / 2 + 1.0 and o.global_position.y > global_position.y - 0.3 and o.global_position.y < global_position.y + 6.0: o.boost(super_); Snd.sfx("jump2"); Snd.sfx("cannon", -8); Fx.burst(self, global_position + Vector3(0, 0.4, 0.5), "p_star", Color("ffe27a"), 16, 0.8, {"add": false, "size": 0.4, "v0": 2.0, "v1": 6.0})
