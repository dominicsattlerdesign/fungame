@tool
class_name Sturm extends Entity
## Gefahrenstrecke: Niemand läuft davon, es geht mitten hindurch. regen: Dinge fallen auf markierte Kreise. roll: Dinge rollen entgegen.
## Je weiter man kommt, desto dichter wird es. Theo und Ida können Rollendes zerhauen oder einfrieren.
@export var laenge := 60.0
@export_enum("regen", "roll") var art := "regen"
@export var model := "nut"
@export var flag := "sturm"
@export var ruf := "Achtung, von oben!"
@export var dichte := 1.0
var an := false
var t := 0.0
var n := 0
var fall: Array = []
func on_respawn(): if an: Snd.music(lvl.music); _raeum()
func _raeum():
	an = false; t = 0
	for f in fall: if is_instance_valid(f.k): f.k.queue_free(); f.m.queue_free()
	fall = []
func _physics_process(d):
	if ed() or lvl.flag(flag) or lvl.cut: return
	var P: Array = lvl.players.filter(func(p): return p.alive()); if P.is_empty(): _raeum(); return
	var in_: Array = P.filter(func(p): var q: float = p.global_position.x - global_position.x; return q > 0 and q < laenge and absf(p.global_position.y - lvl.ground_y(p.global_position.x)) < 30.0)
	if not an:
		if in_.is_empty(): return
		an = true; t = 1.6; lvl.hud.hint(ruf, 4.0); Snd.music("chase", 0.4); lvl.cam.shake(0.3)
	_fallen(d)
	if P.all(func(p): return p.global_position.x > global_position.x + laenge): _raeum(); lvl.set_flag(flag, true, true); Snd.music(lvl.music); Snd.sfx("cheer", -4); Game.add_coin(15); lvl.stats.coins += 15; Game.toast.emit("Mitten hindurch! +15 Münzen", "muenze"); for p in P: p.pup.play("cheer", 1.0)
	if lvl.flag(flag): return
	if in_.is_empty(): return
	t -= d; if t > 0: return
	n += 1; var k: float = clampf((in_[0].global_position.x - global_position.x) / laenge, 0.0, 1.0); var leicht: bool = Game.settings.easy; var z: Player = in_[n % in_.size()]
	if art == "roll":
		t = (lerpf(2.3, 1.5, k) if not leicht else 3.4) / dichte; var vorn: float = P.map(func(p): return p.global_position.x).max() + 19.0; var g: float = lvl.ground_y(vorn); var v := 0.0
		while g < -900 and v < 8.0: v += 1.0; g = lvl.ground_y(vorn + v)
		if g < -900: return
		_roll(vorn + v, g, n % 3 == 0, lerpf(5.2, 7.4, k) * (0.75 if leicht else 1.0)); if k > 0.55 and n % 4 == 1 and not leicht: _roll(vorn + v + 4.2, g, false, lerpf(5.2, 7.4, k))
	else:
		t = (lerpf(1.35, 0.75, k) if not leicht else 2.2) / dichte; var x: float = z.global_position.x + clampf(z.velocity.x, -8.0, 8.0) * [0.9, 0.35, 1.2][n % 3]; _fall(x); if k > 0.35 and not leicht: _fall(x + (3.1 if n % 2 else -3.1)); if k > 0.7 and not leicht and n % 2 == 0: _fall(x + (6.2 if n % 4 else -6.2))
func _roll(x: float, y: float, g: bool, v: float): var q := Rollding.new(); q.model = model; q.gross = g; q.tempo = v; q.ende = global_position.x - 3.0; q.position = Vector3(x, y + 3.0, 0); lvl.add_child(q); Snd.sfx("roll", -4); Fx.poof(lvl, q.position + Vector3(0, 1, 0))
func _fall(x: float):
	var y := lvl.ground_y(x); if y < -900 or x > global_position.x + laenge + 3.0: return
	var k := Mat.inst("plate", lvl, Vector3(x, y + 0.08, 0), 1.0); k.set_instance_shader_parameter("icol", Color("ff4a3a")); k.set_instance_shader_parameter("energy", 2.0); var m := Mat.inst(model, lvl, Vector3(x, y + 17.0, 0), 0.62); fall.append({"k": k, "m": m, "t": 0.0, "y": y}); Snd.sfx("whoosh", -12)
func _fallen(d: float):
	for f in fall:
		f.t += d; var z := f.t / 1.25 as float; f.k.scale = Vector3.ONE * (0.75 + 0.2 * sin(f.t * 16.0)); f.m.position.y = f.y + 0.9 + 16.0 * (1.0 - z * z); f.m.rotation.z += d * 5.0
		if z >= 1.0:
			Snd.sfx("punch", -6); lvl.cam.shake(0.14); Fx.dust(lvl, f.m.position, 9); Fx.poof(lvl, f.m.position); for p in lvl.players: if p.alive() and absf(p.global_position.x - f.m.position.x) < 1.35 and absf(p.global_position.y - f.y) < 2.0: p.hurt(f.m.position)
			f.k.queue_free(); f.m.queue_free()
	fall = fall.filter(func(f): return f.t < 1.25)
