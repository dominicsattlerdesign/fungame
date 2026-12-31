@tool
class_name Life extends Node3D
## Lebendige Umgebung über die Levellänge: Schmetterlinge, Vögel, Fische, Glühwürmchen, Blätter, Lichtstrahlen.
@export var length := 200.0
@export var water_y := -5.0
@export var butterflies := 18
@export var birds := 7
@export var fish := 14
@export var fireflies := false
@export var shafts := 16
@export var petals := true
@export var petal_a := Color("ffc0dc")
@export var petal_b := Color("c8f07a")
@export var petal_tex := "p_leaf"
@export var schwarm := 0        ## frei schwimmende Fischschwärme (Unterwasser)
@export var tiefe := Vector2(-12, 0)
@export var blasen := false
@export var funken := false     ## Vulkanfunken
@export var y := 1.0
var it: Array = []
var t := 0.0
func _ready():
	var r := RandomNumberGenerator.new(); r.seed = 11
	for i in butterflies: var m := Mat.inst("butterfly", self, Vector3(r.randf() * length, y + r.randf_range(0.6, 4), r.randf_range(-4, 1.8)), r.randf_range(0.8, 1.4)); m.set_instance_shader_parameter("icol", Color.from_hsv(r.randf(), 0.65, 1)); it.append([m, 0, m.position, r.randf() * 99, r.randf_range(0.5, 1.2)])
	for i in birds: var m := Mat.inst("feather_bird", self, Vector3(r.randf() * length, y + r.randf_range(7, 15), r.randf_range(-22, -7)), r.randf_range(1.6, 2.6)); m.set_instance_shader_parameter("icol", [Color("ff7a5a"), Color("5ab8ff"), Color("ffd84a"), Color("ffffff")][i % 4]); it.append([m, 1, m.position, r.randf() * 99, r.randf_range(2.5, 4.5)])
	for i in fish: var m := Mat.inst("fish", self, Vector3(r.randf() * length, water_y - 0.4, r.randf_range(-6, 3)), r.randf_range(1.0, 1.7)); it.append([m, 2, m.position, r.randf() * 99, r.randf_range(0.8, 1.6)])
	for i in schwarm:
		var c := Vector3(r.randf() * length, r.randf_range(tiefe.x, tiefe.y), r.randf_range(-16, -3)); var hue := r.randf(); var ph := r.randf() * 99; var sp := r.randf_range(0.5, 1.1)
		for k in r.randi_range(4, 9): var m := Mat.inst("fish", self, c + Vector3(r.randfn() * 1.3, r.randfn() * 0.8, r.randfn() * 0.8), r.randf_range(0.9, 1.9)); m.set_instance_shader_parameter("icol", Color.WHITE); m.set_meta("hue", hue); it.append([m, 3, m.position, ph + r.randf() * 0.4, sp])
	for i in shafts: var q := Mat.quad(Mat.get_mat("shaft"), Vector2(r.randf_range(2.5, 5), 15), self, Vector3((i + r.randf()) * length / shafts, y + 5.0, r.randf_range(-7, -2.5))); q.rotation.z = -0.42
	var x := 10.0
	while x < length:
		var a := Fx.emitter(self, Vector3(x, y + 4, -1), "p_glow", Color(1, 0.95, 0.7, 0.55), 26, 7.0, {"size": 0.09, "v0": 0.05, "v1": 0.3, "grav": Vector3.ZERO, "box": Vector3(11, 5, 5), "turb": 0.6, "fade": true}); a.visibility_aabb = AABB(Vector3(-13, -8, -8), Vector3(26, 16, 16))
		if petals: var b := Fx.emitter(self, Vector3(x, y + 9, -2), petal_tex, petal_a, 9, 9.0, {"add": false, "size": 0.24, "v0": 0.2, "v1": 0.6, "dir": Vector3(1, -1, 0), "spread": 40.0, "grav": Vector3(0.12, -0.22, 0), "box": Vector3(11, 1, 5), "turb": 0.8, "col2": petal_b, "s0": 1.0}); b.visibility_aabb = AABB(Vector3(-15, -14, -8), Vector3(34, 18, 16))
		if blasen: var e := Fx.emitter(self, Vector3(x, tiefe.x, -2), "p_bubble", Color(0.8, 0.97, 1.0, 0.8), 22, 9.0, {"add": false, "size": 0.22, "v0": 0.8, "v1": 1.6, "dir": Vector3.UP, "spread": 12.0, "grav": Vector3(0, 0.08, 0), "box": Vector3(11, 2, 6), "turb": 0.7, "s0": 0.5}); e.visibility_aabb = AABB(Vector3(-14, -4, -9), Vector3(28, 24, 18))
		if funken: var e := Fx.emitter(self, Vector3(x, y, -2), "p_glow", Color("ff8a3a"), 22, 6.0, {"size": 0.12, "v0": 0.4, "v1": 1.4, "dir": Vector3.UP, "spread": 30.0, "grav": Vector3(0.2, 0.2, 0), "box": Vector3(11, 4, 6), "turb": 1.2, "fade": true}); e.visibility_aabb = AABB(Vector3(-14, -8, -9), Vector3(28, 24, 18))
		if fireflies: var c := Fx.emitter(self, Vector3(x, y + 2, 0), "p_glow", Color("d8ff6a"), 16, 6.0, {"size": 0.22, "v0": 0.2, "v1": 0.7, "grav": Vector3.ZERO, "box": Vector3(11, 2.4, 4), "turb": 1.5, "fade": true}); c.visibility_aabb = AABB(Vector3(-13, -5, -6), Vector3(26, 10, 12))
		x += 22.0
func _process(d):
	t += d
	for a in it:
		var m: MeshInstance3D = a[0]; var h: Vector3 = a[2]; var p: float = a[3] + t * a[4]; var o := m.position
		match a[1]:
			0: m.position = h + Vector3(sin(p * 0.7) * 2.4, sin(p * 1.9) * 0.6 + sin(p * 0.5) * 0.5, cos(p * 0.6) * 1.2)
			1: m.position = Vector3(fposmod(h.x + p * 1.6, length + 40) - 20, h.y + sin(p * 0.6) * 1.4, h.z)
			2:
				m.position = h + Vector3(sin(p * 0.5) * 5.0, 0, cos(p * 0.7) * 1.2); var j := fmod(p, 17.0); if j < 1.2: m.position.y += sin(j / 1.2 * PI) * 2.3; m.rotation.z = cos(j / 1.2 * PI) * 0.9
				else: m.rotation.z = 0
			3: m.position = h + Vector3(sin(p * 0.32) * 9.0, sin(p * 0.9) * 0.7, cos(p * 0.32) * 2.4)
		var v := m.position - o; if Vector2(v.x, v.z).length() > 0.0005: m.rotation.y = lerp_angle(m.rotation.y, atan2(-v.z, v.x), 0.1)
