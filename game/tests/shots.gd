extends Node
## Bildschirmfotos: -- --fenster level=0 xs=8,45,68 [size]   oder  menu=main|char|options|album|shop|pause|summary|dialog|quiz
func arg(n: String, d := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with(n + "="): return a.get_slice("=", 1)
	return d
func snap(n: String, frames := 6):
	if DisplayServer.get_name() == "headless": print("Bild (ohne) ", n); return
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
	if m == "boss": await _boss(L, li); get_tree().quit(); return
	var xs := arg("xs", "8")
	if m == "strecken": xs = ",".join(L.strecken.map(func(S): return "%.1f:%.1f,%.1f:%.1f" % [lerpf(S.x, S.ende, 0.28), S.y, lerpf(S.x, S.ende, 0.68), S.y]))
	for q in xs.split(","):
		var x := float(q.get_slice(":", 0)); var y := L.ground_y(x) if not ":" in q else float(q.get_slice(":", 1)); if y < -900: y = 3.0
		for i in 2: L.players[i].warp(Vector3(x - 1.2 + i * 2.4, y + 0.1, 0)); L.players[i].inv = 0
		RenderingServer.render_loop_enabled = m != "strecken"; L.cam.snap(); await idle(int(arg("n", "50"))); RenderingServer.render_loop_enabled = true; if arg("nohint") != "": L.hud.hint_t = 0
		L.cam.snap()
		if m == "pause": L.hud.pause(); await idle(30)
		if m == "summary": L.hud.summary(li); await idle(40)
		if m == "shop": L.hud.shop(); await idle(30)
		await snap("l%d_%s%s" % [li + 1, q.replace(":", "_"), m], int(arg("f", "8")))
	get_tree().quit()

## Bosskampf und Verwandlung fotografieren: menu=boss level=2
func _boss(L: Level, li: int):
	var b: BossWelt = get_tree().get_nodes_in_group("entity").filter(func(n): return n is BossWelt)[0]; L.set_flag(b.flag + "_intro", true)
	for i in 2: L.players[i].warp(b.home + Vector3(-5.0 - i * 2.0, 0.4, 0))
	while b.state in ["wait", "intro"]: await idle(1)
	for p in L.players: p.inv = 999.0
	await idle(40); L.cam.snap(); await snap("b%d_gold" % li, 3); b.hp = 2; b.n_att = 2; b._reihe({"koenig": "mush_red", "krake": "tentakel", "trex": "brocken", "uhrmacher": "wecker", "kaiserin": "donut", "putzbot": "orb"}[b.kind]); b._helfer(2); await idle(66); await snap("b%d_reihe" % li, 3)
	while b.state == "jump": await idle(1)
	RenderingServer.render_loop_enabled = false   # beim Warten nicht zeichnen (spart Zeit, braucht --fixed-fps)
	b.hp = 1; b.hit_boss()
	while not L.flag(b.flag):
		await idle(1); for i in 2: Inp.virt[i] = {"x": 0.0, "y": 0.0, "jump": Engine.get_process_frames() % 6 < 3}
	await idle(60); L.cam.snap(); RenderingServer.render_loop_enabled = true; await idle(12); await snap("b%d_froh" % li, 3)
