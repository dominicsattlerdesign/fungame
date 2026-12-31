@tool
class_name Campfire extends Entity
var l: OmniLight3D
func build():
	Mat.inst("campfire", self, Vector3(0, 0, -1.0)); Fx.emitter(self, Vector3(0, 0.3, -1.0), "p_smoke", Color(1.0, 0.55, 0.15), 22, 0.8, {"size": 0.75, "v0": 0.8, "v1": 1.8, "spread": 14.0, "grav": Vector3(0, 1.5, 0), "ball": 0.2}); Fx.emitter(self, Vector3(0, 0.5, -1.0), "p_glow", Color(1, 0.75, 0.3), 10, 1.8, {"size": 0.1, "v0": 0.8, "v1": 2.0, "spread": 25.0, "grav": Vector3(0, 0.6, 0), "ball": 0.3}); l = light(Color("ffa04a"), 3.0, 9.0, Vector3(0, 1.2, 0)); if not ed(): Snd.ambient(self, "amb_fire", Vector3.ZERO, 8)
func _process(_d): l.light_energy = 2.8 + sin(Time.get_ticks_msec() * 0.013) * 0.4 + sin(Time.get_ticks_msec() * 0.031) * 0.3
