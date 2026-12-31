extends Node
## Bildschirmfotos: -- --fenster level=0 xs=8,45,68 [size]   oder  menu=main|char|options|album|shop|pause|summary|dialog|quiz
func arg(n: String, d := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with(n + "="): return a.get_slice("=", 1)
	return d
func snap(n: String, frames := 6):
	RenderingServer.render_loop_enabled = true
	for i in frames: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("user://%s.jpg" % n, 0.9); RenderingServer.render_loop_enabled = false; print("Bild ", n)
func idle(n: int): for i in n: await get_tree().process_frame
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS; RenderingServer.render_loop_enabled = false; await get_tree().process_frame; get_tree().current_scene = null; Game.data = Game.fresh(); Game.settings.quality = int(arg("q", "2")); get_viewport().scaling_3d_scale = float(arg("s", "0.6")); var m := arg("menu"); var ch := func(s): get_tree().change_scene_to_file(s)
	if m in ["main", "char", "options", "album", "garderobe", "credits", "kapitel"]:
		if m == "album": Game.data.karten = ["pilz", "eule", "fuchs", "igel"]; Game.data.pflanzen = ["himbeere"]; Game.data.erfolge = ["erstes", "quiz"]; Game.data.coins = 57
		ch.call("res://scenes/%s.tscn" % ("credits" if m == "credits" else "main_menu")); await idle(90); var mm = get_tree().current_scene
		if m != "main" and m != "credits": mm.get_child(1 if mm.get_child(0) is CanvasLayer else 0).free()
		if m == "kapitel": Game.data.unlocked = 9; Game.data.done = ["wald1", "wald2", "wald3", "meer1", "meer2"]; Game.data.level = 5; mm._win(Chapters.new())
		if m == "char": mm._win(CharSelect.new())
		if m == "options": mm._win(Options.new())
		if m == "album": mm._win(Album.new())
		if m == "garderobe": var s := Shop.new(); s.free = true; mm._win(s)
		await idle(60 if m != "credits" else 600); await snap("menu_" + m, 5); get_tree().quit(); return
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED; var li := int(arg("level", "0")); Game.data.level = li; ch.call(Game.LEVELS[li].scene); await idle(4); while Level.me == null or Level.me.players.size() < 2: await get_tree().process_frame
	var L := Level.me; for f in ["intro", "maus", "boss_intro"]: L.set_flag(f, true)
	await idle(20)
	for q in arg("xs", "8").split(","):
		var x := float(q.get_slice(":", 0)); var y := L.ground_y(x) if not ":" in q else float(q.get_slice(":", 1)); if y < -900: y = 3.0
		for i in 2: L.players[i].warp(Vector3(x - 1.2 + i * 2.4, y + 0.1, 0)); L.players[i].inv = 0
		L.cam.snap(); await idle(int(arg("n", "50"))); if arg("nohint") != "": L.hud.hint_t = 0
		L.cam.snap()
		if m == "pause": L.hud.pause(); await idle(30)
		if m == "summary": L.hud.summary(li); await idle(40)
		if m == "shop": L.hud.shop(); await idle(30)
		await snap("l%d_%s%s" % [li + 1, q.replace(":", "_"), m], int(arg("f", "8")))
	get_tree().quit()
