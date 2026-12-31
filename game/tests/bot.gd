extends Node
## Automatischer Spieltest: steuert beide Figuren nur über virtuelle Eingaben (Inp.virt) durch ein komplettes Kapitel.
## Aufruf: godot --headless --fixed-fps 60 --path game res://tests/bot.tscn -- --fenster level=0 [cp=2] [easy]
class W:
	var p: Player; var i := 0; var q: Array = []; var hold := {}; var tap := {}; var jh := 0; var jc := 0; var c := {}; var st := 0
	func done() -> bool: return q.is_empty()
var w: Array = []
var fail := ""
var L: Level
var lvl_i := 0
var shots := false
var falls := 0
var t0 := 0

func arg(n: String, d := "") -> String:
	for a in OS.get_cmdline_user_args(): if a == n: return "1"
	for a in OS.get_cmdline_user_args(): if a.begins_with(n + "="): return a.get_slice("=", 1)
	return d
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS; process_physics_priority = -200; lvl_i = int(arg("level", "0")); Game.data = Game.fresh(); Game.settings.easy = arg("easy") != ""; Game.data.level = lvl_i; Game.data.checkpoint = int(arg("cp", "0")); if arg("tausch") != "": Game.data.roles = [1, 0]
	await get_tree().process_frame; if get_parent() == get_tree().root and get_tree().current_scene == self: get_tree().current_scene = null
	get_tree().change_scene_to_file(Game.LEVELS[lvl_i].scene); await get_tree().process_frame; await get_tree().process_frame; L = Level.me
	while L.players.size() < 2: await get_tree().process_frame
	for h in 2: var x := W.new(); x.p = L.players[Game.player_of(h)]; x.i = x.p.idx; w.append(x)
	t0 = Engine.get_physics_frames(); await [k1, k2, k3][lvl_i].call(int(arg("cp", "0")))
	print("ERGEBNIS Kapitel %d: %s  Zeit %.0f s  Münzen %d Sterne %d Karten %d Blasen %d" % [lvl_i + 1, "OK" if fail == "" else "FEHLER " + fail, (Engine.get_physics_frames() - t0) / 60.0, Game.data.coins, Game.data.stars, Game.data.karten.size(), falls]); get_tree().quit(0 if fail == "" else 1)
var was := [true, true]
func _physics_process(d):
	if w.size() < 2: return
	for x in w:
		if was[x.i] and not x.p.alive(): falls += 1; print("  Blase %s bei %.1f/%.1f" % [Game.HEROES[x.p.hero], x.p.global_position.x, x.p.global_position.y])
		was[x.i] = x.p.alive()
		var v := {"x": 0.0, "y": 0.0}
		if L.dialog.active: v.jump = Engine.get_physics_frames() % 6 < 3; Inp.virt[x.i] = v; continue
		if not x.q.is_empty(): _step(x, v, d)
		for a in x.tap.keys(): v[a] = true; x.tap[a] -= 1; if x.tap[a] <= 0: x.tap.erase(a)
		for a in x.hold: v[a] = x.hold[a]
		Inp.virt[x.i] = v
func ray(a: Vector3, b: Vector3, m := 5) -> bool: return not L.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, m)).is_empty()
func _step(x: W, v: Dictionary, d: float):
	var c = x.q[0]; var p := x.p; var pos := p.global_position
	if not p.alive(): return
	match c[0]:
		"go", "to":  # to: Ziel darf Callable sein (bewegte Plattform)
			var tx: float = c[1].call() if c[1] is Callable else c[1]; var dx := tx - pos.x; var s := signf(dx)
			if Game.data.done.has(L.level_id): x.q.pop_front(); return
			if absf(dx) < 0.3 and p.is_on_floor() and absf(p.velocity.x) < 9: x.q.pop_front(); return
			v.x = s * clampf(absf(dx) * 1.2, 0.35, 1.0); var fl := p.is_on_floor(); var wall := ray(pos + Vector3(0, 0.45, 0), pos + Vector3(s * 0.75, 0.45, 0), 1) or ray(pos + Vector3(0, 1.2, 0), pos + Vector3(s * 0.75, 1.2, 0), 1); var hole := not ray(pos + Vector3(s * 0.5, 0.5, 0), pos + Vector3(s * 0.5, -1.6, 0)); var under := ray(pos + Vector3(0, 0.3, 0), pos + Vector3(0, -7, 0))
			if x.jc > 0: x.jc -= 1
			for e in get_tree().get_nodes_in_group("hittable"):
				if e is Enemy and e.kind != "gross" and absf(e.global_position.y - pos.y) < (2.4 if p.hero == 0 else 1.4) and signf(e.global_position.x - pos.x) == s and absf(e.global_position.x - pos.x) < (3.4 if p.hero == 0 else 6.5):
					if absf(p.velocity.x) < 0.5 and p.facing != s: v.x = s * 0.3
					else: v.x = 0.0
					v.attack = Engine.get_physics_frames() % 30 < 4
			if fl and x.jc <= 0 and absf(dx) > 0.5 and (wall or hole): x.jh = 24; x.jc = 30
			elif not fl and x.jc <= 0 and x.jh <= 0 and p.jumps < 2 and p.velocity.y < -1.0 and (wall or not under or c.size() > 2): x.jh = 24; x.jc = 40
			if p.hero == 1 and not fl and x.jh <= 0 and x.jc <= 0 and p.velocity.y < -1 and p.jumps >= 2 and not under: x.jh = 2
			if x.jh > 0: x.jh -= 1; v.jump = true
		"hop":  # gezielter Sprung auf Ziel (x als Callable oder Zahl, y)
			var tx: float = c[1].call() if c[1] is Callable else c[1]; var dx := tx - pos.x; x.st += 1
			if x.st > 6 and p.is_on_floor() and absf(dx) < c[3] if c.size() > 3 else x.st > 6 and p.is_on_floor() and absf(dx) < 1.3: x.st = 0; x.jh = 0; x.q.pop_front(); return
			if x.st > 6 and p.is_on_floor(): x.st = 0; return
			var rt := absf(dx) / 7.0; v.x = signf(dx) * clampf(absf(dx) * 0.9, 0.0, 1.0)
			if x.st < 24: v.jump = x.st > 1
			elif x.st < 26: v.jump = false
			elif p.jumps < 2 and p.velocity.y < 1 and (pos.y < c[2] + 0.9 or absf(dx) > 3.0): x.jh = 22
			if x.jh > 0: x.jh -= 1; v.jump = true
			elif p.hero == 1 and p.jumps >= 2 and p.velocity.y < -2 and absf(dx) > 1.2: v.jump = true
		"wait": if c[1].call(): x.q.pop_front()
		"tap": x.tap[c[1]] = 3; x.q[0] = ["frames", 6]
		"frames": c[1] -= 1; if c[1] <= 0: x.q.pop_front()
		"hold":  # Aktion halten bis Bedingung, optional Achse
			x.st += 1; if c[2].call(): x.st = 0; x.q.pop_front(); return
			if x.st > 2: v[c[1]] = true
			if c.size() > 3: var a: Vector2 = c[3].call(); v.x = a.x; v.y = a.y
		"axis":
			if c[2].call(): x.q.pop_front(); return
			v.x = c[1].x; v.y = c[1].y
		"do": c[1].call(); x.q.pop_front()
func run(a: Array, b: Array, name_: String, limit := 40.0):
	if fail != "": return
	w[0].q = a.duplicate(true); w[1].q = b.duplicate(true); w[0].st = 0; w[1].st = 0; var f := Engine.get_physics_frames()
	while not (w[0].done() and w[1].done()):
		await get_tree().physics_frame
		if Engine.get_physics_frames() - f > limit * 60: fail = "%s: Mika %s q=%s mode=%s | Luma %s q=%s mode=%s" % [name_, w[0].p.global_position, str(w[0].q[0]) if w[0].q else "-", w[0].p.mode, w[1].p.global_position, str(w[1].q[0]) if w[1].q else "-", w[1].p.mode]; return
	print("ok  %-34s %.1f s" % [name_, (Engine.get_physics_frames() - f) / 60.0])
func check(c: bool, n: String):
	if fail != "": return
	if c: print("ok  prüfe " + n)
	else: fail = "Prüfung " + n
func go(x) -> Array: return ["go", x]
func hop(x, y := 0.0, tol := 1.3) -> Array: return ["hop", x, y, tol]
func fl(n: String) -> Callable: return func(): return L.flag(n)
func ent(n: String) -> Node3D: return L.find_child(n, true, false)
func quiz(n: String, wrong := true):
	var z: QuizGate = ent(n)
	for k in 200:
		if fail != "" or z.done(): break
		while not z.done() and (z.busy or z.q.is_empty() or L.cut): await get_tree().physics_frame
		if z.done(): break
		var a: int = int(z.q.richtig); if wrong: a = (a + 1) % 3; wrong = false
		var x: float = z.global_position.x + z.off(a).x; var c := func(): return z.busy or z.done()
		if z.style == "teich": await run([hop(x - 0.4, z.global_position.y, 0.9), ["wait", c]], [hop(x + 0.4, z.global_position.y, 0.9), ["wait", c]], "Quizfrage " + str(z.n + 1), 25)
		else: await run([go(x - 0.4), ["wait", c]], [go(x + 0.4), ["wait", c]], "Quizfrage " + str(z.n + 1), 25)
	check(z.done(), "Quiz gelöst")
func plat(n: String) -> Callable: var m: Mover = ent(n); return func(): return m.b.global_position.x
func near_plat(n: String, i: int, r: float) -> Callable: var m: Mover = ent(n); return func(): return absf(m.b.global_position.x - w[i].p.global_position.x) < r

func k1(cp: int):
	if cp < 1:
		await run([go(13.0)], [go(12.0)], "Begrüßung", 90); await run([["wait", fl("intro")]], [], "Dialog Eule", 60)
		await run([go(28), go(38)], [go(27), go(37)], "Fluss"); await run([go(50)], [go(46)], "Pilze", 60)
		var s: PushStone = ent("Schiebestein1"); await run([["axis", Vector2(1, 0), func(): return s.global_position.x > 58.9]], [], "Stein schieben", 20)
		await run([go(56.0), hop(59.0, 2.2, 0.6), hop(61.5, 5.6), go(66.5)], [["wait", func(): return w[0].p.global_position.x > 60.5], go(56.5), hop(59.0, 2.2, 0.6), hop(61.5, 5.6), go(68)], "Wand", 40)
	if cp < 2:
		if cp == 1: await run([go(66.5)], [go(68)], "Start")
		await run([["wait", fl("tor1")]], [["wait", fl("platte1")], go(75.4), ["tap", "ability"]], "Rätsel 1: Platte + Kristall"); await run([go(78.0)], [go(79.0)], "Tor offen")
		await run([["tap", "bumper"]], [["wait", func(): return w[1].p.velocity.y > 12], ["wait", func(): return w[1].p.velocity.y < 2], ["hold", "jump", func(): return Game.data.stars > 0, func(): return Vector2(signf(80.0 - w[1].p.global_position.x) * 0.4, 0)]], "Stern per Räuberleiter", 12)
		await run([go(83.2), ["frames", 10], ["tap", "attack"], ["frames", 40], ["tap", "attack"], ["frames", 60]], [go(80)], "Rissfels"); await run([go(89), ["tap", "interact"], ["wait", fl("fuchs")]], [go(88)], "Fuchs", 30)
		await run([go(103.2)], [go(102.4)], "Hang"); await run([], [["tap", "bumper"], ["frames", 30]], "Zauberlicht")
		for i in 2: var a := [["wait", near_plat("Plattform1", i, 5.2)], hop(plat("Plattform1"), -4.0), ["wait", func(): return ent("Plattform1").b.global_position.x > 110.5], hop(116.2, -1.6), hop(121.4, -1.2, 9.0), ["wait", func(): return w[i].p.velocity.y > 10 or w[i].p.is_on_floor()], ["to", 128.0]]; await run(a if i == 0 else [], a if i == 1 else [], "See " + Game.HEROES[i], 60)
	if cp < 3:
		await run([go(131)], [go(130), ["tap", "bumper"], ["frames", 30]], "Ufer", 30); await run([go(133.4), ["tap", "interact"], ["frames", 60]], [], "Versteckte Truhe"); check(Game.data.gems >= 2, "Truhe geöffnet"); await run([go(141)], [go(142)], "Quiztüren"); await quiz("Quiztueren1"); await run([go(154.6)], [go(154)], "Quiztor")
	await run([go(163)], [go(156), ["tap", "ability"], ["frames", 20]], "Strahl"); check(ent("Lichtbruecke1").on_t > 0, "Strahl an"); await run([["hold", "interact", fl("bruecke1"), func(): return Vector2(0.5, 0)]], [], "Rätsel: Spiegel drehen", 25)
	await run([["frames", 200], go(192.6)], [["frames", 200], go(193.4)], "Lichtbrücke & Portal", 40); await run([["wait", func(): return Game.data.done.has("wald1")]], [], "Kapitelende", 10)

func k2(cp: int):
	if cp < 1:
		var both := []
		for i in 2:
			var a := [go(16.5 - i * 0.8), hop(24, 1), go(26), ["wait", func(): return ent("Plattform1").b.global_position.y < 2.4], hop(30.5, 1.8), ["wait", func(): return ent("Plattform1").b.global_position.y > 3.6], hop(36, 3.6), go(38.7), ["wait", near_plat("Plattform2", i, 5.0)], hop(plat("Plattform2"), 3.4), ["wait", func(): return ent("Plattform2").b.global_position.x > 45.6], hop(51, 2)]
			both.append(a)
		await run(both[0], both[1], "Felsenweg", 60)
	if cp < 2:
		var k: CrankLift = ent("Kurbelaufzug1"); await run([go(61.5), ["wait", func(): return absf(w[1].p.global_position.x - 66.7) < 0.8], ["hold", "interact", fl("lift_auto")]], [go(66.7), ["wait", func(): return w[1].p.global_position.y > 10.8], hop(71.5, 11), ["tap", "ability"]], "Rätsel: Kurbelaufzug", 40)
		await run([["wait", func(): return k.b.position.y < 0.2], go(66.7), ["wait", func(): return w[0].p.global_position.y > 10.8], hop(71.5, 11)], [], "Mika fährt", 40); await run([go(83.5)], [go(82.5)], "Hochebene", 30); await run([hop(87.1, 11, 1.0)], [], "Teich 1"); await run([], [hop(87.1, 11, 1.2)], "Teich 2"); await quiz("Quizteich1"); await run([hop(93.9, 11, 1.2), hop(97.6, 11), go(102)], [hop(93.9, 11, 1.2), hop(97.6, 11), go(103)], "Quiztor", 40)
	if cp < 3:
		await run([go(110.7), ["wait", func(): return ent("Zauberpflanze1").k > 0.95], ["axis", Vector2(0, 1), func(): return w[0].p.mode != "climb" and w[0].p.global_position.y > 17.5], go(115.5), ["tap", "interact"], ["frames", 30]], [go(108.8), ["hold", "ability", fl("hebel2")]], "Rätsel: Pflanze & Hebel", 50); await run([go(120)], [go(110.7), ["axis", Vector2(0, 1), func(): return w[1].p.mode != "climb" and w[1].p.global_position.y > 17.5], go(119)], "Luma klettert", 30); await run([], [["tap", "ability"], ["frames", 14]], "Wolke"); await run([go(135)], [go(134)], "Zugbrücke", 30)
	if cp < 4: await run([["to", 215.0]], [["to", 214.0]], "Verfolgungsjagd", 80); await run([["wait", fl("nuss")]], [["wait", fl("nuss")]], "Nuss geplatzt", 20)
	await run([go(221), ["tap", "interact"], ["wait", fl("schnecke")]], [go(219)], "Schnecke", 40); await run([go(225)], [go(229), ["tap", "bumper"], ["frames", 20]], "Stiller See"); await run([go(240.6)], [go(241.4)], "Portal", 40); await run([["wait", func(): return Game.data.done.has("wald2")]], [], "Kapitelende", 10)

func k3(cp: int):
	if cp < 1:
		await run([go(20.6), ["tap", "interact"], ["wait", fl("frosch")]], [go(12.4), ["tap", "bumper"], ["frames", 50], go(18)], "Frosch & Farn", 50); check(Game.data.pflanzen.has("funkelfarn"), "Funkelfarn")
		await run([go(24.3), hop(27.5, 2.6), hop(31, 5.0), ["frames", 10]], [go(22)], "Mondglocke", 25); check(Game.data.pflanzen.has("glockenblume"), "Mondglocke")
		await run([go(58), hop(60, 2.4, 9), ["wait", func(): return w[0].p.velocity.y > 10], ["to", 64.0]], [go(46)], "Sonnenauge", 30); check(Game.data.pflanzen.has("sonnenauge"), "Sonnenauge")
		await run([go(48), ["tap", "interact"], ["wait", fl("igel_fertig")]], [go(47)], "Igelina", 60); check(Game.data.costumes.has("m3"), "Kostüm")
		Game.data.coins += 100; await run([go(34.6), ["tap", "interact"], ["frames", 30], ["wait", func(): return L.hud.busy]], [], "Laden", 40); var s: Shop = L.hud.find_children("*", "Shop", true, false)[0] if fail == "" else null
		if s: await s.pick("m1"); check(Game.data.wear[0] == "m1", "Kostüm gekauft"); s.close(); for i in 40: await get_tree().physics_frame
		check(not L.hud.busy, "Laden zu"); await run([go(72)], [go(73)], "Dorfende", 30)
	if cp < 2:
		var z: SymbolPuzzle = ent("Symbolraetsel1"); await run([go(82)], [go(83)], "Symbole"); await run([], [["tap", "bumper"], ["frames", 30]], "Wandbild"); check(z.show_t > 0, "Wandbild sichtbar")
		for o in z.order:
			var x: float = z.nodes[o].global_position.x
			if z.kinds[o] == 0: await run([go(x), ["frames", 8], ["tap", "attack"], ["frames", 15]], [], "Trommel")
			else: await run([], [go(x), ["frames", 8], ["tap", "ability"], ["frames", 15]], "Glocke")
		check(L.flag("symbole"), "Rätsel: Symbole"); await run([go(97)], [go(98)], "Tor")
	if cp < 3:
		var e = ent("Kreatur1"); var gone := func(): return L.flag("schleim_weg"); var T := func(i, off): return Vector2(clampf((e.global_position.x + off - w[i].p.global_position.x), -1, 1), 0) if is_instance_valid(e) else Vector2.ZERO
		for k in 12:
			if gone.call() or fail != "": break
			await run([], [["axis", Vector2(0, 0), func(): return true], ["go", func(): return clampf(e.global_position.x - 6.5, 95, 113) if is_instance_valid(e) else 100.0], ["axis", Vector2(0.5, 0), func(): return w[1].p.facing > 0], ["tap", "attack"], ["frames", 40]], "Einfrieren %d s=%.1f l=%.1f f=%d" % [k, e.global_position.x if is_instance_valid(e) else 0.0, w[1].p.global_position.x, w[1].p.facing], 15)
			if is_instance_valid(e) and e.frozen: await run([["go", func(): return e.global_position.x - 2.6 if is_instance_valid(e) else 100.0], ["axis", Vector2(0.5, 0), func(): return w[0].p.facing > 0], ["frames", 4], ["tap", "attack"], ["frames", 35]], [], "Schlag %d" % (e.hp if is_instance_valid(e) else 0), 15)
		check(gone.call(), "Riesenschleim besiegt"); await run([go(119)], [go(120)], "Tor 2", 30)
	if cp < 4:
		var c: TeamCannon = ent("Teamkanone1")
		for a in [30.0, 40.5, 27.0, 32.0, 34.0, 25.0, 42.0, 29.0]:
			if L.flag("kanone") or fail != "": break
			await run([go(126), ["hold", "interact", func(): return absf(c.ang - a) < 0.4 and c.charge >= 1.0 and c.ball == null, func(): return Vector2(0, clampf((a - c.ang), -1, 1) if absf(c.ang - a) >= 0.4 else 0.0)], ["do", func(): w[0].hold = {"interact": true}], ["tap", "attack"], ["frames", 10], ["wait", func(): return c.ball == null], ["do", func(): w[0].hold = {}]], [go(121.8), ["hold", "ability", func(): return c.charge >= 1.0]], "Schuss %.0f Grad" % a, 30)
		check(L.flag("kanone"), "Rätsel: Teamkanone"); w[0].hold = {}; await run([["frames", 90], go(158.5)], [["frames", 90], go(157.5)], "Zugbrücken", 40)
	await run([go(177)], [go(176)], "Arena", 60)
	var b: BossKing = ent("Koenig1"); var over := fl("koenig"); var fr := Engine.get_physics_frames()
	while not over.call() and fail == "":
		await get_tree().physics_frame
		if Engine.get_physics_frames() - fr > 200 * 60: fail = "König nicht besiegt, hp %d" % b.hp
		if b.state == "wait" and not L.cut: for x in w: if x.q.is_empty(): x.q = [go(177.5 - x.p.hero)]
		for x in w:
			x.hold = {}; if L.cut or not x.p.alive() or b.state in ["wait", "done", "intro"]: continue
			x.q = []; var dx: float = b.global_position.x - x.p.global_position.x; var h := {}; var danger: bool = b.waves.any(func(a): return absf(a.n.global_position.x - x.p.global_position.x) < 2.2) or (b.state == "jump" and absf(dx) < 3.4)
			if b.state == "dizzy" and x.p.hero == 0: h.x = signf(dx) if absf(dx) > 2.4 else 0.0; h.attack = absf(dx) < 3.2 and Engine.get_physics_frames() % 30 < 4
			else:
				var want := 6.0 if x.p.hero == 1 else 7.5; h.x = signf(dx) if absf(dx) > want + 1.5 else (-signf(dx) if absf(dx) < want - 2 else 0.0)
				if x.p.hero == 1 and h.x == 0.0 and b.state in ["idle", "jump"]: h.x = signf(dx) * 0.2; h.attack = Engine.get_physics_frames() % 40 < 4
			h.jump = danger and Engine.get_physics_frames() % 40 < 26; x.hold = h
	for x in w: x.hold = {}
	check(over.call(), "König Grummelpilz"); check(Game.data.costumes.has("m4"), "Belohnung"); await run([go(212.6)], [go(213.4)], "Endportal", 60); await run([["wait", func(): return Game.data.done.has("wald3")]], [], "Kapitelende", 10)
