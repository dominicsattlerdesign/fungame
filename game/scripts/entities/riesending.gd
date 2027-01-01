@tool
class_name Riesending extends Entity
## „Nicht weglaufen!“ Ein Riesending rollt zwischen zwei Wänden hin und her. Ida bremst es mit Funken, bis es vereist, dann schlägt Theo einen Riss hinein.
## Nach jedem Riss wird es schneller und wehrt sich: nuss = Nüsse regnen, kugel = kleine Kugeln spalten sich ab.
@export var breite := 11.5
@export var model := "nut"
@export_enum("nuss", "kugel") var art := "nuss"
@export var flag := "riese"
@export var titel := "Die Riesennuss"
@export var bild := "eichhorn"
const R := 1.8
var m: Node3D
var eis: MeshInstance3D
var state := "aus"          ## aus | roll | eis | fertig
var risse := 0
var funken := 0
var ri := -1.0
var t := 0.0
var v := 0.0
var hit_r := 2.1
var mid := R
var home := Vector3.ZERO
var walls: Array = []
var regen: Sturm
func runden() -> int: return 3 if Game.settings.easy else 4
func build():
	m = Mat.inst(model, self, Vector3(0, R, 0), R / 1.52); eis = Mat.inst("orb", m, Vector3.ZERO, 3.7); eis.set_instance_shader_parameter("icol", Color("9ae8ff")); eis.visible = false
func start():
	home = global_position; global_position = home + Vector3(breite - 2.5, 0, 0)
	regen = Sturm.new(); regen.model = model; regen.flag = flag + "_regen"; regen.laenge = 999.0; regen.process_mode = Node.PROCESS_MODE_DISABLED; add_child(regen)
	if lvl.flag(flag): state = "fertig"; m.visible = false; return
	add_to_group("smash"); add_to_group("hittable")
func on_respawn():
	if state in ["aus", "fertig"]: return
	_frei(); state = "aus"; funken = 0; global_position = home + Vector3(breite - 2.5, 0, 0); eis.visible = false
func _frei():
	for b in walls: b.queue_free()
	walls = []
func _los():
	walls = []; for x in [-1.0, 1.0]: walls.append(body(Vector3(1, 40, 4), home + Vector3(x * (breite + 0.5), 10, 0), 1, "static", lvl))
	state = "roll"; t = 0; v = 0; ri = -1.0; funken = 0; Snd.music("boss"); Snd.sfx("crack"); lvl.cam.shake(0.5); lvl.hud.boss(runden() - risse, titel, bild, runden()); lvl.cam.zone = {"pos": home + Vector3(0, 2.8, 0), "dist": 19.0, "w": 0.75}
	lvl.hud.hint(Zone.fill("Nicht weglaufen! Ida: Funken {1:attack}, bis es vereist. Theo: dann draufhauen {0:attack}!"), 7.0)
func _physics_process(d):
	if ed() or state == "fertig" or lvl.cut: return
	if state == "aus":
		if lvl.players.all(func(p): return p.alive() and absf(p.global_position.x - home.x) < breite - 1.0 and absf(p.global_position.y - home.y) < 8.0): _los()
		return
	t += d; regen._fallen(d)
	if state == "eis":
		m.position.x = sin(t * 40.0) * 0.06 if t > 2.4 else 0.0
		if t > (3.4 if not Game.settings.easy else 6.0): state = "roll"; funken = 0; eis.visible = false; Snd.sfx("crack", -6); lvl.hud.hint("Es taut wieder auf! Noch mal!", 2.0)
		return
	var soll := (4.6 + 1.3 * risse) * (1.0 - 0.1 * mini(funken, 5)) * (0.7 if Game.settings.easy else 1.0); v = move_toward(v, soll * ri, d * 9.0); global_position.x += v * d; m.rotation.z -= v * d / R
	# ab dem zweiten Riss hüpft es: dann heißt es unten durch
	var h := absf(sin(t * 2.1)) * 3.9 if risse >= 2 and fmod(t, 9.0) > 4.5 else 0.0; global_position.y = move_toward(global_position.y, home.y + h, d * 12.0)
	if absf(global_position.x - home.x) > breite - R and signf(global_position.x - home.x) == ri: ri = -ri; lvl.cam.shake(0.25); Snd.sfx("boss_stomp", -8)
	for p in lvl.players: if p.alive() and (p.global_position + Vector3(0, 0.8, 0)).distance_to(m.global_position) < R + 0.35: p.hurt(m.global_position)
func spark(_p):
	if state != "roll": return
	funken += 1; Snd.sfx("crystal", -6); Fx.sparkle(lvl, m.global_position, Color("9ae8ff")); eis.visible = true; eis.scale = Vector3.ONE * (1.6 + 2.1 * funken / float(3 + risse))
	if funken >= 3 + risse: state = "eis"; t = 0; v = 0; global_position.y = home.y; eis.scale = Vector3.ONE * 3.7; Snd.sfx("stun"); lvl.hud.hint("Vereist! Jetzt Theo!", 2.0)
func smash(p: Player):
	if absf(p.global_position.x - m.global_position.x) > 3.9: return
	if state != "eis": Snd.sfx("bubble"); return
	risse += 1; lvl.hud.boss(runden() - risse, titel, bild, runden()); Snd.sfx("crack"); lvl.cam.shake(0.6); Fx.burst(lvl, m.global_position + Vector3(0, 0, 1), "p_star", Color("ffe27a"), 24, 0.8, {"size": 0.4, "v0": 3.0, "v1": 8.0}); eis.visible = false; m.position.x = 0; funken = 0; t = 0; ri = signf(m.global_position.x - p.global_position.x)
	if risse >= runden(): _platz(); return
	state = "roll"; v = ri * 9.0; var leicht: bool = Game.settings.easy
	if art == "nuss": for i in (2 if leicht else 3 + risse): regen._fall(home.x - breite + 2.0 + randf() * (breite * 2 - 4.0))
	else: for s in ([1.0] if leicht else [-1.0, 1.0]): var q := Rollding.new(); q.model = model; q.tempo = 4.5 + risse; q.richtung = s; q.ende = home.x + s * (breite - 0.5); q.position = m.global_position + Vector3(s * 2.0, 0.5, 0); lvl.add_child(q)
func _platz():
	state = "fertig"; lvl.stats.coins += 25; _frei(); remove_from_group("smash"); remove_from_group("hittable"); lvl.hud.boss(-1); lvl.cam.zone = {}; Snd.music(lvl.music); m.visible = false; Fx.poof(lvl, m.global_position); Fx.confetti(lvl, m.global_position); Snd.sfx("cannon", -6); Snd.sfx("cheer"); Game.add_coin(25); Game.toast.emit("Gestoppt! +25 Münzen", "muenze"); regen._raeum(); lvl.set_flag(flag, true, true); for p in lvl.players: p.pup.play("cheer", 1.5)
