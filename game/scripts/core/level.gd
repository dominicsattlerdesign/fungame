class_name Level extends Node3D
## Levelsteuerung: Spieler, Flags (Rätselzustand), Kontrollpunkte, Kamera, Dialoge, Abschluss.
static var me: Level
signal flag_changed(n: String, v: bool)
@export var level_id := "wald1"
@export var world := "wald"        ## Aussehen, siehe Welt.T
@export var swim_y := -1000.0      ## Wasserspiegel zum Schwimmen
@export var max_y := 1000.0        ## höher = verloren (Weltraum)
@export var grav := 1.0
@export var mood_top := ""         ## Stimmung über bzw. unter Wasser
@export var mood_low := ""
@export var title := "Zauberwald"
@export var music := "forest"
@export var min_x := 0.0
@export var max_x := 200.0
@export var water_y := -5.0
@export var versatz := PackedVector3Array()   ## eingefügte Kletterabschnitte: ab x (alt) verschoben um (y, z)
@export var strecken: Array = []               ## zusätzliche Spielabschnitte (Sammeltor, Arena, Sortiermaschine …), für den Spieltest
@export var steige: Array = []                 ## Kletterwege für den automatischen Spieltest
var players: Array[Player] = []
var cam := CamRig.new()
var hud: Hud
var dialog: Dialog
var flags := {}
var cp := 0
var cut := false            ## true = Zwischensequenz/Dialog, Spieler sperren
var mood_pose := ""
var stats := {"coins": 0, "stars": 0, "gems": 0, "time": 0.0, "quiz": 0}
var mood: Mood
var grounds: Array = []

func _enter_tree():
	if Engine.is_editor_hint(): return
	# Gelöste Rätsel müssen bekannt sein, bevor die Objekte starten (sonst fehlt nach dem Laden z. B. die Lichtbrücke)
	me = self; Welt.use(world); grounds = find_children("*", "Ground", true, false).filter(func(g): return g.solid); for n in Game.data.flags: if n.begins_with(level_id + "/"): flags[n.get_slice("/", 1)] = Game.data.flags[n]
func _ready():
	Game.state = "level"
	mood = find_children("*", "Mood", true, false)[0]
	Laubdach.bauen(self); hud = Hud.new(); add_child(hud); dialog = Dialog.new(); add_child(dialog); cam.lvl = self; add_child(cam)
	for i in 2: var p := Player.new(); add_child(p); players.append(p); p.setup(i, self)
	cp = Game.data.checkpoint if Game.data.checkpoint == 0 or Game.data.checkpoint >= 5 else Game.data.checkpoint * 10; respawn(); cam.snap(); Snd.music(music); _umgebung(); hud.title_card(title); hud.refresh()
	Game.toast.connect(hud.toast); Inp.devices_changed.connect(_devices)
func _devices():
	if not is_instance_valid(hud): return
	hud.toast("Spieler 1: %s, Spieler 2: %s" % [Inp.device_name(0), Inp.device_name(1)], "ok")
	if not get_tree().paused and not dialog.active and not hud.busy and not cut: hud.pause()
func flag(n: String) -> bool: return flags.get(n, false)
func set_flag(n: String, v := true, keep := false):
	if n == "" or flags.get(n, false) == v: return
	flags[n] = v
	if keep: Game.data.flags[level_id + "/" + n] = v
	flag_changed.emit(n, v)
## Obergrenze (Wasserdecke, Weltraum) wandert mit den eingefügten Höhenabschnitten mit
func decke(x: float) -> float:
	var q := max_y; var dx := 0.0
	for v in versatz: if x >= v.x + dx: q += v.z; dx += v.y
	return q
func ground_y(x: float) -> float:
	for g in grounds: var lx: float = x - g.global_position.x; if lx >= g.points[0].x and lx <= g.points[-1].x: return g.h(lx) + g.global_position.y
	return -999.0
func no_ground(p: Vector3) -> bool: return ground_y(p.x) < -900
func checkpoints() -> Array: var a := get_tree().get_nodes_in_group("checkpoint"); a.sort_custom(func(x, y): return x.index < y.index); return a
func respawn():
	var pos := Vector3(min_x + 6, 1, 0)
	for c in checkpoints(): if c.index == cp: pos = c.global_position + Vector3(0, 0.3, 0)
	for i in 2: players[i].hearts = 3; players[i].warp(pos + Vector3(0.8 - 1.6 * i, 0, 0))
	hud.refresh()
func set_cp(i: int): if i > cp: cp = i; Game.data.checkpoint = i; Game.save(); hud.saved()
func both_down():
	cut = true; await wait(0.5); await Fade.out(0.35); get_tree().call_group("entity", "on_respawn"); respawn(); cam.snap(); cut = false; Fade.in_(0.4)
func wait(t: float): await get_tree().create_timer(t, false).timeout
func say(lines: Array): await dialog.run(lines)
func light_pulse(pos: Vector3):
	var l := OmniLight3D.new(); l.light_color = Color("9affea"); l.omni_range = 11; l.light_energy = 0; add_child(l); l.global_position = pos; var tw := create_tween(); tw.tween_property(l, "light_energy", 5.0, 0.25); tw.tween_property(l, "light_energy", 0.0, 1.6); tw.tween_callback(l.queue_free)
	Fx.burst(self, pos, "p_ring", Color("8affe8"), 3, 0.7, {"size": 15.0, "v0": 0.0, "v1": 0.0, "grav": Vector3.ZERO, "s0": 0.05}); Fx.burst(self, pos, "p_spark", Color("c8fff4"), 40, 1.4, {"size": 0.3, "v0": 3.0, "v1": 9.0, "damp": 4.0, "grav": Vector3.ZERO})
	for e in get_tree().get_nodes_in_group("reveal"): if e.global_position.distance_to(pos) < 9.5: e.reveal()
var slow := 0.0
var weg_t := 0.0
## Klettert ein Kind weit voraus, holt eine Blase das andere nach oben (ohne Herzverlust)
func _hoehe(d: float):
	if players.size() < 2 or cut: return
	var a := players[0]; var b := players[1]; var u := a if a.global_position.y < b.global_position.y else b; var o := u.partner()
	var weit := a.alive() and b.alive() and absf(a.global_position.y - b.global_position.y) > 15.0 and o.is_on_floor() and u.mode == "normal" and not u.swim and not o.swim
	weg_t = weg_t + d if weit else 0.0
	if weg_t > 4.0: weg_t = 0.0; u.to_bubble()
func _process(d):
	if mood_low != "" and cam.cam: mood.blend_to(mood_low if cam.cam.global_position.y < swim_y + 0.6 else mood_top, 0.7)
	stats.time += d; Game.data.time += d; _hoehe(d)
	# Läuft das Spiel auf diesem PC dauerhaft unter 40 Bildern/s, wird die Grafikstufe einmal gesenkt (bis der Spieler sie selbst wählt)
	if Game.settings.auto and stats.time > 6.0 and Game.settings.quality > 0 and not OS.get_cmdline_user_args().has("--fenster") and DisplayServer.get_name() != "headless":
		slow = slow + d if Engine.get_frames_per_second() < 40 else maxf(0.0, slow - d * 2)
		if slow > 5.0: slow = 0.0; Game.settings.quality -= 1; Game.apply_settings(); Game.save_settings(); hud.toast("Grafik angepasst, damit alles flüssig läuft.", "ok")
func _unhandled_input(e):
	if (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START) or (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE): if not get_tree().paused and not dialog.active and not hud.busy: hud.pause()
func finish():
	if cut: return
	cut = true; mood_pose = "win"; for p in players: p.pup.state = "win"
	Snd.music("victory"); Fx.confetti(self, (players[0].global_position + players[1].global_position) / 2 + Vector3(0, 1, 0))
	var i: int = Game.LEVELS.map(func(l): return l.id).find(level_id); if not Game.data.done.has(level_id): Game.data.done.append(level_id)
	Game.erfolg("erstes"); Game.data.unlocked = maxi(Game.data.unlocked, mini(i + 2, Game.LEVELS.size())); if i + 1 < Game.LEVELS.size(): Game.data.level = i + 1
	else: Game.erfolg("alle")
	Game.data.checkpoint = 0; Game.save(); await wait(1.4); hud.summary(i)
func partner_of(p: Player) -> Player: return p.partner()

func _umgebung():
	var a := AudioStreamPlayer.new(); var s: AudioStreamOggVorbis = load("res://audio/sfx/%s.ogg" % {"wald": "amb_forest", "zucker": "amb_forest", "meer": "amb_meer", "dino": "amb_lava", "wolken": "amb_wind", "weltall": "amb_station"}.get(world, "amb_forest")); s.loop = true; a.stream = s; a.bus = "Umgebung"; a.volume_db = -9.0; add_child(a); a.play()
