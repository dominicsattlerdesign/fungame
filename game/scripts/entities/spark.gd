class_name Spark extends Node3D
## Lumas Zauberfunke.
var dir := 1.0
var t := 0.0
var owner_p: Player
func _ready(): var m := Mat.inst("orb", self, Vector3.ZERO, 0.6); m.set_instance_shader_parameter("icol", Color("7affea")); m.set_instance_shader_parameter("energy", 3.0); var g := Fx.emitter(self, Vector3.ZERO, "p_spark", Color("8affea"), 18, 0.45, {"size": 0.35, "v0": 0.2, "v1": 1.0, "grav": Vector3.ZERO, "pre": 0.0}); g.local_coords = false
func _physics_process(d):
	t += d; global_position += Vector3(dir * 15.0 * d, sin(t * 16) * 0.012, 0)
	for e in get_tree().get_nodes_in_group("hittable"):
		var v: Vector3 = e.global_position + Vector3(0, e.get("mid") if e.get("mid") else 0.6, 0) - global_position; var r: float = e.get("hit_r") if e.get("hit_r") else 0.7
		if absf(v.x) < r + 0.3 and absf(v.y) < r + 0.7: e.spark(owner_p); _end(); return
	var q := PhysicsRayQueryParameters3D.create(global_position - Vector3(dir * 0.3, 0, 0), global_position + Vector3(dir * 0.35, 0, 0), 1)
	if t > 0.85 or get_world_3d().direct_space_state.intersect_ray(q): _end()
func _end(): Fx.burst(get_parent(), global_position, "p_spark", Color("8affea"), 12, 0.4, {"size": 0.35, "v0": 1.5, "v1": 4.0, "damp": 4.0}); queue_free()
