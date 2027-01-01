extends Node
## Sucht durchsichtige Stellen: färbt die Innenseite des Geländes grell und fährt ein Kapitel ab.
## -- --fenster level=0   Fundstellen: user://loch_<Kapitel>_<x>.jpg
func arg(n: String, d := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with(n + "="): return a.get_slice("=", 1)
	return d
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS; await get_tree().process_frame; get_tree().current_scene = null; RenderingServer.render_loop_enabled = false
	Game.data = Game.fresh(); Game.settings.quality = 0; Game.settings.auto = false; var li := int(arg("level", "0")); Game.data.level = li; get_viewport().scaling_3d_scale = 0.5
	for n in ["model", "crystal", "glow", "scan"]: if not "cull_disabled" in load("res://shaders/%s.gdshader" % n).code: print("FEHLER: ", n, " ist nicht beidseitig, gedrehte Flächen wären unsichtbar")
	for n in ["terrain"]:
		var s: Shader = load("res://shaders/%s.gdshader" % n); var c := s.code; var i := c.rfind("}"); c = c.substr(0, i) + " if(!FRONT_FACING){ ALBEDO=vec3(0.0); EMISSION=probe>0.5?vec3(0.0,9.0,0.0):vec3(9.0,0.0,9.0); } }"; s.code = c.replace("void fragment(){", "uniform float probe=0.0; void fragment(){")
	get_tree().change_scene_to_file(Game.LEVELS[li].scene)
	for i in 12: await get_tree().process_frame
	var L := Level.me; for f in ["intro", "maus", "boss_intro"]: L.set_flag(f, true)
	L.process_mode = Node.PROCESS_MODE_DISABLED; L.hud.visible = false; L.mood.env.fog_enabled = false; L.mood.env.glow_enabled = false; L.mood.env.adjustment_enabled = false; L.mood.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; L.mood.env.volumetric_fog_enabled = false
	for p in L.find_children("*", "GPUParticles3D", true, false): p.visible = false
	var n := 0; var x := float(arg("ab", str(L.min_x + 6.0)))
	while x < minf(L.max_x, float(arg("bis", "9999"))):
		var y := L.ground_y(x); if y < -900: y = 2.0
		L.cam.center = Vector3(x, y + 1.0, 0); L.cam.dist = 24.0; L.cam._place()
		RenderingServer.render_loop_enabled = true; var b := await _bild(0.0); var b2 := await _bild(1.0); RenderingServer.render_loop_enabled = false
		var c := 0; var fund := Vector2.ZERO
		for j in range(0, b.get_height(), 2):
			for i in range(0, b.get_width(), 2):
				var q := b.get_pixel(i, j); var q2 := b2.get_pixel(i, j); if q.r > 0.6 and q.g < 0.4 and q2.g > 0.6 and q2.r < 0.4: c += 1; fund = Vector2(i, j)   # wechselt die Farbe mit: wirklich Innenseite
		if arg("alle") != "" or c > 12: n += int(c > 12); b.save_jpg("user://loch_%d_%d.jpg" % [li + 1, int(x)], 0.9); print("Kapitel ", li + 1, " x=", int(x), " offene Punkte ", c, " bei ", fund)
		x += 12.0
		if arg("naht") != "":   # nur die Übergänge der Zusatzabschnitte
			while x < L.max_x and not L.strecken.any(func(S): return absf(S.x - x) < 6.0 or absf(S.ende - x) < 6.0): x += 12.0
	print("ERGEBNIS Löcher Kapitel ", li + 1, ": ", "OK" if n == 0 else "%d Stellen" % n); get_tree().quit()
func _bild(k: float) -> Image:
	Ground.terrain_mat().set_shader_parameter("probe", k); await get_tree().process_frame; await RenderingServer.frame_post_draw; return get_viewport().get_texture().get_image()
