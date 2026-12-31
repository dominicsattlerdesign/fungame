extends Node3D
func _ready():
	get_viewport().scaling_3d_scale = 0.6
	var m := Mood.new(); m.preset = "tag"; add_child(m)
	var b := Backdrop.new(); b.length = 60; add_child(b)
	var g := Ground.new(); g.points = PackedVector2Array([Vector2(0,0),Vector2(8,0),Vector2(12,1.2),Vector2(18,1.2)]); add_child(g)
	g = Ground.new(); g.position.x = 22; g.points = PackedVector2Array([Vector2(0,2.5),Vector2(14,2.5)]); add_child(g)
	var i := 0
	for n in ["tree_oak_a","tree_oak_b","tree_blossom","tree_teal","tree_fir","mush_big","mush_violet","house_red"]: Mat.inst(n, self, Vector3(1.0 + i * 4.6, 2 if i > 4 else 0.6, -4.2), 1.0, 0.3 * i); i += 1
	i = 0
	for n in ["chest_base","pushstone","crystal_blue","crystal_pink","lantern","arch","mirror_stand","emitter","sign","totem_drum","cannon_base","campfire","rock_a","stall","bush_a","bush_b","mush_glow"]: Mat.inst(n, self, Vector3(1.0 + i * 1.95, g.position.y + (0.0 if i < 5 else 1.2 if i < 10 else 2.5), 0 if n != "arch" else -2)); i += 1
	var c := Camera3D.new(); c.position = Vector3(17, 6.2, 19); c.rotation_degrees.x = -10; c.fov = 45; add_child(c)
	for k in 12: await get_tree().process_frame
	for q in [[Vector3(9, 4.2, 13), "a"], [Vector3(27, 5.5, 13), "b"]]:
		c.position = q[0]
		for k in 4: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("user://shot_%s.png" % q[1])
	get_tree().quit()
