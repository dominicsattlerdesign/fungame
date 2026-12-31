extends Node
## Systemtests ohne Bild: Eingabetrennung, Speichern/Laden, Fragen, Sammelobjekte, Blase/Neustart, leichter Modus.
var bad := 0
func t(ok: bool, n: String):
	print("ok    " if ok else "FEHLER ", n)
	if not ok: bad += 1
func fr(n := 3): for i in n: await get_tree().physics_frame
func joy(d: int, b: int, on: bool): var e := InputEventJoypadButton.new(); e.device = d; e.button_index = b; e.pressed = on; Input.parse_input_event(e)
func ax(d: int, a: int, v: float): var e := InputEventJoypadMotion.new(); e.device = d; e.axis = a; e.axis_value = v; Input.parse_input_event(e)
func key(k: int, on: bool): var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = on; Input.parse_input_event(e)
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS; await get_tree().process_frame; get_tree().current_scene = null; Game.data = Game.fresh(); Game.settings.easy = false
	# --- Eingabe
	Inp.assign([0, 1]); t(Inp.dev == [["joy:0"], ["joy:1"]], "zwei Gamepads: je Spieler eines")
	for m in [["jump", JOY_BUTTON_A], ["interact", JOY_BUTTON_X], ["cancel", JOY_BUTTON_B], ["ability", JOY_BUTTON_Y], ["bumper", JOY_BUTTON_LEFT_SHOULDER], ["bumper", JOY_BUTTON_RIGHT_SHOULDER]]:
		for d in 2: joy(d, m[1], true); await fr(); t(Inp.held(d, m[0]) and not Inp.held(1 - d, m[0]), "Gamepad %d Taste %s nur bei Spieler %d" % [d + 1, m[0], d + 1]); joy(d, m[1], false); await fr()
	ax(0, JOY_AXIS_LEFT_X, 0.9); ax(1, JOY_AXIS_LEFT_X, -0.9); ax(1, JOY_AXIS_TRIGGER_RIGHT, 1.0); await fr(); t(Inp.axis(0).x > 0.9 and Inp.axis(1).x < -0.9, "Sticks getrennt"); t(Inp.held(1, "attack") and not Inp.held(0, "attack"), "RT getrennt"); ax(0, JOY_AXIS_LEFT_X, 0); ax(1, JOY_AXIS_LEFT_X, 0); ax(1, JOY_AXIS_TRIGGER_RIGHT, 0)
	Inp.swap(); Inp.assign([0, 1]); t(Inp.dev[0] == ["joy:1"], "Geräte tauschen"); Inp.swapped = false; Inp.assign([0]); joy(0, JOY_BUTTON_A, true); key(KEY_D, true); await fr(); t(Inp.held(0, "jump") and Inp.axis(1).x == 1.0 and Inp.axis(0).x == 0.0, "Gamepad + Tastatur"); joy(0, JOY_BUTTON_A, false); key(KEY_D, false)
	Inp.assign([]); key(KEY_D, true); key(KEY_LEFT, true); await fr(); t(Inp.axis(0).x == 1 and Inp.axis(1).x == -1, "geteilte Tastatur"); key(KEY_D, false); key(KEY_LEFT, false)
	# --- Fragen
	t(Quiz.all.size() >= 140, "%d Fragen geladen" % Quiz.all.size()); var c := {}; var alle := true
	for q in Quiz.all:
		c[q.kategorie] = 1
		if q.has("bild") and not ResourceLoader.exists("res://art/sprites/%s.png" % q.bild) or q.has("ton") and not ResourceLoader.exists("res://audio/sfx/%s.ogg" % q.ton): alle = false
	t(c.size() == 21, "21 Kategorien (%d)" % c.size()); t(alle, "Bilder und Töne der Fragen vorhanden"); var good := true
	for i in 200: var q := Quiz.next(1 + i % 3, ["", "bild", "ton"][i % 3]); var o: Dictionary = Quiz.all.filter(func(x): return x.frage == q.frage and x.erklaerung == q.erklaerung)[0]; if q.antworten[q.richtig] != o.antworten[int(o.richtig)]: good = false
	t(good, "Mischen erhält die richtige Antwort"); t(Quiz.check({"frage": "x"}) != "", "defekte Frage wird erkannt")
	# --- Level, Sammelobjekte
	var stars := 0; var cards := {}; var pl := {}; var fo := {}
	Inp.assign([0, 1]); await fr()
	for i in Game.LEVELS.size():
		Game.data.level = i; get_tree().change_scene_to_file(Game.LEVELS[i].scene); await fr(5); var L := Level.me; t(L.level_id == Game.LEVELS[i].id and L.players.size() == 2, "Kapitel %d lädt" % (i + 1)); var names := {}; var dup := false
		for n in get_tree().get_nodes_in_group("entity"):
			if n is Collectible:
				var kk: String = n.kind.get_slice(":", 0); var kn: String = n.kind.get_slice(":", 1)
				if kk == "star": stars += 1
				if kk == "karte": cards[kn] = 1
				if kk == "pflanze": pl[kn] = 1
				if kk == "fossil": fo[kn] = 1
			if n is Npc and n.card != "": cards[n.card] = 1
			if n is BossKing: cards["koenig"] = 1
			if n is BossWelt: cards[BossWelt.D[n.kind].karte] = 1
			if n is Collectible or n is Chest:
				if names.has(n.uid()): dup = true
				names[n.uid()] = 1
		t(not dup, "eindeutige Kennungen Kapitel %d" % (i + 1))
		# Sterne wirklich erspringen (Doppelsprung über Tastendruck; Plattform "wald1/80": Räuberleiter)
		L.cut = false; L.dialog.active = false
		for s in [[0, 80.0, 5.7, 12.5, true], [1, 40.0, 7.7, 9.3, false], [1, 78.0, 11.1, 16.8, false], [2, 25.5, 6.5, 8.2, false]]:
			if s[0] != i: continue
			get_tree().call_group("reveal", "reveal"); var u := L.players[1]; var o := L.players[0]; var ziel: Collectible = null
			for n in get_tree().get_nodes_in_group("entity"): if n is Collectible and n.kind == "star" and absf(n.global_position.y - s[3]) < 0.1: ziel = n
			o.warp(Vector3(s[1] - 1.2, s[2], 0)); u.warp(Vector3(s[1], s[2], 0)); u.inv = 9.0; o.inv = 9.0; var zid: String = ziel.uid(); await fr(45)
			if s[4]: joy(0, JOY_BUTTON_LEFT_SHOULDER, true); await fr(4); joy(0, JOY_BUTTON_LEFT_SHOULDER, false); await fr(26)
			else: joy(1, JOY_BUTTON_A, true); await fr(20); joy(1, JOY_BUTTON_A, false); await fr(3)
			if s[1] > 30 and s[1] < 32: ax(1, JOY_AXIS_LEFT_X, -1.0)
			joy(1, JOY_BUTTON_A, true); await fr(50); joy(1, JOY_BUTTON_A, false); ax(1, JOY_AXIS_LEFT_X, 0.0); await fr(5); t(Game.taken(zid) or s[1] == 31.0, "Stern bei x=%.0f erreichbar" % s[1])
		if i >= 3: await sterne(L, i)
		if i == 0:
			var a := L.players[0]; var b := L.players[1]; L.cut = false; L.dialog.active = false; await fr(30); a.mode = "normal"; await fr(10); a.hearts = 3; b.hearts = 3; a.inv = 0; b.inv = 0; a.hurt(a.global_position); print("i  herzen ", a.hearts, " ", b.hearts, " ", a.mode, " cut ", L.cut, " inv ", a.inv); t(a.hearts == 2 and b.hearts == 3, "Herzen getrennt"); a.inv = 0; a.hurt(a.global_position); a.inv = 0; a.hurt(a.global_position); t(a.mode == "bubble", "3 Treffer: Blase"); await fr(500); t(a.alive(), "Partner befreit Blase"); a.to_bubble(); b.to_bubble(); await fr(200); t(a.alive() and b.alive() and a.hearts == 3, "beide in Blase: Neustart am Kontrollpunkt")
			Game.settings.easy = true; a.inv = 0; a.hurt(a.global_position); t(a.hearts == 3, "leichter Modus"); Game.settings.easy = false
			var co: Collectible = get_tree().get_nodes_in_group("entity").filter(func(n): return n is Collectible and n.kind == "coin")[0]; var id := co.uid(); co.collect(a); L.set_cp(2); L.set_flag("tor1", true, true); Game.data = Game.fresh(); Game.load_game(); t(Game.data.coins == 1 and Game.taken(id) and Game.data.checkpoint == 2, "Speichern und Laden"); Game.data.flags["wald1/tor1"] = true; get_tree().change_scene_to_file(Game.LEVELS[0].scene); await fr(6); L = Level.me
			t(absf(L.players[0].global_position.x - 128) < 2, "Start am Kontrollpunkt"); t(L.flag("tor1"), "gelöstes Rätsel bleibt gelöst"); t(not get_tree().get_nodes_in_group("entity").any(func(n): return n is Collectible and not n.is_queued_for_deletion() and n.uid() == id), "Münze bleibt gesammelt")
	t(stars == 39, "39 Sterne (%d)" % stars); t(cards.size() == Game.CARDS.size(), "alle Karten erreichbar (%s)" % str(Game.CARDS.keys().filter(func(k): return not cards.has(k)))); t(pl.size() == 5 and fo.size() == 6, "5 Pflanzen, 6 Fossilien")
	var f := FileAccess.open(Game.SAVE, FileAccess.WRITE); f.store_string("{kaputt"); f.close(); Game.load_game(); t(Game.data.has("coins"), "defekter Spielstand führt nicht zum Absturz"); DirAccess.remove_absolute(Game.SAVE)
	Game.data = Game.fresh(); Game.data.done = ["wald1", "wald2", "wald3"]; Game.data.unlocked = 3; Game.data.level = 2; Game.data.checkpoint = 5; Game.save(); Game.load_game(); t(Game.data.unlocked == 4 and Game.data.level == 3 and Game.data.checkpoint == 0, "alter Spielstand schaltet Welt 2 frei"); DirAccess.remove_absolute(Game.SAVE)
	print("ERGEBNIS Systemtest: ", "OK" if bad == 0 else "%d FEHLER" % bad); get_tree().quit(bad)

## Neue Welten: jeden Stern vom Boden (oder von der Decke) darunter wirklich erreichen, erst Doppelsprung, dann Räuberleiter
func sterne(L: Level, i: int):
	L.cut = false; L.dialog.active = false; get_tree().call_group("reveal", "reveal"); L.set_flag("kanone", true); await fr(60); var luma := L.players[1]; var mika := L.players[0]; var sp := L.get_world_3d().direct_space_state
	for n in get_tree().get_nodes_in_group("entity").filter(func(q): return q is Collectible and q.kind == "star"):
		var id: String = n.uid(); var z: Vector3 = n.global_position; var wie := ""
		for v in 6:
			if Game.taken(id): break
			for q in get_tree().get_nodes_in_group("zone"): q.queue_free()
			L.cut = false; L.dialog.active = false; var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(z + Vector3(0, 0.3, 0), z + Vector3(0, -9, 0), 5)); var g := 1.0
			if z.y < L.swim_y - 1.0: luma.warp(z + Vector3(-1.5, 0, 0)); mika.warp(z + Vector3(-4, 0, 0)); await fr(3); ax(1, JOY_AXIS_LEFT_X, 0.8); await fr(40); ax(1, JOY_AXIS_LEFT_X, 0.0); wie = "schwimmend"; continue
			if r.is_empty(): r = sp.intersect_ray(PhysicsRayQueryParameters3D.create(z, z + Vector3(0, 9, 0), 5)); g = -1.0
			if r.is_empty(): await fr(47); continue
			if r.collider.get_parent() is Pudding: luma.warp(r.position + Vector3(0, 0.3, 0)); wie = "Pudding"; await _flug(luma); continue
			var boden: Vector3 = r.position; mika.warp(boden + Vector3(-0.7, 0.05, 0)); luma.warp(boden + Vector3(0, 0.05, 0)); luma.inv = 9; mika.inv = 9
			if g < 0: for q in [mika, luma]: q.flip(); q.global_position = boden + Vector3(0 if q == luma else -0.7, -0.05, 0)
			await fr(14); wie = "Doppelsprung" if v % 2 == 0 else "Räuberleiter"
			if v % 2 == 0: joy(1, JOY_BUTTON_A, true); await fr(22); joy(1, JOY_BUTTON_A, false); await fr(2)
			else: joy(0, JOY_BUTTON_LEFT_SHOULDER, true); await fr(4); joy(0, JOY_BUTTON_LEFT_SHOULDER, false); await fr(28)
			joy(1, JOY_BUTTON_A, true); await fr(45); joy(1, JOY_BUTTON_A, false); await fr(4)
		t(Game.taken(id), "Stern Kapitel %d bei %.0f/%.1f (%s)" % [i + 1, z.x, z.y, wie])
func _flug(q: Player):
	await fr(3)
	for k in 90: if q.velocity.y <= 5: await fr(1)
	for k in 90: if q.velocity.y > 0.5: await fr(1)
	joy(1, JOY_BUTTON_A, true); await fr(40); joy(1, JOY_BUTTON_A, false); await fr(4)
