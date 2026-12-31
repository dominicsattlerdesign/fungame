@tool
class_name TeamCannon extends Entity
## Teamkanone: Luma lädt Energie (halten), Mika zielt (halten + Stick) und feuert mit Angriff, sobald sie geladen ist.
@export var targets := PackedVector2Array([Vector2(18, 4), Vector2(22, 8), Vector2(26, 2)])
@export var flag := "kanone"
const V := 23.0
const G := 20.0
var piv: Node3D
var ang := 25.0
var charge := 0.0
var crystal: ChargeCrystal
var tn: Array = []
var hitt: Array = []
var dots: Array = []
var ball: Node3D
var bv := Vector2.ZERO
var glow: MeshInstance3D
var cd := 0.0
var snd := 0.0
func build():
	Mat.inst("cannon_base", self, Vector3(0, 0, -1.3), 1.35); piv = Node3D.new(); piv.position = Vector3(0, 1.75, -1.3); add_child(piv); glow = Mat.inst("cannon_barrel", piv, Vector3.ZERO, 1.35); piv.rotation.z = deg_to_rad(ang)
	for v in targets: var t := Node3D.new(); t.position = Vector3(v.x, v.y, 0); add_child(t); var a := Mat.inst("mirror_disc", t, Vector3.ZERO, 1.7); a.rotation.y = 0.0; var c := Mat.inst("orb", t, Vector3(0, 0, 0.15), 1.5); c.set_instance_shader_parameter("icol", Color("ff5a7a")); tn.append(t); hitt.append(false)
	for i in 16: var d := Mat.inst("orb", self, Vector3.ZERO, 0.35); d.set_instance_shader_parameter("icol", Color("ffe27a")); d.visible = false; dots.append(d)
func start(): add_to_group("interact"); radius = 1.8; crystal = ChargeCrystal.new(); crystal.cn = self; crystal.position = Vector3(-4.2, 0, 0); add_child(crystal); if lvl.flag(flag): for t in tn: t.visible = false
func done() -> bool: return lvl.flag(flag)
func can_use(p, _g) -> bool: return p.hero == 0 and not done()
func refuse(p): if p.hero == 1 and not done(): lvl.hud.hint("Luma lädt die Kanone am Kristall links. Mika zielt!", 3.0)
func prompt(_g) -> String: return "Halten: Kanone zielen"
func begin(_p): lvl.cam.zone = {"pos": global_position + Vector3(11, 4.5, 0), "dist": 25.0, "w": 0.8}
func end(_p): lvl.cam.zone = {}; for d in dots: d.visible = false
func anim(_p) -> String: return "crank"
func hold(p, d) -> bool:
	var a := Inp.axis(p.idx); var x := a.y if absf(a.y) > absf(a.x) else -a.x; snd -= d
	if x != 0: ang = clampf(ang + x * d * 24.0, 2.0, 78.0); if snd < 0: snd = 0.25; Snd.sfx("wheel", -14)
	if charge < 1.0: lvl.hud.hint("Luma muss die Kanone am Kristall aufladen!", 0.6)
	else: lvl.hud.hint("Geladen! Feuer mit %s!" % Inp.glyph(p.idx, "attack"), 0.6)
	if Inp.just(p.idx, "attack") and charge >= 1.0 and ball == null: fire()
	return not done()
func muzzle() -> Vector2: return Vector2(0, 1.75) + Vector2.from_angle(deg_to_rad(ang)) * 2.4
func fire():
	charge = 0; Snd.sfx("cannon"); lvl.cam.shake(0.45); for p in lvl.players: Inp.rumble(p.idx, 0.8, 0.8, 0.3)
	ball = Mat.inst("orb", self, Vector3(muzzle().x, muzzle().y, 0), 1.6); ball.set_instance_shader_parameter("icol", Color("7affea")); ball.set_instance_shader_parameter("energy", 3.0); bv = Vector2.from_angle(deg_to_rad(ang)) * V; var g := Fx.emitter(ball, Vector3.ZERO, "p_star", Color("ffe27a"), 24, 0.6, {"size": 0.4, "pre": 0.0}); g.local_coords = false
	Fx.poof(self, to_global(Vector3(muzzle().x, muzzle().y, 0.3)))
func _physics_process(d):
	if ed(): return
	piv.rotation.z = lerp_angle(piv.rotation.z, deg_to_rad(ang), 0.3); glow.set_instance_shader_parameter("energy", 0.5 + charge * 2.5); glow.set_instance_shader_parameter("icol", Color("7affea"))
	for t in tn: t.rotation.z += d; t.scale = Vector3.ONE * (1.0 + 0.05 * sin(Time.get_ticks_msec() * 0.004))
	var aiming: bool = lvl.players.any(func(p): return p.op == self); var v := Vector2.from_angle(deg_to_rad(ang)) * V
	for i in dots.size(): var tt := (i + 1) * 0.105; dots[i].visible = aiming; dots[i].position = Vector3(muzzle().x + v.x * tt, muzzle().y + v.y * tt - G * tt * tt / 2, 0)
	if ball:
		ball.position += Vector3(bv.x, bv.y, 0) * d; bv.y -= G * d
		for i in tn.size(): if not hitt[i] and ball.position.distance_to(tn[i].position) < 1.45: hitt[i] = true; var g: Vector3 = tn[i].global_position; tn[i].visible = false; Snd.sfx("pop"); Snd.sfx("star"); Fx.confetti(self, g); Fx.sparkle(self, g); lvl.hud.hint("Treffer! %d von %d" % [hitt.count(true), hitt.size()], 2.0); bv = Vector2(0, 5)
		if ball.position.y < -7: ball.queue_free(); ball = null
		if hitt.all(func(x): return x): 
			if ball: ball.queue_free(); ball = null
			lvl.set_flag(flag, true, true); for p in lvl.players: p.pup.play("cheer", 1.4)
