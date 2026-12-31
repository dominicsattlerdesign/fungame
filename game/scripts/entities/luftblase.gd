class_name Luftblase extends Node3D
## Lumas Zauberblase unter Wasser: füllt die Atemluft beider Figuren und steigt langsam auf.
var t := 0.0
var m: MeshInstance3D
func _ready():
	add_to_group("luft"); set_meta("r", 2.1); m = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1.25; s.height = 2.5; m.mesh = s; m.material_override = Mat.get_mat("bubble"); m.set_instance_shader_parameter("icol", Color("a8f4ff")); add_child(m); m.scale = Vector3.ONE * 0.1; create_tween().tween_property(m, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK)
func _process(d):
	t += d; global_position.y += d * 0.35; m.position.x = sin(t * 2.0) * 0.1
	if t > 6.0 or (Level.me and global_position.y > Level.me.swim_y): Fx.burst(get_parent(), global_position, "p_bubble", Color(0.8, 0.97, 1), 18, 0.7, {"add": false, "size": 0.35, "v0": 1.0, "v1": 4.0, "damp": 3.0}); Snd.sfx("pop", -8); queue_free()
