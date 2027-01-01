extends Node3D
## Zeigt alle Posen beider Helden nebeneinander (Bild: user://puppen.png)
const P := ["idle", "walk", "run", "jump", "double", "fall", "glide", "land", "climb", "push", "pull", "interact", "crank", "cheer", "shock", "laugh", "sad", "ability", "channel", "punch", "hurt", "talk", "bubble", "win"]
func _ready():
	Game.data = Game.fresh()
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 11; c.position = Vector3(9.2, 4.6, 10); add_child(c); var e := WorldEnvironment.new(); var en := Environment.new(); en.background_mode = Environment.BG_COLOR; en.background_color = Color("7ab0a0"); en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; en.ambient_light_color = Color.WHITE; en.ambient_light_energy = 0.8; e.environment = en; add_child(e)
	var alle := "kostueme" in OS.get_cmdline_user_args()   # -- kostueme: alle Kostüme in groß (Bild: user://kostueme.png)
	if alle:
		c.size = 8.0; c.position = Vector3(6.1, 3.35, 10); var ids := Game.COSTUMES.keys()
		for i in ids.size(): var p := Puppet.new(); add_child(p); var h: int = Game.COSTUMES[ids[i]].hero; p.setup(h); p.position = Vector3((i % 10) * 1.36, (3.9 if h == 0 else 0.5), 0); p.state = ["idle", "cheer", "run", "talk", "idle"][i % 5]; p.dress(ids[i]); var l := Label3D.new(); l.text = Game.COSTUMES[ids[i]].name; l.pixel_size = 0.004; l.position = p.position + Vector3(0, -0.2, 1); add_child(l)
	else: for h in 2:
		for i in P.size():
			var p := Puppet.new(); add_child(p); p.setup(h); p.position = Vector3((i % 12) * 1.68, 7.7 - h * 5.4 - (i / 12) * 2.5, 0); p.state = P[i]
			if i == 23: p.dress("m4" if h == 0 else "l3")
			if i == 11: p.dress("m2" if h == 0 else "l1")
			if i == 22: p.dress("m1" if h == 0 else "l4")
			if i == 6: p.dress("m3" if h == 0 else "l2")
			var l := Label3D.new(); l.text = P[i]; l.pixel_size = 0.006; l.position = p.position + Vector3(0, -0.18, 1); add_child(l)
			if P[i] == "punch": p.play("punch", 0.6)
	RenderingServer.render_loop_enabled = false
	for i in 17: await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("user://kostueme.png" if alle else "user://puppen.png"); get_tree().quit()
