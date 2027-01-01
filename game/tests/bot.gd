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
var cp0 := 0
var bis := 99   ## nur bis zu diesem Speicherpunkt testen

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
	t0 = Engine.get_physics_frames(); cp0 = int(arg("cp", "0")); bis = int(arg("bis", "99")); await [k1, k2, k3, k4, k5, k6, k7, k8, k9, k10, k11, k12, k13][lvl_i].call(cp0)
	print("ERGEBNIS Kapitel %d: %s  Zeit %.0f s  Münzen %d Sterne %d Karten %d Blasen %d" % [lvl_i + 1, "OK" if fail == "" else "FEHLER " + fail, (Engine.get_physics_frames() - t0) / 60.0, Game.data.coins, Game.data.stars, Game.data.karten.size(), falls]); get_tree().quit(0 if fail == "" else 1)
var was := [true, true]
func _physics_process(d):
	if w.size() < 2: return
	if arg("spur") != "" and Engine.get_physics_frames() % 10 == 0: var q: Player = w[int(arg("spur")) - 1].p; print("%.2f M %.1f/%.1f v%.1f/%.1f fl%s j%d %s" % [Engine.get_physics_frames() / 60.0, q.global_position.x, q.global_position.y, q.velocity.x, q.velocity.y, q.is_on_floor(), q.jumps, str(w[int(arg("spur")) - 1].q[0]).left(24) if w[int(arg("spur")) - 1].q else "-"])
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
## Feste Plattformen: von welcher Stelle neben der Zielplattform kann man hochspringen? NAN = Weg nach oben ist frei
func seite(p: Player, tx: float, ty: float) -> float:
	var pos := p.global_position; if ty < pos.y + 0.7: return NAN
	for q in get_tree().get_nodes_in_group("oneway"):
		if not q.has_meta("fest") or q.collision_layer == 0 or absf(q.global_position.x - tx) > 1.6 or absf(q.get_meta("top").call() - ty) > 0.6: continue
		var b: float = q.get_meta("fest")[0] / 2 + 0.62; if absf(q.global_position.x - pos.x) > b - 0.08: return NAN
		var li: float = q.global_position.x - b; var re: float = q.global_position.x + b; var ord := [li, re] if pos.x < q.global_position.x else [re, li]
		if not p.is_on_floor(): return ord[0]
		for k in ord: if ray(Vector3(k, pos.y + 0.5, 0), Vector3(k, pos.y - 0.6, 0)): return k
		return ord[0]
	return NAN
func _step(x: W, v: Dictionary, d: float):
	var c = x.q[0]; var p := x.p; var pos := p.global_position
	if not p.alive(): return
	match c[0]:
		"go", "to":  # to: Ziel darf Callable sein (bewegte Plattform)
			var tx: float = c[1].call() if c[1] is Callable else c[1]; var dx := tx - pos.x; var s := signf(dx)
			if Game.data.done.has(L.level_id): x.q.pop_front(); return
			if absf(dx) < 0.3 and p.is_on_floor() and absf(p.velocity.x) < 9: x.q.pop_front(); return
			v.x = s * clampf(absf(dx) * 1.2, 0.35, 1.0); var fl := p.is_on_floor(); var wall := ray(pos + Vector3(0, 0.45 * p.gdir, 0), pos + Vector3(s * 0.75, 0.45 * p.gdir, 0), 1) or ray(pos + Vector3(0, 1.2 * p.gdir, 0), pos + Vector3(s * 0.75, 1.2 * p.gdir, 0), 1); var hole := not ray(pos + Vector3(s * 0.5, 0.5 * p.gdir, 0), pos + Vector3(s * 0.5, -1.6 * p.gdir, 0)); var under := ray(pos + Vector3(0, 0.3 * p.gdir, 0), pos + Vector3(0, -7 * p.gdir, 0))
			if x.jc > 0: x.jc -= 1
			for e in get_tree().get_nodes_in_group("hittable"):
				if e is Enemy and e.kind != "gross" and absf(e.global_position.y - pos.y) < (2.4 if p.hero == 0 else 1.4) and signf(e.global_position.x - pos.x) == s and absf(e.global_position.x - pos.x) < (3.4 if p.hero == 0 else 6.5):
					if absf(p.velocity.x) < 0.5 and p.facing != s: v.x = s * 0.3
					else: v.x = 0.0
					v.attack = Engine.get_physics_frames() % 30 < 4
			for e in get_tree().get_nodes_in_group("hittable"):   # Rollendes: kleine Dinger überspringen, große vereisen und zerschlagen
				if e is Rollding:
					var ab: float = (e.global_position.x - pos.x) * s
					if p.hero == 1 and ab > 0 and ab < 9.0 and e.halt <= 0: v.attack = Engine.get_physics_frames() % 30 < 4
					elif p.hero == 0 and ab > 0 and ab < e.r + 1.9 and (not e.gross or e.halt > 0): v.attack = Engine.get_physics_frames() % 20 < 4
					elif ab > 0 and ab < e.r + 2.6 and fl: x.jh = 22
			if fl and x.jc <= 0 and absf(dx) > 0.5 and (wall or hole): x.jh = 24; x.jc = 30
			elif not fl and x.jc <= 0 and x.jh <= 0 and p.jumps < 2 and p.velocity.y * p.gdir < -1.0 and (wall or not under or c.size() > 2): x.jh = 24; x.jc = 40
			if p.hero == 1 and not fl and x.jh <= 0 and x.jc <= 0 and p.velocity.y * p.gdir < -1 and p.jumps >= 2 and not under: x.jh = 2
			if x.jh > 0: x.jh -= 1; v.jump = true
			if p.ride and ray(pos + Vector3(0, 1.0, 0), pos + Vector3(s * 3.5, 1.0, 0), 1): v.attack = Engine.get_physics_frames() % 30 < 4
		"mit":  # auf der Plattform mitfahren und an der richtigen Stelle hochspringen
			x.st += 1; if c[3].call() or x.st > 1100: x.st = 0; x.q.pop_front(); return
			v.x = clampf(c[1].call() - pos.x, -1, 1); if absf(pos.x - c[2]) < 0.5 and p.is_on_floor(): x.jh = 22
			if x.jh > 0: x.jh -= 1; v.jump = true
		"drop":  # ohne zu springen gehen, bis man unten steht
			if p.is_on_floor() and pos.y < c[2] + 0.7: x.q.pop_front(); return
			v.x = signf(c[1] - pos.x) if absf(c[1] - pos.x) > 0.3 else 0.0; x.st += 1; if x.st % 120 > 100: v.jump = true
		"hop":  # gezielter Sprung auf Ziel (x als Callable oder Zahl, y)
			var tx: float = c[1].call() if c[1] is Callable else c[1]; var dx := tx - pos.x; var nb := seite(p, tx, c[2])
			if x.st == 0 and p.is_on_floor() and not is_nan(nb) and absf(nb - pos.x) > 0.12: v.x = clampf((nb - pos.x) * 2.0, -1, 1); return
			x.st += 1
			if x.st > 6 and p.is_on_floor() and absf(dx) < c[3] if c.size() > 3 else x.st > 6 and p.is_on_floor() and absf(dx) < 1.3: x.st = 0; x.jh = 0; x.q.pop_front(); return
			if x.st > 6 and p.is_on_floor(): x.st = 0; return
			var rt := absf(dx) / 7.0; v.x = signf(dx) * clampf(absf(dx) * 0.9, 0.0, 1.0)
			if not is_nan(nb) and pos.y < c[2] - 0.05: v.x = clampf((nb - pos.x) * 3.0, -1, 1)
			if x.st < 24: v.jump = x.st > 1
			elif x.st < 26: v.jump = false
			elif p.jumps < 2 and p.velocity.y < 1 and (pos.y < c[2] - 0.1 or absf(dx) > 3.0): x.jh = 22
			if x.jh > 0: x.jh -= 1; v.jump = true
			elif p.hero == 1 and p.jumps >= 2 and p.velocity.y < -2 and absf(dx) > 1.2: v.jump = true
		"hopz":  # Sprung mit Abbruch: vom Ziel gelandet oder heruntergefallen
			var dx: float = c[1] - pos.x; var nb := seite(p, c[1], c[2])
			if x.st == 0 and p.is_on_floor() and not is_nan(nb) and absf(nb - pos.x) > 0.12: v.x = clampf((nb - pos.x) * 2.0, -1, 1); return
			x.st += 1
			if x.st > 8 and p.is_on_floor() and (absf(pos.y - c[2]) < 0.5 or x.st > 110): x.st = 0; x.jh = 0; x.q.pop_front(); return
			if x.st > 240: x.st = 0; x.q.pop_front(); return
			v.x = signf(dx) * clampf(absf(dx) * 1.1, 0.0, 1.0)
			if not is_nan(nb) and pos.y < c[2] - 0.05: v.x = clampf((nb - pos.x) * 3.0, -1, 1)
			if x.st < 24: v.jump = x.st > 1
			elif x.st > 26 and p.jumps < 2 and p.velocity.y < 1.5 and pos.y < c[2] - 0.1: x.jh = 24
			if x.jh > 0: x.jh -= 1; v.jump = true
		"leap":  # aus dem Wasser an Land springen
			x.st += 1; if p.is_on_floor() and not p.swim and pos.y > 0.5: x.st = 0; x.q.pop_front(); return
			v.x = clampf(c[1] - pos.x, -1, 1); v.y = 1.0; v.jump = x.st % 30 < 14
		"rauf":  # Ranke hochklettern
			if p.mode != "climb" and pos.y > c[1] - 0.2: x.q.pop_front(); return
			v.y = 1.0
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
		"sw":  # schwimmen zu (x, y)
			var z := Vector2(c[1] - pos.x, c[2] - pos.y); x.st += 1
			if Game.data.done.has(L.level_id) or z.length() < (c[3] if c.size() > 3 else 0.8): x.st = 0; x.q.pop_front(); return
			var n := z.normalized() * clampf(z.length(), 0.45, 1.0); v.x = n.x; v.y = n.y; if z.length() > 3.0: v.jump = x.st % 40 < 4
			for e in get_tree().get_nodes_in_group("hittable"):
				if e is Enemy and e.global_position.distance_to(pos) < (3.0 if p.hero == 0 else 6.0) and signf(e.global_position.x - pos.x) == signf(z.x): v.attack = x.st % 30 < 4; v.x *= 0.3; v.y = clampf(e.global_position.y - pos.y, -1, 1) * 0.6
		"stopp":  # Riesending: überspringen; Ida friert ein, Theo schlägt zu
			var R: Riesending = c[1]; if L.flag(R.flag): x.q.pop_front(); return
			var ab := R.global_position.x - pos.x; x.st += 1; if x.jc > 0: x.jc -= 1
			if R.state == "eis":
				if p.hero == 0: v.x = signf(ab) if absf(ab) > 2.5 else signf(ab) * 0.15; v.attack = absf(ab) < 3.0 and p.facing == signf(ab) and x.st % 24 < 4
			else:
				if p.is_on_floor() and x.jc <= 0 and absf(ab) < 4.4 and signf(R.v) == -signf(ab) and R.global_position.y < R.home.y + 1.0: x.jh = 24; x.jc = 60
				elif not p.is_on_floor() and x.jh <= 0 and p.jumps < 2 and p.velocity.y < 2.0: x.jh = 22
				if not p.is_on_floor(): v.x = signf(R.home.x - pos.x) if absf(ab) > 3.0 else -signf(R.v)
				elif p.hero == 1: v.x = signf(ab) * 0.15; v.attack = x.st % 32 < 4
			if x.jh > 0: x.jh -= 1; v.jump = true
		"boss": _boss(x, v)
		"luft":  # im Aufwind bleiben, bis Höhe c[2] erreicht ist
			if pos.y > c[2]: x.q.pop_front(); x.st = 1; return
			var dx: float = c[1] - pos.x; v.x = clampf(dx * 0.8, -1, 1); x.st += 1
			if p.is_on_floor(): v.jump = x.st % 40 > 4 and x.st % 40 < 28
			elif p.jumps < 2 and p.velocity.y < 0: v.jump = x.st % 20 < 8
		"wind":  # Ida: dicht hinter Theo bleiben
			var o := p.partner().global_position; if o.x > X(80.5) and pos.x > X(77): x.q.pop_front(); return
			v.x = clampf((o.x - 0.9 - pos.x) * 2.0, -1, 1)
		"rad":  # auf eine Gondel springen und oben wieder herunter
			var R: Riesenrad = c[1]; var c0 := R.global_position; x.st += 1
			if p.is_on_floor() and pos.x > c0.x + 1.2 and pos.y > c0.y + 1.8: x.st = 0; x.q.pop_front(); return
			var auf = null; for q in R.ps: if absf(q.global_position.x - pos.x) < 1.5 and absf(q.global_position.y - pos.y) < 0.35: auf = q
			if auf: v.x = clampf(auf.global_position.x - pos.x, -1, 1); x.jh = 0; return
			for q in R.ps: var z: Vector3 = q.global_position; if z.x < c0.x - 0.5 and z.y > pos.y - 1.4 and z.y < pos.y + 1.6 and absf(z.x - pos.x) < 5.5: 
				if p.is_on_floor(): x.jh = 22
				v.x = clampf(z.x - pos.x, -1, 1)
			if x.jh > 0: x.jh -= 1; v.jump = true
		"flip":  # auf ein Schwerefeld treten, bis die Schwerkraft umgedreht ist
			if p.gdir == c[2] and p.is_on_floor(): x.q.pop_front(); return
			var dx: float = c[1] - pos.x; if p.gdir == c[2]: return
			v.x = clampf(dx * 1.2, -1, 1); x.st += 1
			for e in get_tree().get_nodes_in_group("hittable"): if e is Enemy and absf(e.global_position.y - pos.y) < 2.6 and signf(e.global_position.x - pos.x) == signf(dx) and absf(e.global_position.x - pos.x) < (3.0 if p.hero == 0 else 6.0): v.attack = x.st % 30 < 4; v.x = 0.0 if p.facing == signf(dx) else signf(dx) * 0.4
			var s := signf(dx); if p.is_on_floor() and absf(dx) > 1.5 and ray(pos + Vector3(0, 0.45 * p.gdir, 0), pos + Vector3(s * 0.8, 0.45 * p.gdir, 0), 1): x.jh = 24
			if x.jh > 0: x.jh -= 1; v.jump = true
		"superp":  # Ida: auf dem Pudding stehen bleiben, bis Theo sie hochschleudert
			if p.velocity.y > 20: x.st = 0; x.q.pop_front(); return
			var dx: float = c[1] - pos.x; v.x = clampf(dx, -1, 1); v.y = -1.0; if absf(dx) > 1.0 and p.is_on_floor(): x.jh = 22
			if x.jh > 0: x.jh -= 1; v.jump = true; v.y = 0.0
		"bumm":  # Theo: hochspringen und Bodenschlag
			x.st += 1; if L.flag("aufzug"): x.st = 0; x.q.pop_front(); return
			var o := p.partner().global_position; v.x = clampf(X(63.2) - pos.x, -1, 1)
			if o.y < 9.5 and absf(o.x - X(64)) < 1.4 and x.st % 90 > 20: v.jump = x.st % 90 < 40; v.ability = x.st % 90 > 44 and x.st % 90 < 48
			else: v.y = -1.0
		"auflift":
			var b: Node3D = c[1].b; if p.is_on_floor() and absf(pos.y - b.global_position.y) < 0.4 and absf(pos.x - c[2]) < 1.2: x.q.pop_front(); return
			if b.global_position.y < 9.2 or absf(pos.x - c[2]) < 2.0: v.x = clampf(c[2] - pos.x, -1, 1); if p.is_on_floor() and b.global_position.y > pos.y + 0.3: x.jh = 20
			if x.jh > 0: x.jh -= 1; v.jump = true
		"uhr":  # eigenen Zeiger auf die verlangte Zeit drehen
			var U: Uhrraetsel = c[1]; if L.flag(U.flag): x.q.pop_front(); return
			v["interact" if p.hero == 0 else "ability"] = true; var z := U.ziel(); var df: int = (z[0] - U.h) if p.hero == 0 else (z[1] / 5 - U.mi); if df != 0: v.x = 1.0
		"sort":
			var M: Sortierer = c[1]; if M.phase == "zu": x.q.pop_front(); return
			x.st += 1; var s := 1.0 if M.d and M.d[2] == 1 else -1.0; var dran: bool = M.phase == "liegt" and M.d[3] == p.hero; var tx := M.global_position.x - s * (1.5 if p.hero == 0 else 3.2) if dran else M.global_position.x + (-3.4 if p.hero == 0 else 3.4); var dx := tx - pos.x
			if absf(dx) > 0.35: v.x = clampf(dx, -1, 1)
			elif dran: if p.facing != s: v.x = s * 0.35
			else: v.attack = x.st % 30 < 4
			if L.swim_y > -900.0: v.y = clampf(M.global_position.y + 0.5 - pos.y, -1, 1)
		"schlacht":
			if c[1].call(): x.q.pop_front(); return
			x.st += 1; var e = null; var best := 99.0
			for q in get_tree().get_nodes_in_group("hittable"): if q is Enemy and not q.dead and absf(q.global_position.y - pos.y) < 9 and absf(q.global_position.x - pos.x) < best: best = absf(q.global_position.x - pos.x); e = q
			if e == null: return
			var dx: float = e.global_position.x - pos.x; var s := signf(dx); var ab := (2.3 if e.kind == "gross" else 1.5) if p.hero == 0 else 4.5
			if p.hero == 0 and e.kind == "gross" and not e.frozen: ab = 5.5
			if absf(dx) > ab + 0.5: v.x = s * clampf(absf(dx) - ab, 0.4, 1)
			elif absf(dx) < ab - 1.0 and p.hero == 1: v.x = -s
			elif p.facing != s: v.x = s * 0.35
			if absf(dx) < ab + 1.2 and p.facing == s and not (p.hero == 1 and e.frozen): v.attack = x.st % 30 < 4
			if L.swim_y > -900.0: v.y = clampf(e.global_position.y - pos.y, -1, 1)
			elif p.hero == 0 and e.global_position.y - pos.y > 1.8 and absf(dx) < 2.2: v.jump = x.st % 60 < 20
		"riese":  # Riesenkreatur: Ida friert ein, Theo haut drauf
			var e = null; for q in get_tree().get_nodes_in_group("hittable"): if q is Enemy and q.kind == "gross": e = q
			x.st += 1; if e == null: x.q.pop_front(); return
			var dx: float = e.global_position.x - pos.x; var s := signf(dx)
			if p.hero == 1: v.x = s * 0.35 if p.facing != s else clampf(absf(dx) - 5.5, -1, 1) * s if absf(absf(dx) - 5.5) > 1.0 else 0.0; v.attack = not e.frozen and x.st % 34 < 4
			elif e.frozen and absf(dx) < 2.7: v.x = s * 0.3 if p.facing != s else 0.0; v.attack = x.st % 28 < 4
			else: v.x = clampf(absf(dx) - (2.4 if e.frozen else 6.0), -1, 1) * s
## Liegt auf dem Weg noch ein ungespielter Zusatzabschnitt, wird der Lauf davor geteilt und der Abschnitt zuerst gespielt
var gespielt := {}
func _xz(c: Array) -> float: return float(c[1]) if c[0] in ["go", "to", "hop", "sw", "luft", "flip", "hopz"] and not c[1] is Callable else NAN
func run(a: Array, b: Array, name_: String, limit := 40.0):
	if fail != "": return
	for n in L.strecken.size():
		var S: Dictionary = L.strecken[n]; if gespielt.has(n): continue
		if minf(w[0].p.global_position.x, w[1].p.global_position.x) > S.x + 6.0 and gespielt.size() == n and name_ != "": gespielt[n] = true; continue
		var schnitt := func(q: Array) -> int:
			for i in q.size(): if not is_nan(_xz(q[i])) and _xz(q[i]) > S.x + 0.5: return i
			return -1
		var ia: int = schnitt.call(a); var ib: int = schnitt.call(b); if ia < 0 and ib < 0: break
		while ia > 0 and a[ia - 1][0] == "wait": ia -= 1
		while ib > 0 and b[ib - 1][0] == "wait": ib -= 1
		var a1 := a.slice(0, ia) if ia >= 0 else a; var b1 := b.slice(0, ib) if ib >= 0 else b; if a1 or b1: await _run(a1, b1, name_ + " (vor Abschnitt)", limit)
		gespielt[n] = true; await abschnitt(n); a = a.slice(ia) if ia >= 0 else []; b = b.slice(ib) if ib >= 0 else []
	await _run(a, b, name_, limit)
func _run(a: Array, b: Array, name_: String, limit := 40.0):
	if fail != "": return
	w[0].q = a.duplicate(true); w[1].q = b.duplicate(true); w[0].st = 0; w[1].st = 0; var f := Engine.get_physics_frames()
	while not (w[0].done() and w[1].done()):
		await get_tree().physics_frame
		if Engine.get_physics_frames() - f > limit * 60: fail = "%s: Theo %s q=%s mode=%s | Ida %s q=%s mode=%s" % [name_, w[0].p.global_position, str(w[0].q[0]) if w[0].q else "-", w[0].p.mode, w[1].p.global_position, str(w[1].q[0]) if w[1].q else "-", w[1].p.mode]; return
	print("ok  %-34s %.1f s" % [name_, (Engine.get_physics_frames() - f) / 60.0])
func check(c: bool, n: String):
	if fail != "": return
	if c: print("ok  prüfe " + n)
	else: fail = "Prüfung " + n
## Alte Kapitelkoordinaten -> Welt (Kletterabschnitte schieben alles dahinter weiter und höher)
func X(x: float) -> float:
	var q := x
	for v in L.versatz: if x >= v.x - 0.001: q += v.y
	return q
func Y(x: float, y := 0.0) -> float:
	var q := y
	for v in L.versatz: if x >= v.x - 0.001: q += v.z
	return q
func xx(x): return x if x is Callable else X(x)
func go(x) -> Array: return ["go", xx(x)]
func to(x) -> Array: return ["to", xx(x)]
func luftz(x: float, y: float) -> Array: return ["luft", X(x), Y(x, y)]
func flipz(x: float, g: float) -> Array: return ["flip", X(x), g]
func hop(x, y := 0.0, tol := 1.3) -> Array: return ["hop", xx(x), y if x is Callable else Y(x, y), tol]
## Kletterabschnitt Nr. n mit beiden Figuren spielen
func klettern(n: int):
	if fail != "": return
	var S: Dictionary = L.steige[n]; var wg: Array = S.weg.duplicate(); if wg[-1][0] != "sw": wg.append(["s", S.ende + 1.8, S.oben])
	await weg_(wg, "%d" % (n + 1))
func weg_(wg: Array, nr: String):
	var i := 0; var versuch := 0; var start_ := minf(w[0].p.global_position.x, w[1].p.global_position.x); var runter := false
	while i < wg.size() and fail == "":
		var t: Array = wg[i]; var x: float = t[1]; var y: float = t[2]; var nm := "Klettern %s.%d %s" % [nr, i + 1, t[0]]; var h := func(o: float): return ["hop", x + o, y, 1.7]
		if runter: runter = false; await beide([["to", start_]], nm + " zurück", 30)
		match t[0]:
			"sw": await beide([["sw", x, y, 1.2]], nm, 60)
			"s":
				var zus: bool = i > 0 and wg[i - 1][0] == "t"; var an := []   # erst an die Kante laufen, dann springen
				if i > 0 and wg[i - 1][0] in ["s", "w", "b"] and absf(x - wg[i - 1][1]) > 5.6: an = [["to", wg[i - 1][1] + signf(x - wg[i - 1][1]) * 1.7]]
				await beide(([w8(func(): return w[0].p.is_on_floor() and w[1].p.is_on_floor())] if i == 0 or wg[i - 1][0] != "r" else []) + an + [h.call(0.0)], nm, 25, 0 if zus else 25)
			"t": var gr: int = t[3]; await beide([w8(func(): return fmod(Engine.get_physics_frames() / 180.0 + gr * 0.5, 1.0) < 0.1), h.call(0.0)], nm, 25)
			"r": await beide([["to", x], ["rauf", y + float(t[3])]], nm, 30)
			"m":
				var b: Node3D = ent(t[4]).b; var mv: Vector3 = ent(t[4]).travel; var px := func(): return b.global_position.x
				var a := [w8(func(): return b.global_position.y < y + 0.8 and absf(b.global_position.x - x) < 1.2), ["hop", px, y, 1.5]]
				if mv.y > 0: a.append(w8(func(): return b.global_position.y > y + mv.y - 0.7))
				if i + 1 < wg.size() and mv.y > 0: a.append(["hop", wg[i + 1][1], wg[i + 1][2], 1.7]); i += 1
				await beide(a, nm, 40)
			"p", "d":
				var z: Array = wg[i + 1]; i += 1; await beide(([["hop", x, y, 9.0]] if t[0] == "p" else [["luft", x, z[2] + 0.8]]) + [["hop", z[1], z[2], 1.7]], nm, 40)
			"w":
				for k in 5:
					if fail != "" or (w[0].p.global_position.y > y - 0.3 and w[1].p.global_position.y > y - 0.3): break
					var von: Array = wg[i - 1]; var r := signf(x - von[1]); var vx: float = von[1]; var vy: float = von[2]
					var rauf := [["hop", vx - r * 0.3, vy, 1.5]]; var ob := [w[0].p.global_position.y > y - 0.3, w[1].p.global_position.y > y - 0.3]
					await run([] if ob[0] else rauf, rauf, nm + " Stand", 30); await run([], [["axis", Vector2(r * 0.5, 0), func(): return w[1].p.facing == r], ["frames", 6], ["tap", "ability"], ["frames", 16]], nm + " Wolke", 10)
					var c = w[1].p.cloud; if not is_instance_valid(c): continue
					var cp_: Vector3 = c.global_position; var da := func(q: int): return func(): return not is_instance_valid(c) or w[q].p.is_on_floor()
					await run([] if ob[0] else [["hopz", cp_.x - 0.4, cp_.y], ["hopz", x, y]], [["hopz", cp_.x + 0.4, cp_.y], ["hopz", x, y]], nm, 14)
				check(w[0].p.global_position.y > y - 0.3 and w[1].p.global_position.y > y - 0.3, nm)
			"b":
				var von: Array = wg[i - 1]; var vx: float = von[1]; var vy: float = von[2]; var I: Player = w[1].p; var T_: Player = w[0].p; var ix := x - signf(x - vx) * 0.9
				for k in 6:
					if fail != "" or I.global_position.y > y - 0.3: break
					await run([["hop", vx, vy, 1.2], ["to", vx - 0.3]], [["hop", vx, vy, 1.2], ["to", vx + 0.5]], nm + " Stand", 25)
					await run([["tap", "bumper"]], [["wait", func(): return I.velocity.y > 12], ["wait", func(): return I.velocity.y < 1.5], ["hold", "jump", func(): return I.is_on_floor(), func(): return Vector2(clampf((ix - I.global_position.x) * 1.2, -1, 1), 0)]], nm + " Räuberleiter", 12)
				check(I.global_position.y > y - 0.3, nm); var lx: float = t[3]; var b: Node3D = ent(t[4]).b; await run([], [["to", x + 0.6], ["tap", "ability"], ["wait", fl(t[5])]], nm + " Kristall", 12)
				await run([w8(func(): return b.global_position.y < vy + 0.9), ["hop", lx, vy + 0.2, 1.2], w8(func(): return b.global_position.y > y - 0.5), ["hop", x, y, 1.7]], [], nm + " Aufzug", 60)
		i += 1
		if t[0] != "sw":   # heruntergefallen? Dann wie ein Kind: noch mal von unten
			var soll: float = wg[i - 1][2] - 0.9 if t[0] != "r" else y + float(t[3]) - 1.0
			if fail == "" and not (w[0].p.global_position.y > soll and w[1].p.global_position.y > soll):
				versuch += 1; print("  abgerutscht bei ", nm, " ", w[0].p.global_position, w[1].p.global_position)
				if versuch > 4: check(false, nm + " nach 5 Versuchen"); return
				i = 0; runter = true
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
		if z.style == "teich": await run([["hop", x - 0.4, z.global_position.y, 0.9], ["wait", c]], [["hop", x + 0.4, z.global_position.y, 0.9], ["wait", c]], "Quizfrage " + str(z.n + 1), 45)
		else: await run([["go", x - 0.4], ["wait", c]], [["go", x + 0.4], ["wait", c]], "Quizfrage " + str(z.n + 1), 45)
	check(z.done(), "Quiz gelöst")
func plat(n: String) -> Callable: var m: Mover = ent(n); return func(): return m.b.global_position.x
func near_plat(n: String, i: int, r: float) -> Callable: var m: Mover = ent(n); return func(): return absf(m.b.global_position.x - w[i].p.global_position.x) < r

## Zusatzabschnitte spielen
func abschnitt(n: int):
	if fail != "": return
	var S: Dictionary = L.strecken[n]; var X0: float = S.x; var Y0: float = S.y; var f0 := Engine.get_physics_frames(); print("— Abschnitt %d %s bei %.0f" % [n + 1, S.art, X0])
	if S.art != "schwimm" and Welt_() != "meer": await beide([["go", X0 + 1.8]], "Abschnitt", 30)
	match S.art:
		"sammeln":
			for z in S.zweige:
				var da := [["wait", fl(z.flag)]]; await beide([["drop", z.x + (4.0 if z.art != "fels" else -3.0), Y0]], "Herunter", 20)
				if z.weg: await beide([["to", float(z.weg[0][1]) - 2.6]], "Zweig " + z.art, 30)
				match z.art:
					"fels": await run([["to", z.x - 2.0], ["axis", Vector2(0.4, 0), func(): return w[0].p.facing > 0], ["tap", "attack"], ["frames", 45], ["tap", "attack"], ["frames", 45], ["tap", "attack"], ["frames", 60], ["to", z.x]] + da, [["to", z.x - 4.5]], "Fels", 25)
					"fahrt":
						await weg_(z.weg, "Z%d" % n); var mb: Node3D = ent(z.weg[1][4]).b; var mit := func(): return mb.global_position.x
						for k in 5: if fail == "" and not L.flag(z.flag): await run([["mit", mit, z.x, fl(z.flag)]], [], "Scherbe im Flug", 20)
					"leiter":
						var I: Player = w[1].p
						for k in 5:
							if fail != "" or L.flag(z.flag): break
							var vx: float = z.x - 2.5; await run([["to", vx - 0.3]], [["to", vx + 0.5]], "Räuberleiter Stand", 15); await run([["tap", "bumper"]], [["wait", func(): return I.velocity.y > 12], ["wait", func(): return I.velocity.y < 1.5], ["hold", "jump", func(): return I.is_on_floor(), func(): return Vector2(clampf(((z.x if I.global_position.y > z.y - 0.05 else vx + 0.2) - I.global_position.x) * 2.0, -1, 1), 0)]], "Räuberleiter", 12)
					_:
						await weg_(z.weg, "Z%d" % n); await beide([["to", z.x]], "Scherbe", 20)
						if z.art == "licht": await run([], [["tap", "bumper"], ["frames", 30]], "Zauberlicht"); await beide([["to", z.x + 1.0], ["to", z.x]], "Scherbe", 20)
				check(L.flag(z.flag), "Scherbe " + z.art)
		"wege":
			var U: float = S.oben; var m: String = S.n
			if Welt_() == "meer":
				await run([["sw", X0 + 15.4, Y0 + 0.6], w8(fl(m + "a")), ["sw", X0 + 21, Y0 + 0.5, 0.6], ["tap", "interact"], w8(fl(m + "b")), ["sw", X0 + 27.4, Y0 + 0.6], w8(fl(m + "c")), ["sw", X0 + 33, Y0 + 0.5, 0.6], ["tap", "interact"], w8(fl(m + "d")), ["sw", S.ende - 2, Y0 + 1]], [["sw", X0 + 7, U + 1.5], ["sw", X0 + 13, U + 0.5, 0.6], ["tap", "ability"], w8(fl(m + "b")), ["sw", X0 + 25, U + 0.5, 0.6], ["tap", "ability"], w8(fl(m + "d")), ["sw", X0 + 41, U + 1], ["sw", S.ende - 1.4, Y0 + 1]], "Getrennte Wege", 90); print("— Abschnitt %d fertig: %.0f s" % [n + 1, (Engine.get_physics_frames() - f0) / 60.0]); return
			for k in 6:
				if fail != "" or w[1].p.global_position.y > U - 0.5: break
				await run([], [["to", X0 + 3.0], ["hop", X0 + 6.0, Y0 + (U - Y0) * 0.5, 1.6], ["to", X0 + 7.0], ["hop", X0 + 11.0, U, 2.2]], "Ida klettert hinauf", 20)
			await run([["to", X0 + 15.4], w8(fl(m + "a")), ["to", X0 + 21], ["tap", "interact"], w8(fl(m + "b")), ["to", X0 + 27.4], w8(fl(m + "c")), ["to", X0 + 33], ["tap", "interact"], w8(fl(m + "d")), ["to", S.ende - 2]], [["to", X0 + 13], ["tap", "ability"], w8(fl(m + "b")), ["to", X0 + 25], ["tap", "ability"], w8(fl(m + "d")), ["to", S.ende - 1.4]], "Getrennte Wege", 70)
		"sortieren": await run([["sort", ent(S.nr_name)]], [["sort", ent(S.nr_name)]], "Sortieren", 90); await beide([["to", S.ende - 2]], "Tor", 20)
		"arena": await beide([["to", X0 + 16]], "Arena betreten", 20); await run([["schlacht", fl(S.flag)]], [["schlacht", fl(S.flag)]], "Arena", 120); await beide([["to", S.ende - 2]], "Tor", 20)
		"stoppen": await run([["to", X0 + 15]], [["to", X0 + 12]], "Zum Riesending", 20); await run([["stopp", ent(S.nr_name)]], [["stopp", ent(S.nr_name)]], "Riesending stoppen", 120); await beide([["to", S.ende - 2]], "Tor", 20)
		"waage":
			var H: float = S.oben; var W_: Waage = ent(S.nr_name); var rx: float = W_.global_position.x + 2.8; var b := func(): return W_.b.global_position.y
			await run([["to", X0 + 4.5]], [["to", rx]], "Ida auf die Platte")
			for k in 5:
				if fail != "" or W_.k > 0.05: break
				await run([["to", X0 + 4.5], ["hop", X0 + 8.0, Y0 + 3.3, 1.6], ["hop", rx - 5.6, Y0 + 5.2, 1.2], ["frames", 20]], [], "Theo aufs Gegengewicht", 20)
			await run([w8(fl(S.flag))], [w8(func(): return w[1].p.global_position.y > H - 0.35), ["to", X0 + 23.4], ["tap", "ability"]], "Seilwaage", 60)
			await run([["to", rx - 2.5], w8(func(): return b.call() < Y0 + 0.08), ["to", rx], w8(func(): return w[0].p.global_position.y > H - 0.35), ["to", X0 + 24]], [["to", X0 + 25]], "Theo fährt", 60); await beide([["to", S.ende - 2]], "Abhang", 40)
		"lauf": await beide([["to", X0 + 6.0]], "Kante", 20); await weg_(S.weg + [["s", S.ende - 3.0, Y0]], "L%d" % n)
		"schwimm":
			for q in S.wege:
				if q[0] is String: await run([], [["tap", "bumper"], ["frames", 30]], "Zauberlicht")
				else: await beide([["sw", q[0], q[1], 0.9]], "Schwimmen", 40)
			for f_ in S.flaggen: check(L.flag(f_), "Scherbe " + f_)
			if S.flaggen: await beide([["sw", S.ende - 1.6, Y0 + 3.0]], "Lichttor", 30)
	if Welt_() == "meer" and S.art != "schwimm": pass
	print("— Abschnitt %d fertig: %.0f s" % [n + 1, (Engine.get_physics_frames() - f0) / 60.0])
func Welt_() -> String: return "meer" if L.swim_y > -900.0 else ""

func k1(cp: int):
	if cp < 1:
		await run([go(13.0)], [go(12.0)], "Begrüßung", 90); await run([["wait", fl("intro")]], [], "Dialog Eule", 60)
		await run([go(28), go(38)], [go(27), go(37)], "Fluss"); await run([go(50)], [go(46)], "Pilze", 60)
		var s: PushStone = ent("Schiebestein1"); await run([go(52.3)], [go(51.8)], "Vor dem Stein", 30); await run([["axis", Vector2(1, 0), func(): return s.global_position.x > X(58.9)]], [], "Stein schieben", 20)
		await run([go(56.0), hop(59.0, 2.2, 0.6), hop(61.5, 5.6), go(66.5)], [["wait", func(): return w[0].p.global_position.x > X(60.5)], go(56.5), hop(59.0, 2.2, 0.6), hop(61.5, 5.6), go(68)], "Wand", 40)
	if cp < 2:
		if cp == 1: await run([go(66.5)], [go(68)], "Start")
		await run([["wait", fl("tor1")]], [["wait", fl("platte1")], go(75.4), ["tap", "ability"]], "Rätsel 1: Platte + Kristall"); await run([go(78.0)], [go(79.0)], "Tor offen")
		await run([["tap", "bumper"]], [["wait", func(): return w[1].p.velocity.y > 12], ["wait", func(): return w[1].p.velocity.y < 2], ["hold", "jump", func(): return Game.data.stars > 0, func(): return Vector2(signf(X(80.0) - w[1].p.global_position.x) * 0.4, 0)]], "Stern per Räuberleiter", 12)
		await run([go(83.2), ["frames", 10], ["tap", "attack"], ["frames", 40], ["tap", "attack"], ["frames", 60]], [go(80)], "Rissfels"); await run([go(89), ["tap", "interact"], ["wait", fl("fuchs")]], [go(88)], "Fuchs", 30)
		await run([go(103.2)], [go(102.4)], "Hang"); await run([], [["tap", "bumper"], ["frames", 30]], "Zauberlicht")
		for i in 2: var a := [["wait", near_plat("Plattform1", i, 5.2)], hop(plat("Plattform1"), -4.0), ["wait", func(): return ent("Plattform1").b.global_position.x > X(110.5)], hop(116.2, -1.6), hop(121.4, -1.2, 9.0), ["wait", func(): return w[i].p.velocity.y > 10 or w[i].p.is_on_floor()], to(128.0)]; await run(a if i == 0 else [], a if i == 1 else [], "See " + Game.HEROES[i], 60)
	if cp < 3:
		await run([go(131)], [go(130), ["tap", "bumper"], ["frames", 30]], "Ufer", 30); await run([go(133.4), ["tap", "interact"], ["frames", 60]], [], "Versteckte Truhe"); check(Game.data.gems >= 2, "Truhe geöffnet"); await run([go(141)], [go(142)], "Quiztüren"); await quiz("Quiztueren1"); await run([go(149.4)], [go(148.6)], "Quiztor"); await klettern(0); await run([go(154.6)], [go(154)], "Gipfel")
	await run([go(163)], [go(156), ["tap", "ability"], ["frames", 20]], "Strahl"); check(ent("Lichtbruecke1").on_t > 0, "Strahl an"); await run([["hold", "interact", fl("bruecke1"), func(): return Vector2(0.5, 0)]], [], "Rätsel: Spiegel drehen", 25)
	await run([["frames", 200], go(192.6)], [["frames", 200], go(193.4)], "Lichtbrücke & Portal", 40); await run([["wait", func(): return Game.data.done.has("wald1")]], [], "Kapitelende", 10)

func k2(cp: int):
	if cp < 1:
		var both := []
		for i in 2:
			var a := [go(16.5 - i * 0.8), hop(24, 1), go(26), ["wait", func(): return ent("Plattform1").b.global_position.y < 2.4], hop(30.5, 1.8), ["wait", func(): return ent("Plattform1").b.global_position.y > 3.6], hop(36, 3.6), go(38.7), ["wait", near_plat("Plattform2", i, 5.0)], hop(plat("Plattform2"), 3.4), ["wait", func(): return ent("Plattform2").b.global_position.x > X(45.6)], hop(51, 2)]
			both.append(a)
		await run(both[0], both[1], "Felsenweg", 60)
	if cp < 2:
		var k: CrankLift = ent("Kurbelaufzug1"); await run([go(61.5), ["wait", func(): return absf(w[1].p.global_position.x - X(66.7)) < 0.8], ["hold", "interact", fl("lift_auto")]], [go(66.7), ["wait", func(): return w[1].p.global_position.y > 10.8], hop(71.5, 11), ["tap", "ability"]], "Rätsel: Kurbelaufzug", 40)
		await run([["wait", func(): return k.b.position.y < 0.2], go(66.7), ["wait", func(): return w[0].p.global_position.y > 10.8], hop(71.5, 11)], [], "Theo fährt", 40); await run([go(83.5)], [go(82.5)], "Hochebene", 30); await run([hop(87.1, 11, 1.0)], [], "Teich 1"); await run([], [hop(87.1, 11, 1.2)], "Teich 2"); await quiz("Quizteich1"); await run([hop(93.9, 11, 1.2), hop(97.6, 11), go(102)], [hop(93.9, 11, 1.2), hop(97.6, 11), go(103)], "Quiztor", 40)
	if cp < 3:
		await klettern(0); await run([go(110.7), ["wait", func(): return ent("Zauberpflanze1").k > 0.95], ["axis", Vector2(0, 1), func(): return w[0].p.mode != "climb" and w[0].p.global_position.y > Y(112, 17.5)], go(115.5), ["tap", "interact"], ["frames", 30]], [go(108.8), ["hold", "ability", fl("hebel2")]], "Rätsel: Pflanze & Hebel", 50); await run([go(120)], [go(110.7), ["axis", Vector2(0, 1), func(): return w[1].p.mode != "climb" and w[1].p.global_position.y > Y(112, 17.5)], go(119)], "Ida klettert", 30); await run([], [["tap", "ability"], ["frames", 14]], "Wolke"); await run([go(135)], [go(134)], "Zugbrücke", 30)
	if cp < 4: await run([to(215.0)], [to(214.0)], "Gefahrenstrecke", 80); await run([["wait", fl("sturm")]], [["wait", fl("sturm")]], "Hindurch", 20)
	await run([go(221), ["tap", "interact"], ["wait", fl("schnecke")]], [go(219)], "Schnecke", 40); await run([go(225)], [go(229), ["tap", "bumper"], ["frames", 20]], "Stiller See"); await run([go(240.6)], [go(241.4)], "Portal", 40); await run([["wait", func(): return Game.data.done.has("wald2")]], [], "Kapitelende", 10)

func k3(cp: int):
	if cp < 1:
		await run([go(20.6), ["tap", "interact"], ["wait", fl("frosch")]], [go(12.4), ["tap", "bumper"], ["frames", 50], go(18)], "Frosch & Farn", 50); check(Game.data.pflanzen.has("funkelfarn"), "Funkelfarn")
		await run([go(24.3), hop(27.5, 2.6), hop(31, 5.0), ["frames", 10]], [go(22)], "Mondglocke", 25); check(Game.data.pflanzen.has("glockenblume"), "Mondglocke")
		await run([go(58), hop(60, 2.4, 9), ["wait", func(): return w[0].p.velocity.y > 10], to(64.0)], [go(46)], "Sonnenauge", 30); check(Game.data.pflanzen.has("sonnenauge"), "Sonnenauge")
		await run([go(48), ["tap", "interact"], ["wait", fl("igel_fertig")]], [go(47)], "Igelina", 60); check(Game.data.costumes.has("m3"), "Kostüm")
		Game.data.coins += 100; await run([go(34.6), ["tap", "interact"], ["frames", 30], ["wait", func(): return L.hud.busy]], [], "Laden", 40); var s: Shop = L.hud.find_children("*", "Shop", true, false)[0] if fail == "" else null
		if s: await s.pick("m1"); check(Game.data.wear[0] == "m1", "Kostüm gekauft"); s.close(); for i in 40: await get_tree().physics_frame
		check(not L.hud.busy, "Laden zu"); await run([go(72)], [go(73)], "Dorfende", 30)
	if cp < 2:
		var z: SymbolPuzzle = ent("Symbolraetsel1"); await run([go(82)], [go(83)], "Symbole"); await run([], [["tap", "bumper"], ["frames", 30]], "Wandbild"); check(z.show_t > 0, "Wandbild sichtbar")
		for o in z.order:
			var x: float = z.nodes[o].global_position.x
			if z.kinds[o] == 0: await run([["go", x], ["frames", 8], ["tap", "attack"], ["frames", 15]], [], "Trommel")
			else: await run([], [["go", x], ["frames", 8], ["tap", "ability"], ["frames", 15]], "Glocke")
		check(L.flag("symbole"), "Rätsel: Symbole"); await run([go(97)], [go(98)], "Tor")
	if cp < 3:
		await beide([go(98)], "Nach dem Tor", 30); var e = L.find_children("Kreatur*", "", true, false).filter(func(q): return q is Enemy and q.kind == "gross")[0]; var gone := func(): return L.flag("schleim_weg"); var T := func(i, off): return Vector2(clampf((e.global_position.x + off - w[i].p.global_position.x), -1, 1), 0) if is_instance_valid(e) else Vector2.ZERO
		for k in 12:
			if gone.call() or fail != "": break
			await run([], [["axis", Vector2(0, 0), func(): return true], ["go", func(): return clampf(e.global_position.x - 6.5, X(95), X(113)) if is_instance_valid(e) else X(100.0)], ["axis", Vector2(0.5, 0), func(): return w[1].p.facing > 0], ["tap", "attack"], ["frames", 40]], "Einfrieren %d s=%.1f l=%.1f f=%d" % [k, e.global_position.x if is_instance_valid(e) else 0.0, w[1].p.global_position.x, w[1].p.facing], 15)
			if is_instance_valid(e) and e.frozen: await run([["go", func(): return e.global_position.x - 2.6 if is_instance_valid(e) else 100.0], ["axis", Vector2(0.5, 0), func(): return w[0].p.facing > 0], ["frames", 4], ["tap", "attack"], ["frames", 35]], [], "Schlag %d" % (e.hp if is_instance_valid(e) else 0), 15)
		check(gone.call(), "Riesenschleim besiegt"); await run([go(115.2)], [go(115.8)], "Tor 2", 30); await klettern(0); await run([go(119)], [go(120)], "Pilzberg", 30)
	if cp < 4:
		await kanone(); await run([["frames", 90], go(158.5)], [["frames", 90], go(157.5)], "Zugbrücken", 40)
	await run([go(175)], [go(174)], "Arena", 60)
	await kampf()
	check(Game.data.costumes.has("m4"), "Belohnung"); await run([go(212.6)], [go(213.4)], "Endportal", 60); await run([["wait", func(): return Game.data.done.has("wald3")]], [], "Kapitelende", 10)

## Spielt einen Bosskampf mit, reagiert auf Warnungen, Wellen und offene Phasen
func _boss(x: W, v: Dictionary):
	var b: BossWelt = BO; var p := x.p; var pos := p.global_position; var g := p.gdir; x.st += 1
	if b.state == "done" and L.flag(b.flag): x.q.pop_front(); return
	if L.cut or b.state in ["done", "intro"]: return
	if arg("log") != "" and x.st % 60 == 0 and p.hero == 0: print("t%d %s hp%d guard%d bx%.1f by%.1f | M %.1f/%.1f h%d | L %.1f/%.1f h%d | c%d w%d s%d" % [x.st / 60, b.state, b.hp, b.guard, b.global_position.x, b.global_position.y, pos.x, pos.y, p.hearts, p.partner().global_position.x, p.partner().global_position.y, p.partner().hearts, b.cols.size(), b.waves.size(), b.shots.size()])
	var sw := p.swim; var bx := b.global_position.x; var s := signf(bx - pos.x); var tx := bx - s * (4.5 if p.hero == 1 else 5.5); var ty := b.home.y + 0.3
	if b.state == "wait": tx = b.home.x - b.arena + 3.0
	elif p.hero == 0:
		if b.state == "dizzy":
			tx = bx - s * (1.4 if b.kind != "trex" else 1.8); ty = b.global_position.y + b.mid - 0.8
			if b.kind == "trex" and absf(tx - pos.x) < 1.0: v.interact = true; return
			if b.kind != "trex" and absf(bx - pos.x) < 2.6: v.attack = x.st % 28 < 4
		for k in b.kids: if is_instance_valid(k) and k.art == "wecker" and k.kalt > 0.6 and not k.flug: tx = k.global_position.x - signf(k.global_position.x - pos.x) * 1.0; if absf(k.global_position.x - pos.x) < 1.9: v.attack = x.st % 28 < 4
	else:
		if b.kind == "krake": v.bumper = b.state == "idle" and x.st % 50 < 4
		elif b.kind == "uhrmacher":
			for k in b.kids: if is_instance_valid(k) and k.kalt <= 0 and not k.flug: var ks := signf(k.global_position.x - pos.x); tx = k.global_position.x - ks * 4.0; if absf(k.global_position.x - pos.x) < 5.5: s = ks; v.attack = x.st % 34 < 4
		else: v.attack = b.state != "dizzy" and x.st % 34 < 4
		ty = b.global_position.y + b.mid - 0.9
	tx = clampf(tx, b.home.x - b.arena + 1.0, b.home.x + b.arena - 1.0); var dx := tx - pos.x
	if absf(dx) > 0.4: v.x = clampf(dx, -1, 1)
	elif p.facing != s: v.x = s * 0.35
	var sicher := func(q: float): return b.cols.all(func(c): return c.l > 2.0 or absf(c.n.global_position.x - q) > 1.75)
	if not sicher.call(pos.x):   # nächste Lücke zwischen den Warnkreisen
		for k in range(1, 40): 
			var q1: float = pos.x + k * 0.5; var q2: float = pos.x - k * 0.5; var ok1: bool = q1 < b.home.x + b.arena - 0.6 and sicher.call(q1); var ok2: bool = q2 > b.home.x - b.arena + 0.6 and sicher.call(q2)
			if ok1 or ok2: v.x = 1.0 if ok1 else -1.0; break
	elif not sicher.call(pos.x + signf(v.x) * 0.7): v.x = 0.0
	for e in b.gruppe: if is_instance_valid(e) and not e.dead and absf(e.global_position.y - pos.y) < 2.0 and absf(e.global_position.x - pos.x) < (2.4 if p.hero == 0 else 5.0): 
		if p.facing == signf(e.global_position.x - pos.x): v.attack = x.st % 30 < 4
		else: v.x = signf(e.global_position.x - pos.x) * 0.4
	for e in b.gruppe: if is_instance_valid(e) and not e.dead and absf(e.global_position.x - pos.x) < 1.5 and absf(e.global_position.y - pos.y) < 1.5: x.jh = 14 if x.jh <= 0 and p.is_on_floor() else x.jh
	if b.state == "jump" and absf(bx - pos.x) < 3.2: v.x = -s if absf(pos.x - s * 3.0 - b.home.x) < b.arena else s
	for a in b.waves: if a.l > 0 and a.oben == (g < 0) and signf(pos.x - a.n.global_position.x) == a.d and absf(pos.x - a.n.global_position.x) < 2.7: x.jh = 16 if x.jh <= 0 and p.is_on_floor() else x.jh
	if x.jh > 0: x.jh -= 1; v.jump = x.jh > 0
	if sw: v.y = clampf(ty - pos.y, -1, 1)
func teil(k: int) -> bool: return cp0 <= k and k < bis and fail == ""
func sw(x, y, r := 0.8) -> Array: return ["sw", X(x), Y(x, y), r]
func w8(f: Callable) -> Array: return ["wait", f]
func takte(x0: float, y: float, n: int, st := 3.5, erst := 0) -> Array:
	var o := []
	for i in n: var gr := (i + erst) % 2; o.append(w8(func(): return fmod(Engine.get_physics_frames() / 180.0 + gr * 0.5, 1.0) < 0.12)); o.append(hop(x0 + i * st, y, 1.0))
	return o
func ende(x: float, id: String, y := NAN):
	if is_nan(y): await run([go(x - 0.4)], [go(x + 0.4)], "Portal", 60)
	else: await run([sw(x - 0.4, y)], [sw(x + 0.4, y)], "Portal", 60)
	await run([w8(func(): return Game.data.done.has(id))], [], "Kapitelende", 12)
var BO: BossWelt
func kampf(): BO = get_tree().get_nodes_in_group("entity").filter(func(n): return n is BossWelt)[0]; var vx := BO.home.x - BO.arena - 1.0; await beide([["sw", vx, BO.home.y + 1.5]] if Welt_() == "meer" else [["to", vx]], "Zum Boss", 40); await run([["boss"]], [["boss"]], "Boss", 260); check(BO.freund != null and ResourceLoader.exists("res://art/sprites/%s_froh.png" % BO.kind), "Boss sieht geheilt aus")
func beide(a: Array, n: String, t := 40.0, versatz := 25): await run(a, [["frames", versatz]] + a, n, t)
func swquiz(n: String):
	var z: QuizGate = ent(n)
	for k in 60:
		if fail != "" or z.done(): break
		while not z.done() and (z.busy or z.q.is_empty() or L.cut): await get_tree().physics_frame
		if z.done(): break
		var a: int = int(z.q.richtig); if k == 0: a = (a + 1) % 3
		var x: float = z.global_position.x + z.off(a).x; var y := z.global_position.y + 0.3; var c := func(): return z.busy or z.done()
		await run([["sw", x - 0.4, y + 2.5], ["sw", x - 0.4, y, 0.5], w8(c)], [["sw", x + 0.4, y + 2.5], ["sw", x + 0.4, y, 0.5], w8(c)], "Quizfrage " + str(z.n + 1), 45)
	check(z.done(), "Quiz gelöst")
func perle(x: float, y: float): await run([sw(x + 0.6, y + 0.4, 0.5), w8(func(): return ent("Riesenmuschel1").k > 0.7), ["tap", "interact"]], [sw(x - 1.0, y + 0.4, 0.5), ["hold", "ability", fl("perle")]], "Riesenmuschel", 25)

func k4(_c):
	if teil(0): await run([go(9), go(14)], [go(8), go(13)], "Strand", 30); await beide([sw(20, -2.6), sw(23.5, -4.4), w8(fl("intro"))], "Kapitänin", 70); await beide([sw(30, -4.5), sw(39.5, -5.0), sw(47, -5.5), sw(52, -5)], "Riff", 60)
	if teil(1):
		await run([sw(57, -7.8, 0.5), ["hold", "interact", fl("strom_aus")]], [w8(fl("ventil")), sw(60, -5.8), sw(74.4, -6.6), ["frames", 10], ["tap", "ability"]], "Rätsel: Strömung", 40)
		await run([sw(70, -6), sw(79, -5), sw(92, -5.5), sw(99, -8)], [sw(81, -5.5), sw(92, -6), sw(98, -8)], "Garten", 60); await perle(102.5, -10.4); await beide([sw(106, -9), sw(113, -9.4)], "Tor", 20)
	var kpf := func(q: int): return [["to", X(131.9) + 35.6 - q * 0.6], ["axis", Vector2(1, 0), func(): return w[q].p.swim], sw(134 + q, -8.5)]
	if teil(2): await beide([sw(118.5, -8)], "Prüfung", 30); await swquiz("Quiztueren1"); await beide([sw(131, -9)], "Korallentor", 30); await beide([["sw", X(131.9) + 6.6, -3.0], ["leap", X(131.9) + 11.6, 1.0]], "Auftauchen", 40); await klettern(0); await run(kpf.call(0), kpf.call(1), "Köpfer", 40)
	if teil(3): await beide([sw(139, -6.5), sw(150, -6.5), sw(163, -9), sw(168.6, -12)], "Strömungsbahn", 50); await run([sw(170, -12.6, 0.4), ["axis", Vector2(1, 0), func(): return w[0].p.velocity.x > 0.1], ["tap", "attack"], ["frames", 40], ["tap", "attack"], ["frames", 40], ["tap", "attack"], ["frames", 60]], [], "Rissfels", 20); await beide([sw(176, -12), sw(186, -11.5), sw(196, -11.5)], "Endspurt", 40); await ende(200, "meer1", -12.8)
func k5(_c):
	if teil(0): await run([go(12.5), w8(fl("intro"))], [go(11.5)], "Quirina", 60); await beide([sw(20, 3), sw(32.5, 1.5)], "Tiefe", 40)
	if teil(1):
		var z: SymbolPuzzle = ent("Symbolraetsel1"); await run([], [sw(46, 1.5), ["tap", "bumper"], ["frames", 30]], "Zauberlicht", 25)
		for k in 4: 
			var i: int = z.order[k]; var x: float = z.nodes[i].global_position.x; var m := z.kinds[i] == 0; var c := func(): return z.step > k
			await run([["sw", x - 1.0, 0.4, 0.4], ["axis", Vector2(0.4, 0), func(): return w[0].p.facing > 0], ["tap", "attack"], w8(c)] if m else [], [["sw", x, 0.4, 0.5], ["tap", "ability"], w8(c)] if not m else [], "Symbol %d" % (k + 1), 25)
		await beide([sw(53, 2), sw(58, 2), sw(64.5, 4)], "Tor", 25)
	if teil(1): await beide([sw(67, 5), sw(74, 8.5), sw(81, 7.5), sw(82, 2), sw(101.5, 2)], "Strudel", 70); await klettern(0)
	if teil(2): await beide([sw(110, 2)], "Quiz", 20); await swquiz("Quiztueren1"); await beide([sw(120, 2), sw(126, 1.2)], "Tor", 25)
	if teil(3): await run([sw(134, 1.0, 0.4), ["axis", Vector2(1, 0), func(): return w[0].p.facing > 0], ["tap", "attack"], ["frames", 40], ["tap", "attack"], ["frames", 40], ["tap", "attack"], ["frames", 50]], [sw(131, 1)], "Rissfels", 25); await beide([sw(142, 1.5)], "Enge", 20); await perle(147, 0); await beide([sw(151, 1.4), sw(162, 1)], "Tor", 25)
	if teil(4): await kampf(); await ende(206, "meer2", 0.4)
func k6(_c):
	if teil(0): await run([go(15.6), w8(fl("intro"))], [go(14.6)], "Oma Brontina", 70); await beide([go(29), go(36), go(46.5)], "Tal", 50)
	if teil(1): await beide([go(51.3)] + takte(54.6, 1.2, 5) + [hop(72.6, 1), go(74)], "Taktsteine", 60)
	if teil(2):
		await beide([go(88.5)], "Raptoren", 40); var P: Array = ["Lavastein1", "Lavastein2", "Lavastein3"]
		for i in 3: var q: Lavaplatte = ent(P[i]); var y0 := 1.0; await run([], [["axis", Vector2(0.4, 0), func(): return w[1].p.facing > 0], ["do", func(): q.spark(w[1].p) if absf(q.global_position.x - w[1].p.global_position.x) < 9 else null]], "Funke", 10); await beide([["hop", q.global_position.x, y0, 0.9]], "Lavastein", 8)
		await beide([hop(106.6, 1)], "Ufer", 10)
	if teil(3): await klettern(0); await beide([go(112)], "Quiz", 20); await quiz("Quiztueren1"); await run([go(127.5)], [go(128.4)], "Tor", 25)
	if teil(4): await run([go(131.6)], [go(132.4), ["tap", "interact"], ["frames", 10]], "Aufsteigen", 20); await run([go(214.0)], [w8(fl("ritt"))], "Ritt", 50); await ende(228, "dino1")
func gey(i: int) -> Array: var q: Geysir = ent("Geysir%d" % i); return [["to", q.global_position.x - 2.0], w8(func(): return not q.an and fmod(q.t + q.phase * q.periode, q.periode) < 0.5), ["to", q.global_position.x + 2.3]]
func k7(_c):
	if teil(0): await run([go(10.5), w8(fl("intro"))], [go(9.5)], "Gleitfix", 60); await beide([go(18.5), luftz(18.5, 7.6), hop(23.5, 7.0, 1.6)], "Dampfgeysir", 40); await beide([go(24)], "oben", 40); await beide([go(43.5), go(47.4)], "Hochweg", 50)
	if teil(1):
		var a := []
		for i in range(1, 6): a += gey(i)
		await beide(a + [go(78.8)], "Lavageysire", 80); await klettern(0)
	if teil(2): await run([go(84.5), w8(fl("tor1"))], [w8(fl("platte1")), go(91)] + takte(93.5, 3.2, 4) + [hop(107.6, 3), ["tap", "ability"]], "Rätsel: Platte + Takt", 60); await run([go(91)] + takte(93.5, 3.2, 4) + [hop(108.5, 3), go(111)], [go(110.5)], "Theo im Takt", 50)
	if teil(3): await beide([go(114.5)], "Quiz", 20); await quiz("Quiztueren1"); await beide([go(128.6)], "Tor", 20); await run([to(196.4)], [to(195.4)], "Gefahrenstrecke", 60)
	if teil(4): await kampf(); await ende(240, "dino2")
func k8(_c):
	if teil(0): await run([go(11), w8(fl("intro"))], [go(10)], "Hamster", 70); await beide([go(17.3), luftz(22.0, 7.6), hop(27.5, 6, 1.6)], "Aufwind", 40); await beide([go(46.6)], "Wolkenweg", 50); await klettern(0); await beide([go(49)], "Wolkentreppe", 20)
	if teil(1): await run([go(77), go(81.6)], [["wind"], go(81)], "Gegenwind", 90)
	if teil(2):
		var R: Riesenrad = ent("Riesenrad1"); await run([go(88), ["hold", "interact", fl("rad1_auto")]], [go(91.8), ["rad", R, 1], hop(107.4, 11, 1.6), go(107.8), ["tap", "ability"]], "Rätsel: Riesenrad", 90); await run([go(91.8), ["rad", R, 1], hop(107.4, 11, 1.6), go(111.4)], [go(110.6)], "Theo fährt", 90)
	if teil(3): await beide([go(114.6)], "Quiz", 20); await quiz("Quiztueren1"); await beide([go(129)], "Tor", 25); await beide([luftz(133.5, 19.6), hop(140, 18, 1.8), ["frames", 20], luftz(146.0, 18.8), hop(151.4, 17, 1.8)], "Windsprünge", 60)
	if teil(4):
		var U: Uhrraetsel = ent("Uhrraetsel1"); await run([go(157.6), ["uhr", U]], [go(164.4), ["uhr", U]], "Turmuhr", 60); await beide([go(176), to(201.0)], "Abwind", 50); await ende(218, "wolken1")
func k9(_c):
	if teil(0): await run([go(10.6), w8(fl("intro"))], [go(9.6)], "Hamster", 60); for i in 2: var a := [go(21.2 - i * 0.5), ["rad", ent("Riesenrad1"), 1], hop(35.4, 7.4, 1.2), ["rad", ent("Riesenrad2"), 1], hop(51, 13, 1.6), go(52 - i)]; await run(a if i == 0 else [], a if i == 1 else [], "Zahnräder " + Game.HEROES[i], 90)
	if teil(1): await beide([go(63.2)] + takte(66.6, 13.2, 4, 3.6) + [["hop", X(79.0) + 2.6, 13.0, 1.3]], "Taktsteine", 60); await klettern(0); await beide([go(82)], "Turm", 20)
	if teil(2): await run([go(88), ["hold", "interact", fl("fan_auto")]], [go(91), w8(fl("fan")), luftz(94.6, 23.0), hop(100, 22, 1.6), ["tap", "ability"]], "Rätsel: Windmaschine", 40); await run([go(91.6), luftz(94.6, 23.0), hop(100, 22, 1.6), go(104.4)], [go(103.6)], "Theo hoch", 30)
	if teil(3): await beide([go(107.6)], "Quiz", 20); await quiz("Quiztueren1"); await beide([go(122)], "Tor", 25); await run([to(191.4)], [to(190.6)], "Gefahrenstrecke", 60)
	if teil(4): await kampf(); await ende(238, "wolken2")
func k10(_c):
	var hart := [["tap", "bumper"], ["frames", 20]]
	if teil(0): await run([go(12), w8(fl("intro"))], [go(11)], "Zimtbart", 70); await run([go(17.6), w8(func(): return ent("Karamell1").t > 2), go(28.4)], [go(18)] + hart + [go(29.4)], "Karamell", 30); await beide([go(45.4), hop(48.6, 3.4, 9.0), hop(52.6, 8, 1.4)], "Pudding", 60)
	if teil(1): await run([go(60.4), w8(func(): return absf(w[1].p.global_position.x - X(64.0)) < 0.6), hop(65.6, 8.5, 9.0), ["bumm"], w8(fl("aufzug"))], [["superp", X(64.0), 8.5], hop(73.0, 17.5, 1.4), ["tap", "ability"]], "Superhüpfer", 50); var m: Mover = ent("Plattform1"); await run([["auflift", m, X(68.4)], w8(func(): return w[0].p.global_position.y > 16.9), hop(72.6, 17.5, 1.4), go(77)], [go(76)], "Theo im Aufzug", 60)
	if teil(2): await beide([go(80.5)], "Quiz", 20); await quiz("Quiztueren1"); await beide([go(96)], "Tor", 25); await run([to(166.6)], [to(165.8)], "Gefahrenstrecke", 70); await klettern(0)
	if teil(3): await beide([go(172.6)], "Vor dem Karamell", 30); await run([go(172.6), w8(func(): return ent("Karamell2").t > 2), go(183.4)], [go(172.6)] + hart + [go(182.6)], "Karamell 2", 40); await run([["riese"]], [["riese"]], "Riesen-Gummibär", 60); await beide([go(200)], "Tor", 25); await ende(220, "zucker1")
func k11(_c):
	if teil(0): await run([go(12.4), w8(fl("intro"))], [go(11.4)], "Zimtbart", 60); await beide([go(28.8), w8(func(): return ent("Plattform1").b.global_position.x < X(34.0)), hop(plat("Plattform1"), 0.6, 1.4), w8(func(): return ent("Plattform1").b.global_position.x > X(36.0) and ent("Plattform2").b.global_position.x < X(42.3)), hop(plat("Plattform2"), 1.4, 1.4), w8(func(): return ent("Plattform2").b.global_position.x > X(43)), hop(48.4, 2, 1.4), go(49.4)], "Schwebewolken", 70)
	if teil(1): await kanone(); await beide([go(84.4)], "Zugbrücke", 40)
	if teil(2): await run([go(93), w8(func(): return ent("Karamell1").t > 2), go(102.6)], [go(92.6), ["tap", "bumper"], ["frames", 20], go(101.8)], "Karamell", 40); await beide([hop(107, 2.2, 9.0), hop(113.4, 5.4, 9.0), hop(119.6, 8.0, 9.0), hop(125, 10.4, 1.4)], "Pudding", 40)
	if teil(3): await beide([go(129.4)], "Quiz", 20); await quiz("Quiztueren1"); await beide([go(148.4)], "Tor", 40); await klettern(0); await beide([go(157)], "Schloss", 40)
	if teil(4): await kampf(); await ende(204, "zucker2")
func k12(_c):
	if teil(0): await run([go(10.6), w8(fl("intro"))], [go(9.6)], "Blubb", 60); await run([go(17.6), ["tap", "interact"], w8(fl("maus"))], [go(16.6)], "Selene", 60); await beide([go(30), flipz(41.5, -1.0), flipz(57.0, 1.0), go(65)], "Oben und unten", 60)
	if teil(1): await run([flipz(70.0, -1.0), go(75.5), w8(fl("tor1"))], [["frames", 50], flipz(70.0, -1.0), w8(fl("platte1")), flipz(80.5, 1.0), go(88.6), ["tap", "ability"]], "Rätsel: Deckenplatte", 60); await run([flipz(80.5, 1.0), go(95.4)], [go(94.6)], "Theo nach", 40)
	if teil(2):
		await beide([go(100.6)], "Quiz", 20); await quiz("Quiztueren1"); await beide([go(117.8)], "Tor", 30); await klettern(0); await beide([go(120.2), w8(func(): return ent("Plattform1").b.global_position.x < X(124.6)), hop(plat("Plattform1"), Y(124, 1.2), 1.4), w8(func(): return ent("Plattform1").b.global_position.x > X(126.2)), hop(133.5, 3.0, 1.6), hop(140.5, 2.4, 1.5), hop(146.2, 0, 1.4)], "Weltraumspaziergang", 60)
	if teil(3): 
		var l := func(n): var q: Laser = ent(n); return w8(func(): return fmod(q.t / q.periode + q.phase, 1.0) > 0.5 and fmod(q.t / q.periode + q.phase, 1.0) < 0.6)
		await beide([go(149.4), l.call("Laser2"), go(153), l.call("Laser3"), go(157), flipz(161.5, -1.0), flipz(173.5, 1.0), flipz(181.5, -1.0), flipz(193.5, 1.0)], "Laser und Felder", 70); await ende(212, "weltall1")
func k13(_c):
	if teil(0): await run([go(10.4), w8(fl("intro"))], [go(9.4)], "Selene", 60); await run([go(23.5), ["hold", "interact", fl("strom_aus")]], [go(25), w8(fl("strom")), go(35.2), ["tap", "ability"]], "Rätsel: Strom", 40); await beide([go(39.6)], "weiter", 25)
	if teil(1):
		var a := [go(41.2)]
		for i in 6: a += [w8(func(): return fmod(Engine.get_physics_frames() / 240.0 + (i % 2) * 0.5, 1.0) < 0.10), hop(45.2 + i * 4.3, 0.6 + 0.4 * (i % 3), 1.2)]
		await beide(a + [["hop", X(69.3) + 1.7, 0.0, 1.4]], "Taktplatten", 60); await klettern(0); await beide([go(73.5)], "Wartungsdeck", 20)
	if teil(2):
		await beide([go(77)], "Quiz", 20); await quiz("Quiztueren1"); await run([go(94.5), w8(fl("feld_an"))], [w8(fl("platte2")), flipz(97.5, -1.0), go(106.6), ["tap", "ability"]], "Rätsel: Feld", 40); await beide([flipz(97.5, -1.0) , flipz(111.0, 1.0)] , "Theo nach", 40)
		var l := func(n): var q: Laser = ent(n); return w8(func(): return fmod(q.t / q.periode + q.phase, 1.0) > 0.5 and fmod(q.t / q.periode + q.phase, 1.0) < 0.6)
		await beide([go(113.2), l.call("Laser3"), go(117), l.call("Laser4"), go(121), go(124.4)], "Laser", 40)
	if teil(3): await beide([go(136)], "Blubb", 30); await kampf(); await ende(181, "weltall2")
func kanone():
	var c: TeamCannon = ent("Teamkanone1")
	for a in [30.0, 40.5, 27.0, 32.0, 34.0, 25.0, 42.0, 29.0, 36.0, 38.0, 22.0, 45.0, 48.0, 19.0, 52.0, 55.0, 16.0, 58.0]:
		if L.flag("kanone") or fail != "": break
		await run([["go", c.global_position.x], ["hold", "interact", func(): return absf(c.ang - a) < 0.4 and c.charge >= 1.0 and c.ball == null, func(): return Vector2(0, clampf((a - c.ang), -1, 1) if absf(c.ang - a) >= 0.4 else 0.0)], ["do", func(): w[0].hold = {"interact": true}], ["tap", "attack"], ["frames", 10], ["wait", func(): return c.ball == null], ["do", func(): w[0].hold = {}]], [["go", c.global_position.x - 4.2], ["hold", "ability", func(): return c.charge >= 1.0]], "Schuss %.0f Grad" % a, 30)
	check(L.flag("kanone"), "Rätsel: Teamkanone"); w[0].hold = {}
