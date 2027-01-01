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
	for a in OS.get_cmdline_user_args(): if a.begins_with("teil="): teil = int(a.get_slice("=", 1))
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
		if i == 0: Game.data.flags["wald1/bruecke1"] = true   # Lichtbrücke steht schon, darüber hängt ein Stern
		Game.data.level = i; get_tree().change_scene_to_file(Game.LEVELS[i].scene); await fr(5); var L := Level.me; t(L.level_id == Game.LEVELS[i].id and L.players.size() == 2, "Kapitel %d lädt" % (i + 1)); var names := {}; var dup := false
		for n in get_tree().get_nodes_in_group("entity"):
			if n is Collectible:
				var kk: String = n.kind.get_slice(":", 0); var kn: String = n.kind.get_slice(":", 1)
				if kk == "star": stars += 1
				if kk == "karte": cards[kn] = 1
				if kk == "pflanze": pl[kn] = 1
				if kk == "fossil": fo[kn] = 1
			if n is Npc and n.card != "": cards[n.card] = 1
			if n is BossWelt: cards[BossWelt.D[n.kind].karte] = 1
			if n is Collectible or n is Chest:
				if names.has(n.uid()): dup = true
				names[n.uid()] = 1
		t(not dup, "eindeutige Kennungen Kapitel %d" % (i + 1))
		if teil < 0 or i % 2 == teil:
			await sterne(L, i); var da := Game.data.duplicate(true); var fl := 0   # alles gelöst speichern und neu laden: nichts darf fehlen oder abstürzen
			for n in get_tree().get_nodes_in_group("entity"): for k in ["flag", "auto_flag"]: if n.get(k) is String and n.get(k) != "": Game.data.flags[L.level_id + "/" + n.get(k)] = true; fl += 1
			get_tree().change_scene_to_file(Game.LEVELS[i].scene); await fr(40); L = Level.me; var heil := L.players.size() == 2 and L.players[0].alive()
			for n in get_tree().get_nodes_in_group("entity"): if n is BeamPuzzle and n.brb == null or n is Reittier and n.global_position.y < -50: heil = false
			t(heil, "Kapitel %d mit %d gelösten Rätseln neu geladen" % [i + 1, fl]); Game.data = da; get_tree().change_scene_to_file(Game.LEVELS[i].scene); await fr(5); L = Level.me
		if i == 0:
			var a := L.players[0]; var b := L.players[1]; L.cut = false; L.dialog.active = false; await fr(30); a.mode = "normal"; await fr(10); a.hearts = 3; b.hearts = 3; a.inv = 0; b.inv = 0; a.hurt(a.global_position); print("i  herzen ", a.hearts, " ", b.hearts, " ", a.mode, " cut ", L.cut, " inv ", a.inv); t(a.hearts == 2 and b.hearts == 3, "Herzen getrennt"); a.inv = 0; a.hurt(a.global_position); a.inv = 0; a.hurt(a.global_position); t(a.mode == "bubble", "3 Treffer: Blase"); await fr(500); t(a.alive(), "Partner befreit Blase"); a.to_bubble(); b.to_bubble(); await fr(200); t(a.alive() and b.alive() and a.hearts == 3, "beide in Blase: Neustart am Kontrollpunkt")
			Game.settings.easy = true; a.inv = 0; a.hurt(a.global_position); t(a.hearts == 3, "leichter Modus"); Game.settings.easy = false
			var co: Collectible = get_tree().get_nodes_in_group("entity").filter(func(n): return n is Collectible and n.kind == "coin")[0]; var id := co.uid(); co.collect(a); await fr(2); var c0: int = Game.data.coins; L.set_cp(20); L.set_flag("tor1", true, true); Game.data = Game.fresh(); Game.load_game(); t(Game.data.coins == c0 and c0 > 0 and Game.taken(id) and Game.data.checkpoint == 20, "Speichern und Laden"); Game.data.flags["wald1/tor1"] = true; get_tree().change_scene_to_file(Game.LEVELS[0].scene); await fr(6); L = Level.me
			t(L.checkpoints().any(func(c): return c.index == L.cp and absf(c.global_position.x - L.players[0].global_position.x) < 2.0), "Start am Kontrollpunkt"); t(L.flag("tor1"), "gelöstes Rätsel bleibt gelöst"); t(not get_tree().get_nodes_in_group("entity").any(func(n): return n is Collectible and not n.is_queued_for_deletion() and n.uid() == id), "Münze bleibt gesammelt")
	t(leicht.size() <= 4, "höchstens 4 Sterne und Schlüssel mit einfachem Doppelsprung: " + str(leicht))
	t(stars == 39, "39 Sterne (%d)" % stars); t(cards.size() == Game.CARDS.size(), "alle Karten erreichbar (%s)" % str(Game.CARDS.keys().filter(func(k): return not cards.has(k)))); t(pl.size() == 5 and fo.size() == 6, "5 Pflanzen, 6 Fossilien")
	var f := FileAccess.open(Game.SAVE, FileAccess.WRITE); f.store_string("{kaputt"); f.close(); Game.load_game(); t(Game.data.has("coins"), "defekter Spielstand führt nicht zum Absturz"); DirAccess.remove_absolute(Game.SAVE)
	Game.data = Game.fresh(); Game.data.done = ["wald1", "wald2", "wald3"]; Game.data.unlocked = 3; Game.data.level = 2; Game.data.checkpoint = 5; Game.save(); Game.load_game(); t(Game.data.unlocked == 4 and Game.data.level == 3 and Game.data.checkpoint == 0, "alter Spielstand schaltet Welt 2 frei"); DirAccess.remove_absolute(Game.SAVE)
	print("ERGEBNIS Systemtest: ", "OK" if bad == 0 else "%d FEHLER" % bad); get_tree().quit(bad)

## Jeden Stern wirklich holen. Ausprobiert wird vom Leichten zum Schweren:
## Doppelsprung, Räuberleiter, Zauberwolke, Räuberleiter + Wolke. Nur mit Doppelsprung darf höchstens eine Handvoll gehen.
var teil := -1      ## -- teil=0|1: nur jedes zweite Kapitel auf Sterne prüfen (zwei Läufe gleichzeitig)
var leicht := []
var gipfel := 0.0
var spur
func _physics_process(_d): if spur != null and is_instance_valid(spur): gipfel = maxf(gipfel, spur.global_position.y)
func sterne(L: Level, i: int):
	L.cut = false; L.dialog.active = false; get_tree().call_group("reveal", "reveal"); L.set_flag("kanone", true); await fr(60); var ida := L.players[1]; var theo := L.players[0]; var sp := L.get_world_3d().direct_space_state
	for n in get_tree().get_nodes_in_group("entity").filter(func(q): return q is Collectible and q.kind in ["star", "key"]):
		var id: String = n.uid(); var z: Vector3 = n.global_position; var wie := "gar nicht"; var art: String = "Stern" if n.kind == "star" else "Schlüssel"; var hoch := 0.0
		for v in ["Doppelsprung", "Räuberleiter", "Wolke", "Räuberleiter + Wolke"]:
			for k in 2:
				if wie != "gar nicht": break
				for q in get_tree().get_nodes_in_group("zone"): q.queue_free()
				for q in get_tree().get_nodes_in_group("smash"): if q is Enemy: q.queue_free()
				L.cut = false; L.dialog.active = false; var g := 1.0
				if z.y < L.swim_y - 1.0: ida.warp(z + Vector3(-1.5, 0, 0)); theo.warp(z + Vector3(-4, 0, 0)); await fr(3); ax(1, JOY_AXIS_LEFT_X, 0.8); await fr(40); ax(1, JOY_AXIS_LEFT_X, 0.0); if Game.taken(id): wie = "schwimmend"
				if z.y < L.swim_y - 1.0: continue
				var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(z + Vector3(0, 0.3, 0), z + Vector3(0, -17, 0), 5))
				if r.is_empty() and L.swim_y > -500:   # aus dem Wasser springen
					for w in 2: L.players[w].warp(Vector3(z.x - 0.7 * (1 - w), L.swim_y - 2.5, 0))
					hoch = z.y - L.swim_y; await fr(3); ax(1, JOY_AXIS_LEFT_Y, -1.0); spur = ida; gipfel = -99.0
					for w in 9:
						if not ida.swim: break
						joy(1, JOY_BUTTON_A, true); await fr(8); joy(1, JOY_BUTTON_A, false); await fr(6)
					ax(1, JOY_AXIS_LEFT_Y, 0.0); await fr(8); if "Wolke" in v: await _wolke(); await fr(10)
					await _doppel(); print("    Wasser Gipfel ", gipfel); if Game.taken(id): wie = "aus dem Wasser" + (" + Wolke" if "Wolke" in v else "")
					continue
				if r.is_empty(): r = sp.intersect_ray(PhysicsRayQueryParameters3D.create(z, z + Vector3(0, 9, 0), 5)); g = -1.0
				if r.is_empty(): await fr(47); continue
				if r.collider.get_parent() is Pudding or r.collider.get_parent() is Mover and r.collider.get_parent().bounce > 0: spur = ida; gipfel = -99.0; ida.warp(r.position + Vector3(0, 0.3, 0)); await _flug(ida); if Game.taken(id): wie = "Trampolin"
				if r.collider.get_parent() is Pudding: print("    Pudding ab ", r.position, " Gipfel ", gipfel); continue
				var boden: Vector3 = r.position; hoch = absf(z.y - boden.y); theo.warp(boden + Vector3(-0.7, 0.05, 0)); ida.warp(boden + Vector3(0, 0.05, 0)); ida.inv = 9; theo.inv = 9
				if g < 0: for q in [theo, ida]: q.flip(); q.global_position = boden + Vector3(0 if q == ida else -0.7, -0.05, 0)
				await fr(14); gipfel = ida.global_position.y; spur = ida
				if v == "Wolke":
					var rl := 1.0 if k == 0 else -1.0; ida.facing = int(rl); ida.global_position.x = z.x - 2.7 * rl; ida.warp(Vector3(ida.global_position.x, L.ground_y(ida.global_position.x) if L.ground_y(ida.global_position.x) > boden.y - 2.0 else boden.y, 0) + Vector3(0, 0.1, 0)); await fr(20); await _wolke(); await fr(14)
					if is_instance_valid(ida.cloud): ida.warp(ida.cloud.global_position + Vector3(0, 0.3, 0)); await fr(14)
				elif v != "Doppelsprung":
					joy(0, JOY_BUTTON_LEFT_SHOULDER, true); await fr(4); joy(0, JOY_BUTTON_LEFT_SHOULDER, false); await fr(28)
				if v == "Räuberleiter + Wolke": await _wolke(); await fr(20)
				if v != "Räuberleiter": joy(1, JOY_BUTTON_A, true); await fr(22); joy(1, JOY_BUTTON_A, false); await fr(2)
				joy(1, JOY_BUTTON_A, true); await fr(45); joy(1, JOY_BUTTON_A, false); await fr(4); print("    ", v, " ab ", boden, " Gipfel +%.1f" % (gipfel - boden.y), " x ", ida.global_position.x - z.x, " ", ida.mode, " ", theo.mode); if Game.taken(id): wie = v
		t(wie != "gar nicht", "%s Kapitel %d bei %.0f/%.1f, %.1f m hoch: %s" % [art, i + 1, z.x, z.y, hoch, wie]); if wie == "Doppelsprung": leicht.append("%d:%.0f" % [i + 1, z.x])
func _wolke(): joy(1, JOY_BUTTON_Y, true); await fr(4); joy(1, JOY_BUTTON_Y, false); await fr(4)
func _doppel(): for k in 2: joy(1, JOY_BUTTON_A, true); await fr(24); joy(1, JOY_BUTTON_A, false); await fr(3)
func _flug(q: Player):
	await fr(3)
	for k in 90: if q.velocity.y <= 5: await fr(1)
	for k in 90: if q.velocity.y > 0.5: await fr(1)
	joy(1, JOY_BUTTON_A, true); await fr(40); joy(1, JOY_BUTTON_A, false); await fr(4)
