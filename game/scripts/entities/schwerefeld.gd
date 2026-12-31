@tool
class_name Schwerefeld extends Entity
## Schwerkraft-Schalter: Wer darauf tritt, fällt nach oben (oben = false) bzw. wieder nach unten (oben = true, hängt an der Decke).
@export var oben := false
@export var need_flag := ""
var m: MeshInstance3D
var cd := [0.0, 0.0]
var e: GPUParticles3D
func build(): m = Mat.inst("pfeilfeld", self); m.rotation.x = PI if oben else 0.0; var u := -1.0 if oben else 1.0; e = Fx.emitter(self, Vector3(0, 0.2 * u, 0), "p_spark", Color("a08aff"), 16, 1.3, {"size": 0.3, "v0": 1.5, "v1": 3.5, "dir": Vector3(0, u, 0), "spread": 3.0, "grav": Vector3.ZERO, "box": Vector3(0.8, 0.05, 0.6)}); light(Color("a08aff"), 1.0, 4.0, Vector3(0, u, 0.8))
func _physics_process(d):
	if ed(): return
	var ok := need_flag == "" or Array(need_flag.split(",")).any(func(n): return lvl.flag(n)); e.emitting = ok; m.set_instance_shader_parameter("icol", Color("a08aff") if ok else Color(0.35, 0.35, 0.4)); if not ok: return
	for i in 2:
		var p: Player = lvl.players[i]; cd[i] -= d
		if cd[i] <= 0 and p.mode == "normal" and p.is_on_floor() and (p.gdir < 0) == oben and absf(p.global_position.x - global_position.x) < 0.95 and absf(p.global_position.y - global_position.y) < 0.5: cd[i] = 1.0; p.flip()
