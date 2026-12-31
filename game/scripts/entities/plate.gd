@tool
class_name Plate extends Entity
## Druckplatte. heavy = nur Mika (oder ein Steinblock) ist schwer genug.
@export var flag := "tor"
@export var heavy := true
var m: MeshInstance3D
var on := false
func build(): Mat.inst("plate_ring", self); m = Mat.inst("plate", self, Vector3(0, 0.02, 0)); m.set_instance_shader_parameter("icol", Color("ff9a3a") if heavy else Color("7affea"))
func _physics_process(_d):
	if ed(): return
	var n := false; var light_ := false
	for p in lvl.players:
		if p.alive() and absf(p.global_position.x - global_position.x) < 1.15 and absf(p.global_position.y - global_position.y) < 0.6:
			if p.hero == 0 or not heavy: n = true
			else: light_ = true
	for s in get_tree().get_nodes_in_group("pushstone"): if absf(s.global_position.x - global_position.x) < 1.2 and absf(s.global_position.y - global_position.y) < 0.8: n = true
	m.position.y = move_toward(m.position.y, -0.13 if n else (-0.03 if light_ else 0.02), 0.02)
	if light_ and not n: lvl.hud.hint("Luma ist zu leicht für diese Platte. Mika ist schwer genug!", 1.0)
	if n != on: on = n; Snd.sfx("plate"); m.set_instance_shader_parameter("energy", 2.4 if n else 1.0); lvl.set_flag(flag, n)
