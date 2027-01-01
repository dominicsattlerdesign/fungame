extends Node
## Bildschirmfotos: -- --fenster level=0 xs=8,45,68 [size]   oder  menu=main|char|options|album|shop|pause|summary|dialog|quiz
func arg(n: String, d := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with(n + "="): return a.get_slice("=", 1)
	return d
func snap(n: String, frames := 6):
	if arg("nur") != "" and not n.ends_with(arg("nur")): return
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
	RenderingServer.render_loop_enabled = false; get_viewport().msaa_3d = Viewport.MSAA_DISABLED; var li := int(arg("level", "0")); Game.data.level = li; ch.call(Game.LEVELS[li].scene); await idle(4); while Level.me == null or Level.me.players.size() < 2: await get_tree().process_frame
	var L := Level.me; for f in ["intro", "maus", "boss_intro"]: L.set_flag(f, true)
	await idle(20)
	if m == "boss": await _boss(L, li); get_tree().quit(); return
	if m == "gefahr": await _gefahr(L); get_tree().quit(); return
	if m == "fragen": await _fragen(L); get_tree().quit(); return
	var xs := arg("xs", "8")
	if m == "strecken": xs = ",".join(L.strecken.filter(func(S): return arg("art") == "" or S.art == arg("art")).map(_stellen))
	for q in xs.split(","):
		var x := float(q.get_slice(":", 0)); var y := L.ground_y(x) if not ":" in q else float(q.get_slice(":", 1)); if y < -900: y = 3.0
		for i in 2: L.players[i].warp(Vector3(x - 1.2 + i * 2.4, y + 0.1, 0)); L.players[i].inv = 0
		RenderingServer.render_loop_enabled = false; L.cam.snap(); await idle(int(arg("n", "50"))); if arg("nohint") != "": L.hud.hint_t = 0
		L.cam.snap()
		if m == "pause": L.hud.pause(); await idle(30)
		if m == "summary": L.hud.summary(li); await idle(40)
		if m == "shop": L.hud.shop(); await idle(30)
		await snap("l%d_%s%s" % [li + 1, q.replace(":", "_"), m], int(arg("f", "8")))
	get_tree().quit()

## Bosskampf und Verwandlung fotografieren: menu=boss level=2
func _boss(L: Level, li: int):
	print("Bosslevel bereit ", Time.get_ticks_msec(), " ", Engine.get_process_frames())
	var b: BossWelt = get_tree().get_nodes_in_group("entity").filter(func(n): return n is BossWelt)[0]; L.set_flag(b.flag + "_intro", true)
	if arg("nur") == "froh":   # direkt den geheilten Zustand zeigen, wie nach dem Neuladen
		L.set_flag(b.flag, true); b._freund(); for i in 2: L.players[i].warp(b.home + Vector3(0.5 - i * 1.6, 0.4, 0))
		await idle(25); L.cam.snap(); await idle(2); L.cam.snap(); L.hud.hint_t = 0; await snap("b%d_froh" % li, 3); return
	for i in 2: L.players[i].warp(b.home + Vector3(-5.0 - i * 2.0, 0.4, 0))
	RenderingServer.render_loop_enabled = false   # nur für die Bilder zeichnen; braucht --fixed-fps
	while b.state in ["wait", "intro"]: await idle(1)
	for p in L.players: p.inv = 999.0
	await idle(20); for c in L.hud.get_children(): for l in c.get_children(): if l is Label and l.text == L.title: l.queue_free()
	L.cam.snap(); await snap("b%d_gold" % li, 3); RenderingServer.render_loop_enabled = false; b.hp = 2; b.n_att = 2; b._reihe({"koenig": "mush_red", "krake": "tentakel", "trex": "brocken", "uhrmacher": "wecker", "kaiserin": "donut", "putzbot": "orb"}[b.kind]); b._helfer(2); await idle(66); await snap("b%d_reihe" % li, 3)
	while b.state == "jump": await idle(1)
	RenderingServer.render_loop_enabled = false   # beim Warten nicht zeichnen (spart Zeit, braucht --fixed-fps)
	b.hp = 1; b.hit_boss()
	while not L.flag(b.flag):
		if Engine.get_process_frames() % 240 == 0: print("warte ", b.state, " ", Time.get_ticks_msec(), " dialog ", L.dialog.active, " gd:1")
		await idle(1); for i in 2: Inp.virt[i] = {"x": 0.0, "y": 0.0, "jump": Engine.get_process_frames() % 6 < 3}
	await idle(60); L.cam.snap(); await snap("b%d_froh" % li, 3)

## zwei gute Fotostellen je Abschnitt; beim Parcours auf festen Steinen statt über dem Abgrund
func _stellen(S: Dictionary) -> String:
	if S.art == "lauf": var f: Array = S.weg.filter(func(t): return t[0] == "s"); return "%.1f:%.1f,%.1f:%.1f" % [f[0][1], f[0][2] + 0.1, f[-1][1], f[-1][2] + 0.1]
	return "%.1f:%.1f,%.1f:%.1f" % [lerpf(S.x, S.ende, 0.28), S.y, lerpf(S.x, S.ende, 0.68), S.y]

## Fragen mit den längsten Texten fotografieren und für alle Fragen prüfen, ob Karte und Schilder ganz im Bild liegen: menu=fragen level=4
func _fragen(L: Level):
	print("Bild Fragen bereit ", Time.get_ticks_msec())
	var g: QuizGate = get_tree().get_nodes_in_group("entity").filter(func(n): return n is QuizGate)[0]; var F: Array = Quiz.all.duplicate(); var bad := 0
	F.sort_custom(func(a, b): return a.frage.length() + "".join(a.antworten).length() * 2 > b.frage.length() + "".join(b.antworten).length() * 2)
	for k in 2: L.players[k].warp(g.global_position + Vector3(-8.5 + k * 1.5, 0.2, 0))
	await idle(20); for c in L.hud.get_children(): for l in c.get_children(): if l is Label and l.text == L.title: l.queue_free()
	L.cam.snap()
	if arg("bild") != "": F = [F[int(arg("bild"))], F[int(arg("bild")) + 1]]
	for n in F.size():
		g.q = F[n]; g.lesen = 99.0; for i in 3: g.labels[i].text = str(F[n].antworten[i])
		L.hud.quiz_show(F[n], g.asker, 1, 3); await idle(4); var R: Array = L.hud.signs.map(func(s): return s.get_global_rect()); R.append(L.hud.qz.get_global_rect()); var ok := true
		for i in 4:
			ok = ok and Rect2(0, 0, 1920, 1080).encloses(R[i])
			for j in i: ok = ok and not R[i].intersects(R[j])
		if not ok: bad += 1; print("ERROR Schild nicht ganz sichtbar: ", F[n].frage, R)
		if n in [0, 1]: L.cam.snap(); await snap("frage%d" % n, 4)
		L.hud.quiz_result(false, "Hoppla! Das war die Kitzeltür! " + str(F[n].get("tipp", ""))); await idle(2); if not Rect2(0, 0, 1920, 1080).encloses(L.hud.qz.get_global_rect()): bad += 1; print("ERROR Erklärung zu lang: ", F[n].frage)
	print("Bild ERGEBNIS Fragen: %d geprüft, %d Fehler" % [F.size(), bad])

## Gefahrenstrecke und Riesending in Bewegung fotografieren: menu=gefahr level=1
func _gefahr(L: Level):
	var E := get_tree().get_nodes_in_group("entity")
	for e in E:
		if e is Sturm and e.name.begins_with("Sturm"):
			for i in 2: L.players[i].warp(Vector3(e.global_position.x + e.laenge * 0.5 - i * 2.5, L.ground_y(e.global_position.x + e.laenge * 0.5 - i * 2.5) + 0.2, 0)); L.players[i].inv = 99.0
			L.cam.snap(); await idle(260 if e.art == "roll" else 185); for p in L.players: p.inv = 0
			L.hud.hint_t = 0; await snap("g%s_sturm" % arg("level"), 4)
		if e is Riesending and arg("nur") != "sturm":
			for i in 2: L.players[i].warp(e.home + Vector3(-5.0 - i * 2.5, 0.2, 0)); L.players[i].inv = 99.0
			L.cam.snap(); await idle(30); e.spark(null); for p in L.players: p.inv = 0
			await idle(8); L.cam.snap(); await snap("g%s_riese" % arg("level"), 4)
