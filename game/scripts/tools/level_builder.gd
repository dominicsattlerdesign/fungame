extends Node
## Erzeugt die drei Wald-Szenen (levels/wald1-3.tscn) als normale, im Editor bearbeitbare Szenen.
## Aufruf: godot --headless --path game res://scenes/level_builder.tscn    ACHTUNG: überschreibt Handänderungen an den Leveln.
var L: Level
var cnt := {}
var roh := false       ## true = Koordinaten sind schon Weltkoordinaten (Kletterabschnitte)
var r := RandomNumberGenerator.new()

func _ready():
	for b in [wald1, wald2, wald3]: b.call()
	get_tree().quit()
func add(n: Node3D, nm: String, p: Vector3, props := {}, grp := "Objekte") -> Node3D:
	var par: Node = L.get_node_or_null(grp)
	if par == null: par = Node3D.new(); par.name = grp; L.add_child(par); par.owner = L
	cnt[nm] = cnt.get(nm, 0) + 1; n.name = "%s%d" % [nm, cnt[nm]]; n.position = p if roh or grp == "Umgebung" else p + _o(p.x)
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
	var i := 0
	for t in teile:
		i += 1; var px: float = X + t[1]; var py: float = Y + t[2]; var ex = t[3] if t.size() > 3 else null; var nm := ""
		match t[0]:
			"s", "w", "b": nm = _sims(px, py, i, ex if ex is float else 4.6)
			"r": add(Ranke.new(), "Ranke", Vector3(px, py, 0), {"height": ex})
			"m": nm = add(Mover.new(), "Kletterplattform", Vector3(px, py, 0), {"model": {"wolken": "cloudplat", "weltall": "deck", "zucker": "cloudplat"}.get(Welt.cur, "lift"), "width": 3.2, "travel": ex, "period": t[4]}).name
			"p":
				if Welt.cur == "zucker": add(Pudding.new(), "Kletterpudding", Vector3(px, py, 0), {"bounce": ex, "width": 3.0, "farbe": Color("7ae8ff")})
				else: add(Mover.new(), "Kletterpilz", Vector3(px, py, 0), {"model": "mush_violet", "width": 2.6, "bounce": ex})
			"d": add(Geysir.new(), "Kletterdampf", Vector3(px, py, 0), {"lava": false, "hoehe": ex, "periode": 4.0, "dauer": 2.4})
			"t": nm = add(Taktstein.new(), "Klettertakt", Vector3(px, py, 0), {"gruppe": ex, "width": 3.0}).name
		if t[0] == "b":
			var fl := "steig%d" % int(x); var ly: float = weg[-1][2]; var lx: float = X + t[4]
			add(MagicCrystal.new(), "Kletterkristall", Vector3(px + 0.9, py, 0), {"flag": fl, "done_text": "Der Aufzug fährt! Theo, steig ein."}); nm = add(Mover.new(), "Kletteraufzug", Vector3(lx, ly + 0.1, 0), {"model": "lift", "width": 2.8, "travel": Vector3(0, py - ly, 0), "period": 7.0, "need_flag": fl}).name; weg.append(["b", px, py, lx, nm, fl]); continue
		weg.append([t[0], px, py, ex if not ex is Vector3 else t[4], nm])
	roh = false; if not weg.is_empty(): L.steige.append({"x": X, "ende": X + w, "oben": Y + h, "weg": weg})
	L.versatz.append(Vector3(x, w, h)); L.max_x += w
	for n in ["Hintergrund1", "Leben1"]: var q := L.get_node("Umgebung/" + n); q.length += w
## Nur die Kletterteile (Weltkoordinaten), ohne Boden, Wand und Verschiebung
func kletterweg(X: float, Y: float, w: float, h: float, teile: Array):
	var n := L.versatz.duplicate(); var mx := L.max_x; var d := []
	for k in ["Hintergrund1", "Leben1"]: d.append(L.get_node("Umgebung/" + k).length)
	L.versatz = PackedVector3Array(); steig(X, Y, w, h, teile, {"boden": false, "wand": false}); L.versatz = n; L.max_x = mx; L.get_node("Umgebung/Hintergrund1").length = d[0]; L.get_node("Umgebung/Leben1").length = d[1]
func _sims(x: float, y: float, i: int, w: float) -> String:
	if Welt.cur == "weltall": return add(Mover.new(), "Absatz", Vector3(x, y, 0), {"model": "deck", "width": w}).name
	return add(Sims.new(), "Absatz", Vector3(x, y, 0), {"width": w, "saat": i + int(x)}).name
func begin(id: String, title: String, music: String, mood: String, length: float, wy: float, bd := {}, lf := {}):
	L = Level.new(); L.world = Welt.cur; L.name = id.capitalize(); L.level_id = id; L.title = title; L.music = music; L.max_x = length; L.water_y = wy; L.versatz = PackedVector3Array(); L.steige = []; cnt = {}; r.seed = hash(id)
	add(Mood.new(), "Stimmung", Vector3.ZERO, {"preset": mood}, "Umgebung"); bd.merge({"length": length, "water_y": wy, "seed_": hash(id) % 50}); add(Backdrop.new(), "Hintergrund", Vector3.ZERO, bd, "Umgebung"); lf.merge({"length": length, "water_y": wy}); add(Life.new(), "Leben", Vector3.ZERO, lf, "Umgebung")
func finish():
	var p := PackedScene.new(); var e := p.pack(L); var f := "res://levels/%s.tscn" % L.level_id; var s := ResourceSaver.save(p, f); var n := 0
	for k in cnt: n += cnt[k]
	print(f, " Knoten: ", n, " pack ", e, " save ", s); L.free()
## Gelände aus absoluten Punkten [x, y, x, y, ...], danach automatischer Bewuchs
func g(a: Array, props := {}, trees := 1.0) -> Ground:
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

# ------------------------------------------------------------------ Kapitel 1
func wald1():
	begin("wald1", "Die Lichtung am Portal", "forest", "morgen", 200, -5.0)
	steig(151.5, 0.4, 18, 15.5, [["s", 4.5, 3.2], ["s", 9.8, 6.4], ["r", 10.9, 6.4, 5.0], ["s", 6.3, 11.4], ["s", 12.8, 13.9]]); cp(2.5, 149.5, 0.4)
	zone(147.5, 2, 8, "Da geht es steil nach oben! Hüpft von Vorsprung zu Vorsprung. An der Ranke klettert ihr mit dem Stick nach oben.", {"hint_time": 8.0})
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
	steig(103.5, 11, 18, 15, [["s", 5.0, 3.2], ["w", 10.4, 8.5], ["s", 6.0, 11.5], ["s", 12.9, 13.8]]); cp(2.5, 105.5, 11); steig(212, 0.6, 24, -15, [], {"boden": false, "wand": false})
	roh = true; g([230, 15.6, 236, 14.2, 246, 5.6, 254, 0.6], {}, 0.7); coins(234, 16.0, 3); coins(239, 12.6, 3); coins(244, 8.4, 3); roh = false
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
	g([132, 18, 141, 18, 150, 15.5, 160, 14, 168, 11]); cp(3, 134.5, 18); prop("nest", 137, 18.2, -3.2, 1.2); add(Chase.new(), "Nussjagd", Vector3(144, 17.1, 0), {"length": 62.0}); prop("sign", 140, 18, -1.6, 1.0, {"turn": 0.0}); zone(139, 20, 5, "Pssst … Hört ihr das Rumpeln? Macht euch bereit zum Rennen!")
	coins(150, 16.6, 4); coins(158, 15.4, 3); g([171.4, 11, 180, 9, 188, 6]); coins(167.8, 13, 4, 1.0); coins(176, 11.2, 4); g([191.4, 6, 202, 3, 212, 0.6]); coins(188, 8, 4, 1.0); coins(197, 5.6, 4)
	g([212, 0.6, 218, 0, 246, 0, 258, 2]); cp(4, 217.5, 0.1); npc("schnecke", "Schnarchschnecke", 222, 0, 1.4, "Gäääähn … Oh. Besuch. Habt ihr die Nuss gesehen? Die hat mich geweckt.\nSetzt euch doch. Schaut mal aufs Wasser. Ist das nicht schön ruhig hier?\nIda|Ja. Hier könnte man stundenlang Fische zählen.\nDas mach ich seit Dienstag. Ich bin bei drei.", {"card": "schnecke", "voice": "talk_snail", "flag": "schnecke"})
	zone(228, 2, 16, "Eine kleine Pause am Wasserfall. Hier gibt es viel zu entdecken!", {"cam_dist": 21.0, "cam_pos": Vector3(0, 2.6, 0), "music": "village"}); fall(230, 9.5, -9.6, 8, 15.5); cliff([216, 9, 225.5, 10], -9.0); cliff([234.5, 10, 246, 9], -9.0)
	mover("mush_big", 226, 3.2, 3.4); mover("mush_violet", 230, 5.8, 2.8, {"hidden": true}); item("star", 230, 13.0); item("fossil:urfisch", 226, 4.4); item("pflanze:schirmpilz", 233, 0.6, true); chest(236, 0, "coins:30,gem:3", {"locked": true}); portal(241, 0)
	finish()

# ------------------------------------------------------------------ Kapitel 3
func wald3():
	begin("wald3", "Das Reich des Pilzkönigs", "village", "abend", 226, -5.0, {"species": PackedStringArray(["tree_oak_a", "tree_teal", "mush_violet", "tree_fir", "mush_big"])}, {"fireflies": true, "butterflies": 12, "birds": 3})
	steig(116, 0, 19, 16, [["s", 4.6, 3.2], ["b", 9.8, 9.9, 4.2, 14.6], ["s", 6.4, 12.9], ["s", 13.2, 14.6]]); cp(2.5, 115.6, 0)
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
	g([168, 0, 202, 0], {"flowers": 0.4}, 0.8); add(BossKing.new(), "Koenig", Vector3(185, 0, 0)); for x in [173.0, 178.5, 191.5, 197.0]: prop("mush_glow", x, 0, -2.6, 2.6, {"glow_color": Color("b070ff"), "glow_range": 6.0})
	g([202, 0, 226, 0, 240, 2]); portal(213, 0, true, {"need_flag": "koenig", "color": Color("ffb0f0")}); zone(207, 2, 6, "Der Sternsplitter leuchtet! Springt gemeinsam ins Portal!"); prop("tree_giant", 221, 0.4, -5.5, 0.9); prop("crystal_pink", 209, 0, -2.6, 1.2); prop("crystal_blue", 217, 0, -2.4, 1.1)
	finish()
