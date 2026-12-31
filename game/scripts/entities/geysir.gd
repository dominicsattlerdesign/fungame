@tool
class_name Geysir extends Entity
## Bricht im Takt aus. lava: tut weh. Sonst: warmer Dampf trägt Figuren nach oben.
@export var lava := true
@export var hoehe := 5.0
@export var periode := 3.2
@export var phase := 0.0
@export var dauer := 1.2
var e: GPUParticles3D
var w: GPUParticles3D
var t := 0.0
var an := false
var li: OmniLight3D
func build():
	Mat.inst("geysir", self, Vector3(0, 0, 0), 0.9); var c := Color("ff8a2a") if lava else Color(0.95, 0.98, 1.0, 0.85); var v := sqrt(2.0 * 12.0 * hoehe)
	e = Fx.emitter(self, Vector3(0, 0.4, 0.1), "p_glow" if lava else "p_smoke", c, 60, 1.0, {"add": lava, "size": 1.3 if lava else 1.8, "v0": v * 0.75, "v1": v, "dir": Vector3.UP, "spread": 5.0, "grav": Vector3(0, -12 if lava else -4, 0), "ball": 0.3, "pre": 0.0}); e.visibility_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, hoehe + 6, 8)); e.emitting = false
	w = Fx.emitter(self, Vector3(0, 0.5, 0.1), "p_smoke", Color(1, 0.8, 0.6, 0.7) if lava else c, 8, 0.8, {"add": false, "size": 0.8, "v0": 0.8, "v1": 1.8, "dir": Vector3.UP, "spread": 20.0, "grav": Vector3(0, 1, 0)}); li = light(c, 0.8, 5.0, Vector3(0, 1.5, 1))
func _physics_process(d):
	if ed(): return
	t += d; var k := fmod(t + phase * periode, periode); var n := k > periode - dauer; w.emitting = k > periode - dauer - 0.8 and not n
	if n != an: an = n; e.emitting = n; li.light_energy = 4.0 if n else 0.8; if n and lvl.players.any(func(p): return absf(p.global_position.x - global_position.x) < 13): Snd.sfx("geysir", -6)
	if not n: return
	for p in lvl.players:
		if not p.alive(): continue
		var v: Vector3 = p.global_position - global_position
		if lava and absf(v.x) < 0.85 and v.y > -1 and v.y < hoehe * minf(1.0, (k - periode + dauer) * 5.0) - 0.3: p.hurt(global_position)
		elif not lava and absf(v.x) < 1.2 and v.y > -0.5 and v.y < hoehe and p.mode == "normal" and not p.ride: p.velocity.y = move_toward(p.velocity.y, 11.0, d * 90); p.boost_t = 0.1; p.jumps = mini(p.jumps, 1); p.air_t = 0.2
