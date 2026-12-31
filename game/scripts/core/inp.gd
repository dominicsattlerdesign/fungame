extends Node
## Eingabe für zwei getrennte Spieler. Geräte: "joy:<id>", "kb1" (WASD), "kb2" (Pfeiltasten).
## Zwei Gamepads -> je ein Spieler. Ein Gamepad -> Spieler 1 Gamepad, Spieler 2 Tastatur. Kein Gamepad -> geteilte Tastatur.
signal devices_changed
const ACTIONS := ["jump", "interact", "ability", "attack", "cancel", "bumper", "cheer", "laugh"]
const JOY := {"jump": JOY_BUTTON_A, "interact": JOY_BUTTON_X, "cancel": JOY_BUTTON_B, "ability": JOY_BUTTON_Y, "cheer": JOY_BUTTON_DPAD_UP, "laugh": JOY_BUTTON_DPAD_DOWN}
const KB := {
 "kb1": {"left": [KEY_A], "right": [KEY_D], "up": [KEY_W], "down": [KEY_S], "jump": [KEY_SPACE], "interact": [KEY_E], "ability": [KEY_Q], "attack": [KEY_F], "cancel": [KEY_C], "bumper": [KEY_R], "cheer": [KEY_1], "laugh": [KEY_2]},
 "kb2": {"left": [KEY_LEFT], "right": [KEY_RIGHT], "up": [KEY_UP], "down": [KEY_DOWN], "jump": [KEY_KP_0, KEY_SHIFT], "interact": [KEY_KP_1, KEY_ENTER], "ability": [KEY_KP_2, KEY_BACKSPACE], "attack": [KEY_KP_3, KEY_MINUS], "cancel": [KEY_KP_PERIOD], "bumper": [KEY_KP_5, KEY_PERIOD], "cheer": [KEY_KP_7], "laugh": [KEY_KP_8]}}
const GLYPH_JOY := {"jump": "A", "interact": "X", "ability": "Y", "attack": "RT", "cancel": "B", "bumper": "LB", "cheer": "Steuerkreuz hoch", "laugh": "Steuerkreuz runter"}
const GLYPH_KB1 := {"jump": "Leer", "interact": "E", "ability": "Q", "attack": "F", "cancel": "C", "bumper": "R", "cheer": "1", "laugh": "2"}
const GLYPH_KB2 := {"jump": "Num 0", "interact": "Num 1", "ability": "Num 2", "attack": "Num 3", "cancel": "Num ,", "bumper": "Num 5", "cheer": "Num 7", "laugh": "Num 8"}
var dev := [["kb1"], ["kb2"]]
var now := [{}, {}]
var prev := [{}, {}]
## Für automatische Tests: virt[p] = {"x":..,"y":..,"jump":true}
var virt := [null, null]
var swapped := false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS; process_physics_priority = -100
	Input.joy_connection_changed.connect(func(_d, _c): assign()); assign(); _menu_actions()

# --- Menüs: beide Gamepads bedienen alle Fenster (Stick/Steuerkreuz, A = bestätigen, B = zurück, Start = Pause schließen)
## Godot belegt ui_accept/ui_cancel ab Werk nur mit der Tastatur und die Richtungen nur mit Gamepad 0.
func _menu_actions():
	for m in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B], ["ui_up", JOY_BUTTON_DPAD_UP], ["ui_down", JOY_BUTTON_DPAD_DOWN], ["ui_left", JOY_BUTTON_DPAD_LEFT], ["ui_right", JOY_BUTTON_DPAD_RIGHT]]:
		for e in InputMap.action_get_events(m[0]):
			if e is InputEventJoypadButton or e is InputEventJoypadMotion: InputMap.action_erase_event(m[0], e)
		var b := InputEventJoypadButton.new(); b.device = -1; b.button_index = m[1]; InputMap.action_add_event(m[0], b)
	for m in [["ui_up", JOY_AXIS_LEFT_Y, -1.0], ["ui_down", JOY_AXIS_LEFT_Y, 1.0], ["ui_left", JOY_AXIS_LEFT_X, -1.0], ["ui_right", JOY_AXIS_LEFT_X, 1.0]]:
		var a := InputEventJoypadMotion.new(); a.device = -1; a.axis = m[1]; a.axis_value = m[2]; InputMap.action_add_event(m[0], a)
## Oberstes offenes Fenster (Gruppe "modal")
func top_modal() -> Control:
	var t: Control = null
	for n in get_tree().get_nodes_in_group("modal"):
		var x: Node = n
		while x and not x.is_queued_for_deletion(): x = x.get_parent()
		if x == null: t = n
	return t
## Hält die Auswahl immer im obersten Fenster: Fenster dahinter sind gesperrt und merken sich ihre letzte Auswahl
func _process(_d):
	var t := top_modal(); if t == null: return
	for m in get_tree().get_nodes_in_group("modal"):
		var want := Control.FOCUS_BEHAVIOR_ENABLED if m == t else Control.FOCUS_BEHAVIOR_DISABLED
		if m.focus_behavior_recursive != want: m.focus_behavior_recursive = want
	var f := get_viewport().gui_get_focus_owner()
	if f and t.is_ancestor_of(f): t.set_meta("auswahl", weakref(f)); return
	var l = t.get_meta("auswahl").get_ref() if t.has_meta("auswahl") else null
	if l == null or l.is_queued_for_deletion() or not l.is_visible_in_tree(): l = _first_focus(t)
	if l: l.grab_focus()
func _first_focus(c: Node) -> Control:
	for k in c.get_children():
		if k is Control and k.focus_mode == Control.FOCUS_ALL and k.is_visible_in_tree() and not k.is_queued_for_deletion(): return k
		var r := _first_focus(k)
		if r: return r
	return null
func _input(e):
	if not (e.is_action_pressed("ui_cancel") or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START)): return
	var t := top_modal()
	if t and t.has_meta("cancel"): get_viewport().set_input_as_handled(); t.get_meta("cancel").call()

func assign(pads: Array = Input.get_connected_joypads()):
	if pads.size() >= 2: dev = [["joy:%d" % pads[0]], ["joy:%d" % pads[1]]]
	elif pads.size() == 1: dev = [["joy:%d" % pads[0]], ["kb1", "kb2"]]
	else: dev = [["kb1"], ["kb2"]]
	if swapped: dev.reverse()
	devices_changed.emit()

func swap(): swapped = not swapped; assign()
func device_name(p: int) -> String:
	var d: String = dev[p][0]
	if d.begins_with("joy"): return "Gamepad %d" % (maxi(0, Input.get_connected_joypads().find(int(d.get_slice(":", 1)))) + 1)
	return "Tastatur" if dev[p].size() > 1 else ("Tastatur WASD" if d == "kb1" else "Tastatur Pfeile")
func move_name(p: int) -> String:
	var d: String = dev[p][0]; return "dem linken Stick" if d.begins_with("joy") else ("A und D" if d == "kb1" else "den Pfeiltasten")
func glyph(p: int, a: String) -> String:
	var d: String = dev[p][0]; return GLYPH_JOY[a] if d.begins_with("joy") else (GLYPH_KB1[a] if d == "kb1" else GLYPH_KB2[a])

func _physics_process(_d):
	for p in 2:
		prev[p] = now[p]; var s := {"x": 0.0, "y": 0.0}
		for a in ACTIONS: s[a] = false
		if virt[p] != null: s.merge(virt[p], true); now[p] = s; continue
		for d in dev[p]: _read(d, s)
		now[p] = s

func _read(d: String, s: Dictionary):
	if d.begins_with("joy"):
		var j := int(d.get_slice(":", 1)); var v := Vector2(Input.get_joy_axis(j, JOY_AXIS_LEFT_X), Input.get_joy_axis(j, JOY_AXIS_LEFT_Y))
		if absf(v.x) < 0.22: v.x = 0
		if absf(v.y) < 0.35: v.y = 0
		if Input.is_joy_button_pressed(j, JOY_BUTTON_DPAD_LEFT): v.x = -1
		if Input.is_joy_button_pressed(j, JOY_BUTTON_DPAD_RIGHT): v.x = 1
		if v.x != 0: s.x = signf(v.x) * minf(1.0, absf(v.x) * 1.12)
		if v.y != 0: s.y = -v.y
		for a in JOY: if Input.is_joy_button_pressed(j, JOY[a]): s[a] = true
		if Input.get_joy_axis(j, JOY_AXIS_TRIGGER_RIGHT) > 0.4 or Input.get_joy_axis(j, JOY_AXIS_TRIGGER_LEFT) > 0.4: s.attack = true
		if Input.is_joy_button_pressed(j, JOY_BUTTON_LEFT_SHOULDER) or Input.is_joy_button_pressed(j, JOY_BUTTON_RIGHT_SHOULDER): s.bumper = true
	else:
		var k: Dictionary = KB[d]; var dn := func(a): return k[a].any(func(c): return Input.is_physical_key_pressed(c))
		var x := float(dn.call("right")) - float(dn.call("left")); var y := float(dn.call("up")) - float(dn.call("down"))
		if x != 0: s.x = x
		if y != 0: s.y = y
		for a in ACTIONS: if dn.call(a): s[a] = true

func held(p: int, a: String) -> bool: return now[p].get(a, false)
func just(p: int, a: String) -> bool: return now[p].get(a, false) and not prev[p].get(a, false)
func axis(p: int) -> Vector2: return Vector2(now[p].get("x", 0.0), now[p].get("y", 0.0))
func rumble(p: int, w := 0.4, s := 0.4, t := 0.2):
	var d: String = dev[p][0]; if d.begins_with("joy") and Game.settings.rumble: Input.start_joy_vibration(int(d.get_slice(":", 1)), w, s, t)
