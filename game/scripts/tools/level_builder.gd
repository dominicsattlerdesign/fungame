extends Node
## Erzeugt die drei Wald-Szenen (levels/wald1-3.tscn) als normale, im Editor bearbeitbare Szenen.
## Aufruf: godot --headless --path game res://scenes/level_builder.tscn    ACHTUNG: überschreibt Handänderungen an den Leveln.
var L: Level
var cnt := {}
var ro := Vector3.ZERO   ## fester Versatz für handgebaute Abschnitte in Weltkoordinaten (roh)
var roh := false       ## true = Koordinaten sind schon Weltkoordinaten (Kletterabschnitte)
var r := RandomNumberGenerator.new()

func _ready():
	for b in [wald1, wald2, wald3]: b.call()
	get_tree().quit()
func add(n: Node3D, nm: String, p: Vector3, props := {}, grp := "Objekte") -> Node3D:
	var par: Node = L.get_node_or_null(grp)
	if par == null: par = Node3D.new(); par.name = grp; L.add_child(par); par.owner = L
	cnt[nm] = cnt.get(nm, 0) + 1; n.name = "%s%d" % [nm, cnt[nm]]; n.position = p if grp == "Umgebung" else (p + ro if roh else p + _o(p.x))
	for k in props: n.set(k, props[k])
	par.add_child(n); n.owner = L; return n
## Verschiebung durch eingefügte Kletterabschnitte an der Stelle x (alte Koordinaten)
func _o(x: float) -> Vector3:
	var o := Vector3.ZERO
	for v in L.versatz: if x >= v.x - 0.001: o += Vector3(v.y, v.z, 0)
	return o
## Fügt bei x einen Kletterabschnitt ein: Breite w, Höhe h. Alles ab x rückt um (w, h) weiter und geht oben weiter.
## teile: [Art, rx, ry, extra] relativ zum Fuß. Arten: s Vorsprung, w Vorsprung nur per Wolke, r Ranke (Länge), m bewegte Plattform (Weg, Dauer),
## p Trampolin (Stärke), d Dampfgeysir (Höhe), t Taktstein (Gruppe), b nur per Räuberleiter, Kristall ruft den Aufzug.
func steig(x: float, y: float, w: float, h: float, teile: Array, p := {}):
	var o := _o(x - 0.01); var X := x + o.x; var Y := y + o.y; roh = true; var weg := []
	if p.get("boden", true):
		if Welt.cur == "weltall": call("deck", X, X + w, Y)
		elif Welt.cur == "wolken": call("insel", [X, Y, X + w + 5.0, Y], {"back": 5.0}, 0.0)
		else: g([X, Y, X + w + 0.4, Y], {"bottom": p.get("tief", minf(-9.0, Y - 9.0))}, 0.0)
	if p.get("wand", true) and Welt.cur != "weltall":
		g([X - 4, Y + h * 0.55, X + 1, Y + h * 0.8 + 1.0, X + w * 0.45, Y + h + 2.2, X + w + 3, Y + h + 2.6, X + w + 9, Y + h + 1.5], {"solid": false, "path": false, "z": -7.4, "back": 5.0, "bottom": p.get("tief", minf(-9.0, Y - 9.0))}, 0.8)
		if Welt.cur == "wald": fall(X + w * 0.5, Y + h + 1.8, -4.35, 3.4, h + 2.2)
	weg = _teile(X, Y, "steig%d" % int(x), teile)
	roh = false; if not weg.is_empty(): L.steige.append({"x": X, "ende": X + w, "oben": Y + h, "weg": weg})
	L.versatz.append(Vector3(x, w, h)); L.max_x += w
	for n in ["Hintergrund1", "Leben1"]: var q := L.get_node("Umgebung/" + n); q.length += w
## Baut die Kletterteile (Weltkoordinaten) und liefert den Weg für den Spieltest. l = nur Ida per Räuberleiter, ohne Aufzug
func _teile(X: float, Y: float, fl: String, teile: Array) -> Array:
	var i := 0; var weg := []
	for t in teile:
		i += 1; var px: float = X + t[1]; var py: float = Y + t[2]; var ex = t[3] if t.size() > 3 else null; var nm := ""
		match t[0]:
			"s", "w", "b", "l": nm = _sims(px, py, i, ex if ex is float else 4.6)
			"r": add(Ranke.new(), "Ranke", Vector3(px, py, 0), {"height": ex})
			"m": nm = add(Mover.new(), "Kletterplattform", Vector3(px, py, 0), {"model": {"wolken": "cloudplat", "weltall": "deck", "zucker": "cloudplat"}.get(Welt.cur, "lift"), "width": 3.2, "travel": ex, "period": t[4]}).name
			"p":
				if Welt.cur == "zucker": add(Pudding.new(), "Kletterpudding", Vector3(px, py, 0), {"bounce": ex, "width": 3.0, "farbe": Color("7ae8ff")})
				else: add(Mover.new(), "Kletterpilz", Vector3(px, py, 0), {"model": "mush_violet", "width": 2.6, "bounce": ex})
			"d": add(Geysir.new(), "Kletterdampf", Vector3(px, py, 0), {"lava": false, "hoehe": ex, "periode": 4.0, "dauer": 2.4})
			"t": nm = add(Taktstein.new(), "Klettertakt", Vector3(px, py, 0), {"gruppe": ex, "width": 3.0}).name
		if t[0] == "b":
			var ly: float = weg[-1][2]; var lx: float = X + t[4]
			add(MagicCrystal.new(), "Kletterkristall", Vector3(px + 0.9, py, 0), {"flag": fl, "done_text": "Der Aufzug fährt! Theo, steig ein."}); nm = add(Mover.new(), "Kletteraufzug", Vector3(lx, ly + 0.1, 0), {"model": "lift", "width": 2.8, "travel": Vector3(0, py - ly, 0), "period": 7.0, "need_flag": fl}).name; weg.append(["b", px, py, lx, nm, fl]); continue
		weg.append([t[0], px, py, ex if not ex is Vector3 else t[4], nm])
	return weg
## Nur die Kletterteile (Weltkoordinaten), ohne Boden, Wand und Verschiebung
func kletterweg(X: float, Y: float, w: float, h: float, teile: Array):
	var r0 := ro; X += ro.x; ro = Vector3.ZERO; var n := L.versatz.duplicate(); var mx := L.max_x; var d := []
	for k in ["Hintergrund1", "Leben1"]: d.append(L.get_node("Umgebung/" + k).length)
	L.versatz = PackedVector3Array(); steig(X, Y, w, h, teile, {"boden": false, "wand": false}); L.versatz = n; L.max_x = mx; L.get_node("Umgebung/Hintergrund1").length = d[0]; L.get_node("Umgebung/Leben1").length = d[1]; ro = r0
func _sims(x: float, y: float, i: int, w: float) -> String:
	if Welt.cur == "weltall": return add(Mover.new(), "Absatz", Vector3(x, y, 0), {"model": "deck", "width": w}).name
	return add(Sims.new(), "Absatz", Vector3(x, y, 0), {"width": w, "saat": i + int(x)}).name
func begin(id: String, title: String, music: String, mood: String, length: float, wy: float, bd := {}, lf := {}):
	L = Level.new(); L.world = Welt.cur; L.name = id.capitalize(); L.level_id = id; L.title = title; L.music = music; L.max_x = length; L.water_y = wy; L.versatz = PackedVector3Array(); L.steige = []; L.strecken = []; cnt = {}; r.seed = hash(id)
	add(Mood.new(), "Stimmung", Vector3.ZERO, {"preset": mood}, "Umgebung"); bd.merge({"length": length, "water_y": wy, "seed_": hash(id) % 50}); add(Backdrop.new(), "Hintergrund", Vector3.ZERO, bd, "Umgebung"); lf.merge({"length": length, "water_y": wy}); add(Life.new(), "Leben", Vector3.ZERO, lf, "Umgebung")
func finish():
	var p := PackedScene.new(); var e := p.pack(L); var f := "res://levels/%s.tscn" % L.level_id; var s := ResourceSaver.save(p, f); var n := 0
	for k in cnt: n += cnt[k]
	print(f, " Knoten: ", n, " pack ", e, " save ", s); L.free()
## Liegt ein eingefügter Abschnitt mitten in diesem Gelände? Dann wird es dort geteilt
func _schnitt(x0: float, x1: float) -> float:
	if roh: return NAN
	for v in L.versatz: if v.x > x0 + 0.01 and v.x < x1 - 0.01: return v.x
	return NAN
func _teilen(a: Array, q: float) -> Array:
	for i in range(0, a.size() - 2, 2):
		if q >= a[i] and q <= a[i + 2]:
			var y := lerpf(a[i + 1], a[i + 3], (q - a[i]) / (a[i + 2] - a[i])); var l := a.slice(0, i + 2) if q > a[i] + 0.01 else a.slice(0, i); var re := a.slice(i + 2)
			return [l + [q, y], ([q, y] as Array) + (re if re[0] > q + 0.01 or re.size() > 2 else [q + 0.5, y])]
	return [a, a]
## Gelände aus absoluten Punkten [x, y, x, y, ...], danach automatischer Bewuchs
func g(a: Array, props := {}, trees := 1.0) -> Ground:
	var q := _schnitt(a[0], a[-2]) if props.get("solid", true) else NAN
	if not is_nan(q): var z := _teilen(a, q); g(z[0], props.duplicate(), trees); return g(z[1], props.duplicate(), trees)
	var pts := PackedVector2Array(); for i in range(0, a.size(), 2): pts.append(Vector2(a[i] - a[0], a[i + 1]))
	var lo := 1e9; for p in pts: lo = minf(lo, p.y)
	var d := {"points": pts, "seed_": int(a[0]) + 3, "bottom": minf(-9.0 - (0.0 if roh else _o(a[0]).y), lo - 9.0)}; d.merge(props, true); var o: Ground = add(Ground.new(), "Boden", Vector3(a[0], 0, props.get("z", 0.0)), d, "Boden"); d.erase("z")
	if trees > 0:
		var x: float = a[0] + 1.5; var e: float = a[a.size() - 2] - 1.5
		while x < e:
			prop(Welt.v("trees")[r.randi() % 5] if r.randf() < 0.75 else Welt.v("alt"), x, o.h(x - a[0]) + 0.9, r.randf_range(-5.6, -4.4) + o.position.z, r.randf_range(0.7, 1.05)); x += r.randf_range(3.2, 6.5) / trees
		x = a[0] + 1.0
		while x < e: prop(Welt.v("small")[r.randi() % Welt.v("small").size()], x, o.h(x - a[0]) + 0.05, r.randf_range(-3.3, -2.3) + o.position.z, r.randf_range(0.6, 1.1)); x += r.randf_range(2.0, 4.5) / trees
	return o
func prop(m: String, x: float, y: float, z := -3.0, s := 1.0, p := {}): p.merge({"model": m, "size": s, "turn": r.randf_range(0, 360)}); return add(Prop.new(), "Deko", Vector3(x, y, z), p, "Deko")
func cliff(a: Array, z: float): g(a, {"solid": false, "path": false, "z": z, "back": 5.0}, 0.8)
func fall(x: float, y: float, z: float, w: float, h: float): add(Waterfall.new(), "Wasserfall", Vector3(x, y, z), {"width": w, "height": h}, "Deko")
func item(k: String, x: float, y: float, hidden := false): add(Collectible.new(), {"coin": "Muenze", "gem": "Kristall", "star": "Stern", "key": "Schluessel"}.get(k, "Fund"), Vector3(x, y, 0), {"kind": k, "hidden": hidden}, "Sammeln")
func coins(x: float, y: float, n: int, arc := 0.0, step := 1.1): for i in n: item("coin", x + i * step, y + sin(PI * i / maxf(1, n - 1)) * arc)
func cp(i: float, x: float, y: float): add(Checkpoint.new(), "Kontrollpunkt", Vector3(x, y, 0), {"index": roundi(i * 10)})
func foe(k: String, x: float, y: float, rg := 3.0, p := {}): p.merge({"kind": k, "range_": rg}); add(Enemy.new(), "Kreatur", Vector3(x, y, 0), p)
func zone(x: float, y: float, w: float, h: String, p := {}): p.merge({"width": w, "hint": h}); add(Zone.new(), "Zone", Vector3(x, y, 0), p)
func gate(x: float, y: float, fl: Array, saeule := 0.0): add(Gate.new(), "Tor", Vector3(x, y, 0), {"open_flags": PackedStringArray(fl), "saeule": saeule})
func mover(m: String, x: float, y: float, w: float, p := {}): p.merge({"model": m, "width": w}); add(Mover.new(), "Plattform", Vector3(x, y, 0), p)
func npc(s: String, who: String, x: float, y: float, h: float, lines: String, p := {}): p.merge({"sprite": s, "who": who, "height": h, "lines": lines}); add(Npc.new(), "Figur", Vector3(x, y, 0 if s != "eule" else -0.6), p)
func chest(x: float, y: float, rw: String, p := {}): p.merge({"reward": rw}); add(Chest.new(), "Truhe", Vector3(x, y, -0.9), p)
func portal(x: float, y: float, ex := true, p := {}): p.merge({"exit": ex}); add(PortalGate.new(), "Portal", Vector3(x, y, 0), p)

# ------------------------------------------------------------------ zusätzliche Spielabschnitte
## Jeder Abschnitt wird bei x (alte Koordinate, flacher Boden der Höhe y) eingefügt, schiebt alles dahinter weiter und beginnt mit einem Kontrollpunkt.
var _sn := 0
var _sc := 0.0
func _anfang(x: float, y: float, w: float, c: float) -> Vector2:
	var o := _o(x - 0.01); L.versatz.append(Vector3(x, w, 0)); L.max_x += w; for n in ["Hintergrund1", "Leben1"]: var q := L.get_node("Umgebung/" + n); q.length += w
	_sc = c; roh = true; _sn = L.strecken.size() + 1; var X := x + o.x; var Y := y + o.y; if Welt.cur != "meer": cp(c, X + 1.6, Y)
	else: cp(c, X + 1.6, Y); luft(X + 2.6, Y)
	return Vector2(X, Y)
func _fertig(d: Dictionary):
	cp(_sc + 0.1, d.ende - 1.0, d.y); roh = false; L.strecken.append(d)
func luft(x: float, y: float): add(Luftquelle.new(), "Luftquelle", Vector3(x, y, 0))
func _boden(x0: float, x1: float, y: float, baeume := 0.9):
	if Welt.cur == "weltall": call("deck", x0, x1, y)
	elif Welt.cur == "wolken": call("insel", [x0, y, x1, y], {}, baeume * 0.7)
	else: g([x0, y, x1, y], {"bottom": minf(-9.0, y - 9.0)}, baeume)
## Zwischendecke: oben begehbar, unten ein Gang
func _decke(x0: float, x1: float, y: float, dick := 1.5):
	if Welt.cur == "weltall": call("deck", x0, x1, y, dick); return
	g([x0, y - 0.1, x0 + 1.5, y, x1 - 1.5, y, x1, y - 0.1], {"bottom": y - dick, "path": false, "back": 3.4}, 0.0)
	var x := x0 + 1.5
	while x < x1 - 1.0: prop(Welt.v("small")[r.randi() % Welt.v("small").size()], x, y + 0.05, r.randf_range(-2.9, -2.1), r.randf_range(0.6, 1.0)); x += r.randf_range(2.6, 4.6)
## Ferne Kulisse hinter dem Abschnitt, je Welt anders
func _kulisse(X: float, Y: float, w: float):
	match Welt.cur:
		"wald":
			cliff([X + w * 0.15, Y + 7, X + w * 0.3, Y + 9, X + w * 0.45, Y + 7.5], -9.6); fall(X + w * 0.52, Y + 7.5, -10.2, 5.0, 9.0); cliff([X + w * 0.58, Y + 7.5, X + w * 0.7, Y + 10, X + w * 0.88, Y + 7], -9.6); prop("tree_giant", X + w * 0.82, Y + 0.4, -6.4, 0.75); prop("mush_big", X + w * 0.28, Y, -5.4, 0.8)
		"meer":
			for i in 5: prop(["korall_rot", "korall_violett", "kelp", "korall_hirn", "kelp_rot"][i], X + w * (0.1 + i * 0.19), Y - 0.2, r.randf_range(-4.6, -3.6), r.randf_range(1.0, 1.5))
			prop("amphore", X + w * 0.4, Y, -2.2, 0.9); g([X, Y - 0.1, X + w, Y - 0.1], {"solid": false, "z": -7.0}, 0.6)
		"dino":
			cliff([X + w * 0.1, Y + 5, X + w * 0.3, Y + 8, X + w * 0.5, Y + 6], -9.6); prop("rippen", X + w * 0.65, Y, -5.0, 1.0, {"turn": 8.0}); prop("dino_ei", X + w * 0.22, Y, -2.5, 0.9); prop("lavafels", X + w * 0.86, Y, -3.4, 1.2, {"glow_color": Color("ff8a3a"), "glow_range": 6.0})
		"wolken":
			for i in 3: prop(["turm_blau", "turm_rosa", "turm_uhr"][i], X + w * (0.18 + 0.32 * i), Y - 1.0, -7.4, 1.0, {"turn": 0.0})
			prop("windrad", X + w * 0.36, Y, -4.6, 0.9, {"turn": 0.0})
		"zucker":
			prop("kuchenhaus", X + w * 0.25, Y + 0.2, -6.0, 0.95, {"turn": 0.0}); prop("eistuete", X + w * 0.5, Y, -4.2, 1.1); prop("donut", X + w * 0.68, Y + 0.3, -3.2, 1.2); prop("zuckerstange", X + w * 0.85, Y, -3.0, 1.1)
		"weltall": call("all_deko", X + 2, X + w - 2, Y)

## A Sammeltor: mehrere Lichtscherben auf verschiedenen Wegen suchen, dann öffnet sich das Tor.
## zweige: Kürzel je Scherbe, siehe _zweig
const ZW := {"treppe": 11.0, "wolke": 10.5, "leiter": 7.5, "pilz": 11.0, "fels": 7.0, "licht": 8.0, "fahrt": 13.5, "takt": 11.0, "dampf": 11.0, "ranke": 10.0, "gitter": 10.0}
func _zweig(art: String, X: float, Y: float, f_: String, satz: PackedStringArray, farbe: Color) -> Dictionary:
	var t := []; var zx := 0.0; var zy := 0.0; var p := {}; var leicht := Welt.cur == "weltall"; var h := 1.4 if leicht else 1.0
	match art:
		"treppe": t = [["s", 2.6, 3.2 * h], ["s", 8.0, 6.4 * h]]; zx = 8.0; zy = 6.4 * h
		"wolke": t = [["s", 2.6, 3.2 * h], ["w", 7.9, 8.4 * h]]; zx = 7.9; zy = 8.4 * h
		"leiter": t = [["l", 4.0, 6.7 if not leicht else 9.2, 3.2]]; zx = 4.0; zy = t[0][2]
		"pilz": t = [["p", 2.2, 1.6, 18.0], ["s", 7.4, 6.6]]; zx = 7.4; zy = 6.6
		"fahrt": t = [["s", 2.6, 3.2 * h], ["m", 6.8, 6.2 * h, Vector3(3.4, 0, 0), 5.0]]; zx = 8.5; zy = 7.6 * h
		"takt": t = [["t", 2.2, 3.0 * h, 0], ["t", 7.2, 6.0 * h, 1]]; zx = 7.2; zy = 6.0 * h
		"dampf": t = [["d", 1.8, 0.0, 7.0], ["s", 7.0, 5.4]]; zx = 7.0; zy = 5.4
		"ranke": t = [["s", 2.8, 3.2], ["r", 2.3, 3.2, 4.8], ["s", 2.5, 7.6], ["s", 7.0, 9.8]]; zx = 7.0; zy = 9.8
		"licht": t = [["s", 3.6, 3.2 * h]]; zx = 3.6; zy = 3.2 * h; p = {"hidden": true}
		"fels": add(Cracked.new(), "Rissfels", Vector3(X + 3.4, Y, 0), {"height": 2.4, "flag": f_ + "_fels"}); zx = 3.4; p = {"need_flag": f_ + "_fels"}
	p.merge({"flag": f_, "satz": satz, "farbe": farbe}); add(Scherbe.new(), "Scherbe", Vector3(X + zx, Y + zy + 1.45, 0), p)
	return {"art": art, "x": X + zx, "y": Y + zy, "flag": f_, "weg": _teile(X, Y, f_, t)}
func sammeltor(x: float, y: float, c: float, zweige: Array, p := {}):
	var w := 12.0; for z in zweige: w += ZW[z] + 2.2
	var P := _anfang(x, y, w, c); var X := P.x; var Y := P.y; _boden(X, X + w, Y); _kulisse(X, Y, w); var satz := PackedStringArray(); for i in zweige.size(): satz.append("scherbe%d_%d" % [_sn, i])
	var q := X + 4.5; var zw := []; for i in zweige.size(): zw.append(_zweig(zweige[i], q, Y, satz[i], satz, [Color("ffd75a"), Color("7af0ff"), Color("ff8ae0"), Color("a8ff7a")][i])); q += ZW[zweige[i]] + 2.2
	add(Gate.new(), "Lichttor", Vector3(X + w - 3.6, Y, 0), {"open_flags": satz, "need_all": true}); coins(X + 6, Y + 1.2, 5, 0.0, 2.4); coins(q - 9, Y + 1.2, 4, 0.0, 1.6); item("gem", X + w - 1.8, Y + 1.3)
	for f_ in p.get("foes", []): foe(f_[0], X + f_[1], Y + f_[2], 3.0)
	zone(X + 4, Y + 2, 7, p.get("text", "Ein Lichttor! Es braucht %s Lichtscherben. Sucht überall, auch hoch oben!" % ["null", "eine", "zwei", "drei", "vier"][zweige.size()]), {"hint_time": 7.0})
	_fertig({"art": "sammeln", "x": X, "ende": X + w, "y": Y, "zweige": zw})

## B Getrennte Wege: Ida geht oben, Theo unten. Jeder öffnet dem anderen das nächste Tor.
func zweiwege(x: float, y: float, c: float, k1: String, k2: String, p := {}):
	var w := 48.0; var P := _anfang(x, y, w, c); var X := P.x; var Y := P.y; var n := "wege%d_" % _sn; var h := 6.4 if Welt.cur != "weltall" else 7.4; var U := Y + h; _boden(X, X + w, Y); _kulisse(X, Y, w)
	_sims(X + 6.0, Y + 3.2 * (1.0 if Welt.cur != "weltall" else 1.25), 1, 4.0); _decke(X + 9.5, X + 40, U)
	# unten: Tor A -> Hebel B -> Tor C -> Hebel D; oben: Kristall A -> Tor B -> Kristall C -> Tor D
	add(Gate.new(), "Gangtor", Vector3(X + 17, Y, 0), {"open_flags": PackedStringArray([n + "a"]), "hoehe": h - 1.5}); add(Lever.new(), "Hebel", Vector3(X + 21, Y, 0), {"flag": n + "b"}); add(Gate.new(), "Gangtor", Vector3(X + 29, Y, 0), {"open_flags": PackedStringArray([n + "c"]), "hoehe": h - 1.5}); add(Lever.new(), "Hebel", Vector3(X + 33, Y, 0), {"flag": n + "d"})
	add(MagicCrystal.new(), "Zauberkristall", Vector3(X + 13, U, 0), {"flag": n + "a", "done_text": "Unten geht ein Tor auf! Theo, lauf weiter."}); add(Gate.new(), "Hochtor", Vector3(X + 19, U, 0), {"open_flags": PackedStringArray([n + "b"])}); add(MagicCrystal.new(), "Zauberkristall", Vector3(X + 25, U, 0), {"flag": n + "c", "done_text": "Und wieder ein Tor für Theo!"}); add(Gate.new(), "Hochtor", Vector3(X + 31, U, 0), {"open_flags": PackedStringArray([n + "d"])})
	add(Gate.new(), "Tor", Vector3(X + 45, Y, 0), {"open_flags": PackedStringArray([n + "d"])})
	var hoch := func(k: String) -> float: return 1.9 if Enemy.ART[k][0] in ["flieg", "schweb"] else 0.0
	foe(k1, X + 25, Y + hoch.call(k1), 2.4); foe(k2, X + 22, U + hoch.call(k2), 1.6); foe(k2, X + 35.5, U + hoch.call(k2), 2.2); coins(X + 11, Y + 1.1, 4, 0.0, 1.3); coins(X + 34.5, Y + 1.1, 4, 0.0, 1.3); coins(X + 14.5, U + 1.1, 3, 0.0, 1.2); coins(X + 27, U + 1.1, 3, 0.0, 1.2); item("gem", X + 37, U + 1.4); chest(X + 38.5, Y, "coins:10,gem:1", {"hidden": true})
	for q in [14.0, 24.0, 36.0]: prop("lantern" if Welt.cur in ["wald", "zucker", "wolken"] else "crystal_blue", X + q, Y, -1.9, 0.9, {"glow_color": Color("ffc070"), "glow_range": 6.0, "turn": 0.0})
	zone(X + 4, Y + 2, 7, p.get("text", "Zwei Wege! Ida klettert nach oben, Theo bleibt unten. Jeder öffnet dem anderen die Tore."), {"hint_time": 9.0, "until_flag": n + "d"}); zone(X + 22, Y + 6, 26, "", {"cam_dist": 19.0, "cam_pos": Vector3(0, 0.5, 0), "until_flag": n + "d"})
	_fertig({"art": "wege", "x": X, "ende": X + w, "y": Y, "oben": U, "n": n})

## C Sortiermaschine
func sortieren(x: float, y: float, c: float, thema: String, anzahl := 7):
	var w := 32.0; var P := _anfang(x, y, w, c); var X := P.x; var Y := P.y; var n := "sortiert%d" % _sn; _boden(X, X + w, Y); _kulisse(X, Y, w); add(Sortierer.new(), "Sortierer", Vector3(X + 15, Y, 0), {"thema": thema, "flag": n, "anzahl": anzahl}); gate(X + 27, Y, [n]); coins(X + 28.4, Y + 1.2, 3)
	zone(X + 15, Y + 3, 20, "Die Sortiermaschine! Stellt euch auf eine Seite und stoßt jedes Ding zum richtigen Korb. Oranger Ball: Theo {0:attack}, lila Ball: Ida {1:attack}.", {"until_flag": n, "hint_time": 11.0, "cam_dist": 17.5, "cam_pos": Vector3(0, 1.4, 0)}); _fertig({"art": "sortieren", "x": X, "ende": X + w, "y": Y, "flag": n, "nr_name": "Sortierer%d" % cnt["Sortierer"]})

## D Kreaturen-Arena
func arena(x: float, y: float, c: float, wellen: Array, riese := ""):
	var w := 34.0; var P := _anfang(x, y, w, c); var X := P.x; var Y := P.y; var n := "arena%d" % _sn; _boden(X, X + w, Y); _kulisse(X, Y, w); gate(X + 4.5, Y, [n, n + "_offen"]); gate(X + 29.5, Y, [n]); add(Arena.new(), "Arena", Vector3(X + 17, Y, 0), {"breite": 12.0, "wellen": PackedStringArray(wellen), "flag": n, "riese": riese})
	if Welt.cur != "weltall" and Welt.cur != "meer": _sims(X + 10.5, Y + 3.2, 1, 4.2); _sims(X + 23.5, Y + 3.2, 2, 4.2)
	elif Welt.cur == "weltall": _sims(X + 17, Y + 4.4, 1, 5.0)
	for q in [7.0, 27.0]: prop("totem_drum" if Welt.cur in ["dino", "wald"] else "crystal_gold", X + q, Y, -2.4, 1.1)
	_fertig({"art": "arena", "x": X, "ende": X + w, "y": Y, "flag": n, "nr_name": "Arena%d" % cnt["Arena"]})

## Gefahrenstrecke über vorhandenes Gelände (kein eigener Abschnitt)
func sturm(x: float, y: float, len_: float, art: String, m: String, ruf: String): add(Sturm.new(), "Sturm", Vector3(x, y, 0), {"laenge": len_, "art": art, "model": m, "ruf": ruf, "flag": "sturm"})
## I Riesending stoppen: nicht weglaufen, sondern gemeinsam aufhalten
func stoppen(x: float, y: float, c: float, m: String, art: String, titel: String, bild: String):
	var w := 36.0; var P := _anfang(x, y, w, c); var X := P.x; var Y := P.y; var n := "riese%d" % _sn; _boden(X, X + w, Y); _kulisse(X, Y, w); add(Riesending.new(), "Riesending", Vector3(X + 17.5, Y, 0), {"model": m, "art": art, "flag": n, "titel": titel, "bild": bild}); gate(X + 31.5, Y, [n]); _fertig({"art": "stoppen", "x": X, "ende": X + w, "y": Y, "flag": n, "nr_name": "Riesending%d" % cnt["Riesending"]})

## E Seilwaage: Theos Gewicht hebt Ida hinauf
func waage(x: float, y: float, c: float, k1: String):
	var w := 50.0; var P := _anfang(x, y, w, c); var X := P.x; var Y := P.y; var n := "waage%d" % _sn; _boden(X, X + 22.2, Y); _kulisse(X, Y, w); _sims(X + 8.0, Y + 3.3, 1, 4.0); add(Waage.new(), "Waage", Vector3(X + 15.6, Y, 0), {"flag": n})
	var H := Y + 7.4
	if Welt.cur == "wolken": call("insel", [X + 20.4, H, X + 36, H, X + 46, Y, X + w, Y], {"bottom": Y - 4.2}, 0.7)
	else: g([X + 20.4, H, X + 36, H, X + 46, Y, X + w, Y], {"bottom": minf(-9.0, Y - 9.0)}, 0.9)
	add(MagicCrystal.new(), "Zauberkristall", Vector3(X + 23.4, H, 0), {"flag": n, "done_text": "Die Waage fährt jetzt von allein! Theo, stell dich auf die rechte Platte."}); gate(X + 26, H, [n]); foe(k1, X + 31, H + (2.0 if Enemy.ART[k1][0] in ["flieg", "schweb"] else 0.0), 2.5); coins(X + 28, H + 1.1, 5); item("gem", X + 34.5, H + 1.4); coins(X + 38, H + 0.2, 4, 0.0, 1.2)
	zone(X + 9, Y + 3, 16, "Eine Seilwaage! Ida stellt sich auf die rechte Platte. Theo klettert hoch und springt auf die linke: Sein Gewicht zieht Ida nach oben.", {"until_flag": n, "hint_time": 11.0, "height": 16.0, "cam_dist": 19.0, "cam_pos": Vector3(5, 1.6, 0)}); _fertig({"art": "waage", "x": X, "ende": X + w, "y": Y, "oben": H, "flag": n, "nr_name": "Waage%d" % cnt["Waage"]})

## F Parcours über dem Abgrund: Teile wie beim Klettern, dazu i = Insel zum Verschnaufen (Breite)
func parcours(x: float, y: float, c: float, w: float, teile: Array, text: String):
	var P := _anfang(x, y, w, c); var X := P.x; var Y := P.y; _boden(X, X + 7, Y); _boden(X + w - 6, X + w, Y); _kulisse_luft(X, Y, w); var weg := _teile(X, Y, "lauf%d" % _sn, teile)
	if Welt.cur == "wald": for t in teile: if t[0] == "p": g([X + t[1] - 2.0, Y + t[2] - 3.4, X + t[1], Y + t[2] - 3.0, X + t[1] + 2.0, Y + t[2] - 3.5], {"solid": false, "path": false, "z": -0.9, "back": 1.4, "bottom": Y - 14.0}, 0.0)
	for t in teile: if t[0] in ["s", "t"]: coins(X + t[1] - 0.6, Y + t[2] + 1.2, 2, 0.0, 1.2)
	zone(X + 4, Y + 2, 6, text, {"hint_time": 7.0}); _fertig({"art": "lauf", "x": X, "ende": X + w, "y": Y, "weg": weg})
## G Riffsuche (nur Meer): Scherben hinter Strömungen, in einer Grotte und über dem Riff
func riffsuche(x: float, y: float, c: float, p := {}):
	var w := 52.0; var P := _anfang(x, y, w, c); var X := P.x; var Y := P.y; var tief: bool = L.swim_y > 50; var oben := Y + (14.0 if tief else -Y)
	_boden(X, X + w, Y); _kulisse(X, Y, w); var satz := PackedStringArray(); for i in 3: satz.append("scherbe%d_%d" % [_sn, i])
	# 1 Grotte: Dach und Rückwand, Eingang von links, Gegenströmung
	g([X + 8, Y + 4.6, X + 13, Y + 5.2, X + 18.5, Y + 4.4], {"bottom": Y + 3.0, "path": false}, 0.4); g([X + 17, Y + 3.3, X + 18.5, Y + 3.3], {"bottom": Y - 1.0, "path": false}, 0.0)
	add(Current.new(), "Stroemung", Vector3(X + 12, Y + 1.5, 0), {"size": Vector2(7, 2.8), "schub": Vector2(-9, 0), "boe": 4.4}); add(Scherbe.new(), "Scherbe", Vector3(X + 15.6, Y + 1.6, 0), {"flag": satz[0], "satz": satz, "farbe": Color("ffd75a")})
	# 2 hoch oben zwischen Quallen
	foe("qualle", X + 24, Y + 4.5, 1.8); foe("qualle", X + 29, Y + 5.5, 1.8); add(Scherbe.new(), "Scherbe", Vector3(X + 26.5, minf(Y + 9.5, oben - 1.6), 0), {"flag": satz[1], "satz": satz, "farbe": Color("7af0ff")})
	# 3 versteckt: nur das Zauberlicht zeigt sie
	prop("wrack", X + 37, Y + 0.8, -6.0, 0.9, {"turn": -10.0}); add(Scherbe.new(), "Scherbe", Vector3(X + 37, Y + 3.0, 0), {"flag": satz[2], "satz": satz, "farbe": Color("ff8ae0"), "hidden": true}); foe("krabbe", X + 33, Y, 2.0); luft(X + 30, Y); luft(X + 43, Y)
	add(Gate.new(), "Lichttor", Vector3(X + w - 4, Y, 0), {"open_flags": satz, "need_all": true, "saeule": oben - Y + (1.9 if not tief else 6.0)}); coins(X + 21, Y + 2, 4, 0.0, 1.4); coins(X + 31, Y + 3.5, 4, 0.8, 1.4); item("gem", X + 41, Y + 5)
	zone(X + 5, Y + 3, 6, "Ein Lichttor versperrt das Wasser! Sucht drei Lichtscherben: in der Grotte, weit oben, und eine ist unsichtbar. Idas Zauberlicht: {1:bumper}", {"hint_time": 9.0, "height": 12.0})
	_fertig({"art": "schwimm", "x": X, "ende": X + w, "y": Y, "wege": [[X + 7.6, Y + 1.6], [X + 15.2, Y + 1.5], [X + 7.4, Y + 1.8], [X + 7.0, Y + 6.8], [X + 20, Y + 6.5], [X + 26.5, minf(Y + 8.7, oben - 2.4)], [X + 35, Y + 3.0], ["licht"], [X + 37, Y + 2.3], [X + 44, Y + 3]], "flaggen": satz})
## H Strömungslabyrinth (nur Meer): Felsen von unten und von oben im Wechsel, Strudel dazwischen
func labyrinth(x: float, y: float, c: float):
	var w := 50.0; var P := _anfang(x, y, w, c); var X := P.x; var Y := P.y; var tief: bool = L.swim_y > 50; var oben := Y + 17.0 if tief else 1.4; var H := 14.0 if tief else -Y; _boden(X, X + w, Y); _kulisse(X, Y, w); var wg := []
	for i in 4:
		var q := X + 9 + i * 9.5
		if i % 2 == 0: g([q - 2, Y + H * 0.42, q, Y + H * 0.55, q + 2.4, Y + H * 0.45], {"bottom": Y - 1.0, "path": false}, 0.6); wg.append([q, Y + H * 0.55 + 1.4]); coins(q - 1.1, Y + H * 0.55 + 1.6, 3)
		else: g([q - 2.2, oben, q + 2.2, oben - 0.2], {"bottom": Y + H * 0.34, "path": false}, 0.5); wg.append([q, Y + 1.4]); coins(q - 1.1, Y + 1.2, 3)
		if i < 3: add(Current.new(), "Stroemung", Vector3(q + 4.7, Y + H * 0.45, 0), {"size": Vector2(3.6, H * 0.75), "schub": Vector2(0, 8 if i % 2 == 0 else -8), "boe": 0.0 if i != 1 else 4.0}); foe("kugelfisch" if i % 2 else "qualle", q + 4.7, Y + H * 0.5, 1.5)
	luft(X + 24, Y); luft(X + w - 5, Y); wg.append([X + w - 4, Y + 2.5]); item("gem", X + 9 + 9.5 * 2, Y + H * 0.55 + 2.8); zone(X + 4, Y + 3, 6, "Ein Felsenlabyrinth! Oben drüber, unten durch. Die Strudel schieben gegen euch.", {"hint_time": 7.0, "height": 12.0}); _fertig({"art": "schwimm", "x": X, "ende": X + w, "y": Y, "wege": wg, "flaggen": []})
func _kulisse_luft(X: float, Y: float, w: float):
	match Welt.cur:
		"wald": cliff([X + 8, Y + 4, X + w * 0.45, Y + 6], -9.8); fall(X + w * 0.5, Y + 5.5, -10.2, 6.0, 15.0); cliff([X + w * 0.57, Y + 6, X + w - 8, Y + 4], -9.8)
		"dino": cliff([X + 8, Y + 3, X + w * 0.5, Y + 6, X + w - 8, Y + 3], -10.0)
		"zucker": for i in 3: prop("eistuete", X + w * (0.3 + i * 0.2), Y - 7.0, -6.0, 1.6)
		"wolken": for i in 4: prop("ballon", X + w * (0.15 + i * 0.23), Y + r.randf_range(-2, 5), -9.0, 1.0, {"float_amp": 0.5})

# ------------------------------------------------------------------ Kapitel 1
func wald1():
	begin("wald1", "Die Lichtung am Portal", "forest", "morgen", 200, -5.0)
	sammeltor(51.6, 0.6, 0.5, ["treppe", "licht", "leiter"], {"text": "Ein Lichttor! Es braucht drei Lichtscherben. Sucht überall, auch hoch oben! Idas Zauberlicht ({1:bumper}) zeigt Verstecktes.", "foes": [["pilz", 20.0, 0]]})
	zweiwege(87.2, 5.6, 1.5, "schleim", "flatter"); arena(135.6, 0.4, 2.3, ["pilz,pilz", "schleim,flatter", "pilz,schleim,flatter"])
	steig(151.5, 0.4, 18, 15.5, [["s", 4.5, 3.2], ["s", 9.8, 6.4], ["r", 9.3, 6.4, 5.2], ["s", 6.3, 11.4], ["s", 12.8, 13.9]]); cp(2.5, 149.5, 0.4)
	zone(147.5, 2, 8, "Da geht es steil nach oben! Hüpft von Vorsprung zu Vorsprung. An der Ranke klettert ihr mit dem Stick nach oben.", {"hint_time": 8.0})
	parcours(186.5, 0.4, 3.5, 51, [["s", 10.5, 1.4], ["p", 15.2, 0.4, 17.0], ["s", 19.8, 5.2], ["m", 25.4, 5.4, Vector3(3.0, 0, 0), 5.0], ["s", 32.2, 6.2], ["w", 37.6, 11.4], ["s", 42.4, 5.4, 3.6]], "Ein Hüpfweg über die Schlucht! Der lila Pilz federt. Und für den letzten hohen Felsen hilft Idas Wolke.")
	g([-14, 3, -4, 2.2, 6, 0.4, 10, 0, 30, 0]); portal(3.6, 0.7, false); cliff([-20, 9, -2, 8, 6, 7], -8.5); fall(9.5, 7.6, -9.5, 4.5, 12.6); cliff([12, 7, 26, 8.5], -9.0)
	npc("eule", "Professor Eulalius", 14.5, 0, 2.1, "Hu-huu! Das Portal hat euch ausgespuckt! Willkommen im Zauberwald!\nTheo|Boah, ist das schön hier! Und wer bist du?\nIch bin Professor Eulalius. Ich weiß alles. Na ja, außer, wo meine Brille ist.\nIda|Auf deinem Schnabel!\nPotzblitz! Hört zu: Das Portal ist kaputt. Euch fehlt ein Sternsplitter, um weiterzuspringen.\nTheo ist stark, Ida kann zaubern. Nur zusammen kommt ihr ans Ziel. Hu-huu!", {"flag": "intro", "card": "eule", "auto_": true, "faces_left": true, "lines_after": "Immer nach rechts, ihr Helden! Und haltet zusammen!"})
	zone(8, 2, 8, "Laufen mit {0:move}, springen mit {0:jump}. In der Luft noch mal drücken: Doppelsprung!"); coins(18, 1.0, 5); coins(29.5, 1.6, 6, 1.4); zone(26, 2, 6, "Über den Fluss! Springt und drückt in der Luft noch einmal. Ida schwebt, wenn sie die Taste hält.")
	g([35, 0, 44, 0.6, 60, 0.6]); foe("pilz", 43, 0.6); foe("pilz", 48.5, 0.6, 2.5); zone(39, 2, 6, "Freche Pilze! Hüpft drauf. Oder Theo: {0:attack}  Ida: Funken mit {1:attack}"); item("karte:pilz", 46, 3.4)
	add(PushStone.new(), "Schiebestein", Vector3(53.5, 0.65, 0)); zone(53, 2, 7, "Die Wand ist zu hoch! Theo kann den Steinblock bis zur Wand schieben. Dann klettert ihr drüber."); coins(56, 3.4, 3)
	g([60, 5.6, 92, 5.6, 104, -2.6]); cp(1, 62, 5.6); prop("arch", 62.5, 5.6, -3.4, 0.9, {"turn": 0.0})
	add(Plate.new(), "Platte", Vector3(66.5, 5.6, 0), {"flag": "platte1"}); gate(71.5, 5.6, ["platte1", "tor1"]); add(MagicCrystal.new(), "Zauberkristall", Vector3(76, 5.6, 0), {"flag": "tor1", "done_text": "Das Tor bleibt jetzt offen. Theo kann nachkommen!"})
	zone(66, 7, 8, "Ein Zaubertor! Theo stellt sich auf die Platte. Ida läuft durch und weckt den Kristall mit {1:ability}.", {"until_flag": "tor1", "cam_dist": 17.0, "cam_pos": Vector3(3, 0.5, 0)}); coins(73.5, 6.6, 2)
	item("star", 80, 13.2); zone(80, 7, 5, "Ein Stern, ganz oben! Räuberleiter: Theo drückt {0:bumper}, wenn Ida neben ihm steht.", {"hint_time": 7.0})
	add(Cracked.new(), "Rissfels", Vector3(85, 5.6, 0), {"height": 4.2, "wall": true}); npc("fuchs", "Blaufuchs", 90, 5.6, 1.3, "Fiep! Ihr habt den Felsen kaputt gemacht! Endlich kann ich wieder raus!\nKleiner Tipp: Ida kann mit ihrem Zauberlicht Verstecktes finden. Auch unten am See!", {"card": "fuchs", "voice": "talk_fox", "flag": "fuchs", "faces_left": true})
	coins(94, 5.4, 1); coins(97, 3.4, 1); coins(100, 1.2, 1)
	mover("log", 107, -4.0, 3.4, {"travel": Vector3(4.5, 0, 0), "period": 6.5}); mover("mush_big", 116.5, -1.6, 3.6); mover("mush_violet", 121.4, -1.2, 2.8, {"bounce": 18.0}); coins(121.4, 2.2, 4, 0.8); cliff([104, 4, 112, 5.5], -9.5); fall(114.4, 5.2, -10.2, 4.2, 10.2); cliff([117, 5.6, 128, 4], -9.5)
	mover("cloudplat", 112, 2.0, 3.0, {"hidden": true}); mover("cloudplat", 108, 4.8, 3.0, {"hidden": true}); item("star", 108, 12.0); zone(104, 0, 7, "Wer hier wohl etwas versteckt hat? Idas Zauberlicht: {1:bumper}")
	g([126, 0, 133, 0.4, 151.5, 0.4]); g([151.5, 0.4, 166, 0.4]); cp(2, 128, 0.1); foe("schleim", 134, 0.4); item("karte:schleim", 131.5, 3.6); item("pflanze:himbeere", 130, 0.95); chest(133.5, 0.4, "coins:15,gem:2", {"hidden": true})
	add(QuizGate.new(), "Quiztueren", Vector3(143, 0.4, 0), {"flag": "quiz1", "filters": PackedStringArray(["", "bild", ""])}); gate(150.5, 0.4, ["quiz1"]); npc("eule", "Professor Eulalius", 137.4, 0.4, 1.9, "Hu-huu! Meine drei Zaubertüren! Stellt euch gemeinsam vor die richtige Antwort.", {"faces_left": true})
	cp(3, 153, 0.4); add(BeamPuzzle.new(), "Lichtbruecke", Vector3(156, 0.4, 0), {"mirrors": PackedVector2Array([Vector2(7, 0)]), "mirror_start": PackedFloat32Array([15.0]), "receiver": Vector2(7, 7.2), "bridge_from": Vector2(10, 0), "bridge_len": 16.0, "flag": "bruecke1"})
	zone(159, 2, 13, "Eine Lichtbrücke! Ida weckt links den Lichtkristall ({1:ability}). Theo dreht den Spiegel ({0:interact} halten).", {"until_flag": "bruecke1", "cam_dist": 20.0, "cam_pos": Vector3(3, 1.6, 0), "hint_time": 9.0})
	item("star", 174, 7.9); coins(168, 1.6, 12, 0.0, 1.15); fall(174, 3.0, -9.0, 6, 24); cliff([160, 3.4, 170.8, 3.4], -8.2); cliff([177.2, 3.4, 200, 7], -8.2)
	g([182, 0.4, 192, 0.4, 214, 3]); item("fossil:ammonit", 184.5, 3.4); portal(193, 0.4); zone(188, 2, 6, "Stellt euch gemeinsam ins Portal!"); prop("tree_giant", 200, 1.0, -5.5, 0.8)
	finish()

# ------------------------------------------------------------------ Kapitel 2
func wald2():
	begin("wald2", "Die Schlucht der Wasserfälle", "forest", "tag", 244, -6.0, {}, {"fish": 18, "y": 3.0})
	waage(54.5, 2, 1.3, "pilz"); sortieren(74.0, 11, 1.6, "fliegen")
	steig(103.5, 11, 18, 15, [["s", 5.0, 3.2], ["w", 10.4, 8.5], ["s", 6.0, 11.5], ["s", 12.9, 13.8]]); cp(2.5, 105.5, 11); zweiwege(136.0, 18, 3.3, "pilz", "flatter"); steig(212, 0.6, 24, -15, [], {"boden": false, "wand": false})
	ro = Vector3(_o(211.9).x - 18.0, 0, 0); roh = true; g([230, 15.6, 236, 14.2, 246, 5.6, 254, 0.6], {}, 0.7); coins(234, 16.0, 3); coins(239, 12.6, 3); coins(244, 8.4, 3); roh = false; ro = Vector3.ZERO
	sammeltor(220.0, 0, 4.3, ["ranke", "fels", "wolke"], {"foes": [["schleim", 26.0, 0]]}); stoppen(220.2, 0, 4.5, "nut", "nuss", "Die Riesennuss", "eichhorn")
	zone(101.5, 13, 4, "Der nächste Vorsprung ist zu hoch für einen Doppelsprung! Ida zaubert mit {1:ability} eine Wolke als Zwischenstufe.", {"hint_time": 9.0})
	g([-14, 2, 0, 0.5, 18, 0]); portal(3, 0.45, false); for x in [14, 33, 50]: cliff([x, 8 + r.randf() * 2, x + 9, 9], -9.0)
	for x in [27.0, 45.5]: fall(x, 8.5, -9.6, 7.0, 14.5)
	coins(12, 1.1, 4); zone(12, 2, 6, "Hopp, hopp! Von Fels zu Fels. Ida kann mit {1:ability} Wolken zaubern, auf denen ihr beide steht."); g([22, 1, 27, 1], {}, 0.0); coins(18.8, 2.4, 3, 0.8); mover("lift", 30.5, 1.8, 3.0, {"travel": Vector3(0, 2.6, 0), "period": 5.0}); g([34, 3.6, 39.5, 3.6], {}, 0.0); foe("flatter", 36.8, 5.8, 2.2); mover("lift", 42.5, 3.4, 3.0, {"travel": Vector3(4.2, 0, 0), "period": 5.5}); coins(43, 5.2, 4)
	mover("cloudplat", 40, 7.6, 3.0, {"hidden": true}); item("star", 40, 14.6); item("karte:flatter", 36.8, 8.2); foe("flatter", 57, 4.4, 2.6)
	g([49.5, 2, 68.6, 2]); cp(1, 52, 2); add(CrankLift.new(), "Kurbelaufzug", Vector3(61.5, 2, 0), {"lift_offset": Vector3(5.2, 0.03, 0), "rise": 9.0, "auto_flag": "lift_auto"}); zone(60, 4, 12, "Theo hält {0:interact} an der Kurbel. Ida fährt mit dem Aufzug nach oben!", {"until_flag": "lift_auto", "cam_dist": 21.0, "cam_pos": Vector3(4, 3, 0), "hint_time": 8.0})
	g([68.6, 11, 84.6, 11]); add(MagicCrystal.new(), "Zauberkristall", Vector3(72, 11, 0), {"flag": "lift_auto", "done_text": "Der Aufzug fährt jetzt von allein. Theo, steig ein!"}); foe("pilz", 77, 11); foe("flatter", 80, 14, 2.5); item("star", 78, 18.4); coins(75, 12, 5)
	g([84.6, 8.4, 96.4, 8.4], {"grass": 0.2, "flowers": 0.0, "path": false}, 0.0); add(Pool.new(), "Becken", Vector3(90.5, 9.7, 0), {"width": 11.8}); add(QuizGate.new(), "Quizteich", Vector3(90.5, 11, 0), {"style": "teich", "flag": "quiz2", "difficulty": 2, "filters": PackedStringArray(["ton", "", "bild"])})
	g([96.4, 11, 103.5, 11]); g([103.5, 11, 112, 11]); gate(99, 11, ["quiz2"]); cp(2, 101.5, 11); add(Sprout.new(), "Zauberpflanze", Vector3(110.7, 11, 0), {"height": 7.3, "flag": "hebel2"}); zone(107, 13, 9, "Ida hält {1:ability}: Die Pflanze wächst. Theo klettert hoch (nach oben drücken)!", {"until_flag": "hebel2", "cam_dist": 19.0, "cam_pos": Vector3(1, 2.4, 0), "hint_time": 8.0}); foe("schleim", 105, 11, 2.0)
	g([112, 18, 122, 18]); add(Lever.new(), "Hebel", Vector3(115.5, 18, 0), {"flag": "hebel2"}); zone(115, 20, 6, "Theo, zieh den Hebel mit {0:interact}! Dann bleibt die Pflanze stehen und die Brücke klappt herunter.", {"until_flag": "hebel2"}); add(Drawbridge.new(), "Zugbruecke", Vector3(122, 18, 0), {"length": 10.0, "flag": "hebel2"}); coins(123, 19, 7); item("key", 119, 27.3); zone(119, 20, 3, "Ganz hoch oben glitzert ein Schlüssel! Räuberleiter mit {0:bumper}, dann in der Luft noch mal springen. Oder eine Wolke mitten im Sprung?")
	g([132, 18, 141, 18, 150, 15.5, 160, 14, 168, 11]); cp(3, 134.5, 18); prop("nest", 137, 18.2, -3.2, 1.2); sturm(144, 17.1, 62.0, "regen", "nut", "Freche Eichhörnchen werfen mit Nüssen! Weg von den roten Kreisen!"); prop("sign", 140, 18, -1.6, 1.0, {"turn": 0.0}); zone(139, 20, 5, "Pssst … Hört ihr das Kichern in den Bäumen?")
	coins(150, 16.6, 4); coins(158, 15.4, 3); g([171.4, 11, 180, 9, 188, 6]); coins(167.8, 13, 4, 1.0); coins(176, 11.2, 4); g([191.4, 6, 202, 3, 212, 0.6]); coins(188, 8, 4, 1.0); coins(197, 5.6, 4)
	g([212, 0.6, 218, 0, 246, 0, 258, 2]); cp(4, 217.5, 0.1); npc("schnecke", "Schnarchschnecke", 222, 0, 1.4, "Gäääähn … Oh. Besuch. Habt ihr die Nuss gesehen? Die hat mich geweckt.\nSetzt euch doch. Schaut mal aufs Wasser. Ist das nicht schön ruhig hier?\nIda|Ja. Hier könnte man stundenlang Fische zählen.\nDas mach ich seit Dienstag. Ich bin bei drei.", {"card": "schnecke", "voice": "talk_snail", "flag": "schnecke"})
	zone(228, 2, 16, "Eine kleine Pause am Wasserfall. Hier gibt es viel zu entdecken!", {"cam_dist": 21.0, "cam_pos": Vector3(0, 2.6, 0), "music": "village"}); fall(230, 9.5, -9.6, 8, 15.5); cliff([216, 9, 225.5, 10], -9.0); cliff([234.5, 10, 246, 9], -9.0)
	mover("mush_big", 226, 3.2, 3.4); mover("mush_violet", 230, 5.8, 2.8, {"hidden": true}); item("star", 230, 13.0); item("fossil:urfisch", 226, 4.4); item("pflanze:schirmpilz", 233, 0.6, true); chest(236, 0, "coins:30,gem:3", {"locked": true}); portal(241, 0)
	finish()

# ------------------------------------------------------------------ Kapitel 3
func wald3():
	begin("wald3", "Das Reich des Pilzkönigs", "village", "abend", 226, -5.0, {"species": PackedStringArray(["tree_oak_a", "tree_teal", "mush_violet", "tree_fir", "mush_big"])}, {"fireflies": true, "butterflies": 12, "birds": 3})
	sammeltor(74.0, 0, 1.3, ["pilz", "leiter", "treppe"], {"foes": [["pilz", 18.0, 0]]}); sortieren(97.2, 0, 2.3, "buchstaben", 8)
	steig(116, 0, 19, 16, [["s", 4.6, 3.2], ["b", 9.8, 9.9, 4.2, 14.6], ["s", 6.4, 12.9], ["s", 13.2, 14.6]]); cp(2.5, 115.6, 0); waage(119.6, 0, 3.3, "pilz"); arena(161.5, 0, 4.3, ["pilz,pilz,flatter", "schleim,schleim,flatter", "gross,pilz"], "schleim")
	zone(112.5, 2, 5, "Der Pilzberg! Oben hilft nur die Räuberleiter: Theo wirft Ida mit {0:bumper} hoch. Sie weckt oben den Kristall und holt den Aufzug.", {"hint_time": 10.0})
	g([-14, 2, 0, 0.3, 8, 0, 74, 0], {}, 0.35); portal(3, 0.2, false)
	for h in [["house_red", 13, 1.0], ["house_blue", 25, 1.1], ["house_yellow", 44, 1.0], ["house_red", 57, 1.15]]: prop(h[0], h[1], 0.2, -4.4, h[2], {"turn": r.randf_range(-14, 14)})
	for x in [9.0, 19.5, 31.0, 40.0, 51.0, 64.0]: prop("lantern", x, 0, -1.9, 1.0, {"glow_color": Color("ffc070"), "glow_range": 7.0, "turn": 0.0})
	add(Campfire.new(), "Lagerfeuer", Vector3(19.5, 0, 0)); zone(15, 2, 8, "Das Pilzdorf! Schaut euch in Ruhe um und redet mit allen."); npc("frosch", "Quakmeister Willi", 21.8, 0, 1.3, "Quak! Wollt ihr mein neues Lied hören? Es heißt: Quak.\nQuak quak quaaaak, quak quak!\nTheo|Das war … sehr quak.\nDanke! Passt gut auf: Der Pilzkönig hinter dem Wald grummelt seit Tagen. Sein Schild ist reine Zauberei!", {"card": "frosch", "voice": "talk_frog", "flag": "frosch", "faces_left": true})
	prop("stall", 34.5, 0, -2.0, 1.0, {"turn": 0.0}); npc("eichhorn", "Händler Nussbaum", 34.5, 0, 1.5, "Hereinspaziert! Feinste Mode für feinste Weltenspringer!\nMünzen her, Mantel hin! Nüsse nehme ich natürlich auch.", {"card": "eichhorn", "voice": "talk_squirrel", "action": "shop"}); npc("igel", "Igelina Blütenstich", 48.5, 0, 1.35, "", {"card": "igel", "voice": "talk_hedgehog", "action": "igel"})
	mover("mush_big", 27.5, 2.6, 3.2); mover("mush_violet", 31, 5.0, 2.8); item("pflanze:glockenblume", 31, 5.9); item("star", 25.5, 13.6); mover("cloudplat", 25.5, 6.4, 2.8, {"hidden": true}); item("pflanze:funkelfarn", 12, 0.6, true); mover("mush_violet", 60, 2.4, 2.6, {"bounce": 19.0}); mover("mush_big", 64, 6.4, 3.4); item("pflanze:sonnenauge", 64, 7.3); coins(58, 1, 3); coins(63, 8.6, 3, 0.3); item("fossil:farn", 69, 0.7, true); coins(37, 1, 4); coins(9, 1.1, 3)
	cp(1, 71, 0); g([74, 0, 116, 0], {}, 1.0); zone(84, 2, 14, "Die Steine wollen Musik! Aber in welcher Reihenfolge? Idas Zauberlicht ({1:bumper}) zeigt das Wandbild.", {"until_flag": "symbole", "cam_dist": 17.5, "cam_pos": Vector3(0, 1.2, 0), "hint_time": 9.0, "music": "ruins", "mood": "zauber"}); add(SymbolPuzzle.new(), "Symbolraetsel", Vector3(84, 0, 0), {"flag": "symbole"}); gate(93.5, 0, ["symbole"]); prop("pillar", 76.5, 0, -2.4); prop("pillar_broken", 91.4, 0, -2.4)
	cp(2, 96, 0); foe("gross", 105.5, 0, 4.0, {"flag": "schleim_weg", "keep": true}); gate(114.5, 0, ["schleim_weg"]); zone(100, 2, 6, "Ein Riesenschleim! Ida friert ihn mit Funken ein ({1:attack}). Dann haut Theo drauf ({0:attack})!", {"until_flag": "schleim_weg", "hint_time": 8.0})
	g([116, 0, 136, 0]); cp(3, 118, 0); add(TeamCannon.new(), "Teamkanone", Vector3(126, 0, 0), {"targets": PackedVector2Array([Vector2(12, 5), Vector2(17, 7), Vector2(23, 2.6)]), "flag": "kanone"}); zone(125, 2, 14, "Die Zugbrücke klemmt! Ida lädt links ({1:ability} halten). Theo zielt ({0:interact} halten) und feuert ({0:attack}).", {"until_flag": "kanone", "hint_time": 9.0})
	add(Drawbridge.new(), "Zugbruecke", Vector3(136, 0, 0), {"length": 8.0, "flag": "kanone"}); add(Drawbridge.new(), "Zugbruecke", Vector3(152, 0, 0), {"length": 8.0, "flag": "kanone", "dir": -1.0}); fall(144, 6.5, -9.0, 8, 27.5); cliff([128, 6, 139.6, 6.6], -8.4); cliff([148.4, 6.6, 162, 6], -8.4); coins(138, 1.1, 11, 0.0, 1.2); item("star", 144, 7.7)
	g([152, 0, 168, 0]); cp(4, 160, 0); item("star", 157, 11.8); mover("mush_violet", 154.5, 2.6, 2.6, {"bounce": 16.0}); zone(164, 2, 6, "Hinter dem Tor wohnt der Pilzkönig. Holt noch mal tief Luft!", {"until_flag": "koenig"}); prop("arch", 167, 0, -1.6, 1.25, {"turn": 0.0}); for x in [156.0, 163.0]: prop("lantern", x, 0, -1.9, 1.0, {"glow_color": Color("c080ff"), "turn": 0.0})
	g([168, 0, 202, 0], {"flowers": 0.4}, 0.8); add(BossWelt.new(), "Koenig", Vector3(185, 0, 0), {"kind": "koenig", "flag": "koenig"}); for x in [173.0, 178.5, 191.5, 197.0]: prop("mush_glow", x, 0, -2.6, 2.6, {"glow_color": Color("b070ff"), "glow_range": 6.0})
	g([202, 0, 226, 0, 240, 2]); portal(213, 0, true, {"need_flag": "koenig", "color": Color("ffb0f0")}); zone(207, 2, 6, "Der Sternsplitter leuchtet! Springt gemeinsam ins Portal!"); prop("tree_giant", 221, 0.4, -5.5, 0.9); prop("crystal_pink", 209, 0, -2.6, 1.2); prop("crystal_blue", 217, 0, -2.4, 1.1)
	finish()
