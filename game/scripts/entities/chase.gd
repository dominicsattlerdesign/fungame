@tool
class_name Chase extends Entity
## Verfolgungsjagd: eine Riesennuss rollt hinter den Spielern her. Erwischt -> schneller Neustart am Anfang.
@export var length := 70.0
@export var speed := 5.6
@export var flag := "nuss"
@export var model := "nut"
@export var ruf := "LAUFT! Die Riesennuss rollt!"
var m: Node3D
var on := false
var x := 0.0
var y := 0.0
var vy := 0.0
var snd := 0.0
var lastg := 0.0
func build(): m = Mat.inst(model, self, Vector3(-9, 1.75, 0), 1.15)
func start(): if lvl.flag(flag): m.visible = false
func on_respawn(): if on: _reset()
func _reset(): on = false; x = -9; vy = 0; lastg = global_position.y; m.position = Vector3(-9, 1.75, 0); lvl.cam.zone = {}; Snd.music(lvl.music)
func _physics_process(d):
	if ed() or lvl.flag(flag) or lvl.cut: return
	if not on:
		if lvl.players.all(func(p): return p.global_position.x > global_position.x and p.global_position.x < global_position.x + 14 and absf(p.global_position.y - global_position.y) < 6): _begin()
		return
	var lead := maxf(lvl.players[0].global_position.x, lvl.players[1].global_position.x) - (global_position.x + x); var sp := (speed if not Game.settings.easy else speed * 0.8) * clampf(lead / 9.0, 0.75, 1.35)
	x += sp * d; vy -= 26 * d; y = m.global_position.y + vy * d; var gy: float = lvl.ground_y(global_position.x + x)
	if gy > -900: lastg = gy
	if gy > -900 and y < gy + 1.75: y = gy + 1.75; vy = 0 if absf(vy) < 4 else -vy * 0.25
	elif gy < -900 and vy < 0 and y < lastg + 1.6: vy = 9.0  # hüpft über Lücken
	m.global_position = Vector3(global_position.x + x, y, 0); m.rotation.z -= sp * d / 1.8; snd -= d
	if snd < 0: snd = 1.7; Snd.sfx("roll", 2); lvl.cam.shake(0.12)
	if Engine.get_physics_frames() % 7 == 0: Fx.dust(self, m.global_position - Vector3(0.6, 1.6, -0.8), 3)
	for p in lvl.players:
		if p.alive() and p.global_position.distance_to(m.global_position - Vector3(0, 0.8, 0)) < 1.9: _caught(); return
		if not p.alive(): p.bubble_t = maxf(p.bubble_t, 5.0)
	if x >= length: _end()
func _begin():
	on = true; x = -9; lvl.cut = true; Snd.sfx("crack"); lvl.cam.shake(0.5); Snd.music("chase", 0.4); for p in lvl.players: p.pup.play("shock", 1.2); p.velocity = Vector3.ZERO
	await lvl.wait(1.1); lvl.cut = false; lvl.hud.hint(ruf, 3.0)
func _caught():
	Snd.sfx("boss_hurt"); lvl.cut = true; for p in lvl.players: p.pup.play("shock", 0.8)
	await Fade.out(0.3); for i in 2: lvl.players[i].warp(global_position + Vector3(3.0 + i * 1.4, 0.4, 0)); lvl.players[i].hearts = 3
	_reset(); lvl.cam.snap(); lvl.cut = false; lvl.hud.refresh(); Fade.in_(0.3)
func _end():
	lvl.set_flag(flag, true, true); Snd.sfx("crack"); Snd.sfx("cannon", -6); lvl.cam.shake(0.8); Snd.music(lvl.music); m.visible = false; Fx.poof(self, m.global_position); Fx.confetti(self, m.global_position); Game.add_coin(15); Game.toast.emit("Geschafft! +15 Münzen", "muenze"); for p in lvl.players: p.pup.play("cheer", 1.5)
