extends Node
## Bedient alle Menüs nur mit Gamepad-Ereignissen, einmal mit Gamepad 1 und einmal mit Gamepad 2.
var bad := 0
var d := 0
func t(ok: bool, n: String):
	print("ok    " if ok else "FEHLER ", "Gamepad %d: " % (d + 1), n)
	if not ok: bad += 1
func fr(n := 6): for i in n: await get_tree().physics_frame
func b(k: int): for on in [true, false]: var e := InputEventJoypadButton.new(); e.device = d; e.button_index = k; e.pressed = on; Input.parse_input_event(e); await fr()
func st(a: int, v: float): for x in [v, 0.0]: var e := InputEventJoypadMotion.new(); e.device = d; e.axis = a; e.axis_value = x; Input.parse_input_event(e); await fr()
func foc() -> Control: return get_viewport().gui_get_focus_owner()
func txt() -> String: return foc().text if foc() is Button else str(foc())
func win(): return Inp.top_modal()
func goto(s: String) -> bool:
	for i in 14:
		if txt() == s: return true
		await b(JOY_BUTTON_DPAD_DOWN)
	for i in 6:
		for k in 6:
			if txt() == s: return true
			await b(JOY_BUTTON_DPAD_RIGHT if i % 2 == 0 else JOY_BUTTON_DPAD_LEFT)
		await b(JOY_BUTTON_DPAD_UP)
	print("  nicht gefunden: ", s, " Auswahl: ", txt()); return false
func wander(n: String):
	var ok := true; var seen := {}
	for k in 40: await b([JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP][randi() % 5]); ok = ok and foc() != null and win().is_ancestor_of(foc()); seen[foc()] = 1
	t(ok and seen.size() > 1, "%s: Auswahl bewegt sich und bleibt im Fenster" % n)
func scene(p: String): get_tree().paused = false; get_tree().change_scene_to_file(p); await fr(30)
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS; await get_tree().process_frame; get_tree().current_scene = null
	for i in 2: d = i; await lauf()
	print("ERGEBNIS Menütest: ", "OK" if bad == 0 else "%d FEHLER" % bad); get_tree().quit(bad)
func lauf():
	Game.data = Game.fresh(); DirAccess.remove_absolute(Game.SAVE); Inp.assign([0, 1]); await scene("res://scenes/main_menu.tscn")
	t(txt() == "Neues Abenteuer", "Startauswahl"); await st(JOY_AXIS_LEFT_Y, 1.0); t(txt() == "Charakterauswahl", "Stick runter"); await b(JOY_BUTTON_DPAD_UP); t(txt() == "Neues Abenteuer", "Steuerkreuz hoch")
	foc().release_focus(); await fr(); t(foc() != null, "verlorene Auswahl kommt zurück")
	for w in ["Charakterauswahl", "Sammelalbum", "Einstellungen"]:
		var m = win(); await goto(w); await b(JOY_BUTTON_A); await fr(20); t(win() != m, "A öffnet " + w); await wander(w)
		if w == "Einstellungen":
			for i in 12: await b(JOY_BUTTON_DPAD_UP)
			var v: float = Game.settings.musik; await b(JOY_BUTTON_DPAD_LEFT); t(Game.settings.musik < v, "Lautstärke leiser"); await b(JOY_BUTTON_DPAD_RIGHT)
		if w == "Charakterauswahl":
			await goto("Garderobe"); var c = win(); await b(JOY_BUTTON_A); await fr(20); t(win() != c, "A öffnet Garderobe"); await wander("Garderobe"); await b(JOY_BUTTON_B); t(win() == c, "B schließt nur die Garderobe")
		await b(JOY_BUTTON_B); await fr(10); t(win() == m and txt() == w, "B schließt " + w)
	await goto("Neues Abenteuer"); await b(JOY_BUTTON_A); await fr(20); t(txt() == "Los geht's!", "Neues Abenteuer"); await b(JOY_BUTTON_A); await fr(150)
	t(Level.me != null and is_instance_valid(Level.me), "Spiel startet"); var L := Level.me; L.cut = false; L.dialog.active = false
	await b(JOY_BUTTON_START); await fr(20); t(get_tree().paused and txt() == "Weiterspielen", "Start öffnet Pause"); await wander("Pause")
	await goto("Einstellungen"); await b(JOY_BUTTON_A); await fr(20); await b(JOY_BUTTON_B); await fr(10); t(get_tree().paused, "B in Einstellungen: Pause bleibt offen"); await b(JOY_BUTTON_B); await fr(10); t(not get_tree().paused, "B beendet Pause")
	await b(JOY_BUTTON_START); await fr(20); await b(JOY_BUTTON_START); await fr(10); t(not get_tree().paused, "Start beendet Pause")
	await b(JOY_BUTTON_START); await fr(20); await b(JOY_BUTTON_A); await fr(10); t(not get_tree().paused, "A: Weiterspielen"); t(L.players[d].is_on_floor(), "kein ungewollter Sprung danach")
	L.hud.shop(); await fr(20); await wander("Laden"); await b(JOY_BUTTON_B); await fr(10); t(not get_tree().paused, "B schließt Laden")
	L.hud.summary(0); await fr(20); t(txt() == "Nächstes Kapitel", "Zusammenfassung"); await b(JOY_BUTTON_DPAD_RIGHT); t(txt() == "Zum Menü", "Zusammenfassung: rechts"); await b(JOY_BUTTON_A); await fr(150); t(txt() == "Spiel fortsetzen", "zurück im Hauptmenü"); 
	Game.data.unlocked = 2; await b(JOY_BUTTON_A); await fr(20); await wander("Kapitelauswahl"); await b(JOY_BUTTON_B)
	Game.data.checkpoint = 1; await goto("Neues Abenteuer"); await b(JOY_BUTTON_A); await fr(20); t(txt() == "Nein, zurück", "Rückfrage: sichere Vorauswahl"); await wander("Rückfrage"); await b(JOY_BUTTON_B); await scene("res://scenes/credits.tscn"); await b(JOY_BUTTON_A); await fr(150); t(txt() == "Spiel fortsetzen", "Abspann verlassen")
