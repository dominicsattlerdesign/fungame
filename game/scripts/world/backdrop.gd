@tool
class_name Backdrop extends Node3D
## Hintergrundlandschaft: Hügel mit Wald, Bergsilhouetten, Fluss über die ganze Levellänge.
@export var length := 200.0
@export var water_y := -5.0
@export var start_z := -11.0
@export var seed_ := 3
@export var density := 1.0
@export var species: PackedStringArray = []     ## leer = Bäume der Welt
@export var hills := true
@export var vulkan := 0.0          ## x-Position des Vulkans (0 = keiner)
@export var wolken := false       ## schwebende Wolkeninseln statt Hügel
@export var planeten := false
var _n := FastNoiseLite.new()

func bh(x: float, z: float) -> float:
	var d := -(z - start_z); var bank := smoothstep(0.0, 9.0, d + _n.get_noise_1d(x * 1.2) * 9.0)
	var hills := (_n.get_noise_2d(x * 0.8, z * 1.3) * 0.5 + 0.5) * 6.0 * smoothstep(4, 45, d) + d * 0.05
	return lerpf(water_y - 2.5, water_y + 3.0 + hills + _n.get_noise_2d(x * 4, z * 4) * 1.0, bank)

func _ready():
	if species.is_empty(): species = PackedStringArray(Welt.v("species"))
	_n.seed = seed_; _n.frequency = 0.02; var x0 := -55.0; var x1 := length + 55.0; var r := RandomNumberGenerator.new(); r.seed = seed_ * 31
	if hills: _hills(x0, x1, r)
	if wolken: _clouds(x0, x1, r)
	if planeten: _planets(r)
	if vulkan != 0.0: var vm := Mat.inst("vulkan", self, Vector3(vulkan, water_y - 1.0, -78), 1.0); vm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var sm := Fx.emitter(self, Vector3(vulkan, water_y + 28.0, -78), "p_smoke", Color(0.45, 0.36, 0.42, 0.8), 26, 9.0, {"add": false, "size": 9.0, "v0": 1.5, "v1": 3.0, "dir": Vector3(0.4, 1, 0), "spread": 14.0, "grav": Vector3(0.3, 0.1, 0), "fade": true}); sm.visibility_aabb = AABB(Vector3(-40, -5, -20), Vector3(80, 60, 40)); Fx.emitter(self, Vector3(vulkan, water_y + 26.5, -77), "p_glow", Color("ffb04a"), 30, 2.2, {"size": 0.9, "v0": 5.0, "v1": 11.0, "spread": 24.0, "grav": Vector3(0, -7, 0)})
	var wk: String = Welt.v("water")
	if wk != "": _water(x0, x1, wk)
	Ground.terrain_mat().set_shader_parameter("water_y", water_y if wk == "water" else -100.0)
func _hills(x0: float, x1: float, r: RandomNumberGenerator):
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var nx := int((x1 - x0) / 2.6); var nz := 30
	for i in nx + 1:
		for j in nz + 1: var z := start_z - pow(float(j) / nz, 1.35) * 85.0; var x := lerpf(x0, x1, float(i) / nx); st.set_color(Color(0, 0, 0)); st.add_vertex(Vector3(x, bh(x, z), z))
	for i in nx:
		for j in nz: var q := i * (nz + 1) + j; for k in [q, q + 1, q + nz + 2, q, q + nz + 2, q + nz + 1]: st.add_index(k)
	st.generate_normals(); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = Ground.terrain_mat(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	var T := {}
	for i in int((x1 - x0) * 1.5 * density):
		var z := start_z - 5.0 - pow(r.randf(), 1.3) * 62.0; var x := r.randf_range(x0, x1); var y := bh(x, z)
		if y < water_y + 1.2 or _n.get_noise_2d(x * 2.5, z * 2.5 + 99) < -0.12: continue
		var n: String = species[r.randi() % species.size()]
		if _n.get_noise_2d(x * 1.1, z + 300.0) > 0.18 and species.has("tree_fir"): n = "tree_fir"
		_put(T, n, Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.9, 1.7)), Vector3(x, y - 0.1, z)))
	var bank: Array = Welt.v("bank")
	for i in int((x1 - x0) * 0.9):
		var z := start_z - 2.0 - r.randf() * 14.0; var x := r.randf_range(x0, x1); var y := bh(x, z)
		if y > water_y + 0.5: _put(T, bank[r.randi() % bank.size()], Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.9, 1.9)), Vector3(x, y, z)))
		elif y > water_y - 1.6 and Welt.v("reed") != "": _put(T, Welt.v("reed") if r.randf() < 0.75 else Welt.v("reed_rock"), Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(1.0, 1.6)), Vector3(x, water_y - 0.1, z)))
	for i in int((x1 - x0) * 0.12): var z := r.randf_range(start_z + 1.0, start_z - 4.0); var x := r.randf_range(x0, x1); if Welt.v("lily") != "" and bh(x, z) < water_y - 0.4: _put(T, Welt.v("lily"), Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(1.0, 1.8)), Vector3(x, water_y + 0.05, z)))
	for k in T: _emit(k, T[k])
	_ridge(-105, 17, 9, Welt.v("ridge_a"), 5.0); _ridge(-150, 30, 17, Welt.v("ridge_b"), 8.0)
func _water(x0: float, x1: float, wk: String):
	var w := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(x1 - x0, 60); pm.subdivide_width = int((x1 - x0) / 1.6); pm.subdivide_depth = 36; w.mesh = pm; w.position = Vector3((x0 + x1) / 2, water_y, -8); w.name = "Wasser"
	w.material_override = water_mat(Welt.v("shallow"), Welt.v("deep")) if wk == "water" else Mat.get_mat(wk); w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(w)
	if wk != "water": return
	var bed := MeshInstance3D.new(); var bm := PlaneMesh.new(); bm.size = Vector2(x1 - x0, 60); bed.mesh = bm; bed.position = w.position + Vector3(0, -3.4, 0); bed.material_override = Ground.terrain_mat(); add_child(bed)

static func water_mat(a := Color(0.18, 0.78, 0.74), b := Color(0.02, 0.22, 0.42), flow := 0.05) -> ShaderMaterial:
	return Mat.make("water", {"n1": Mat.tex("water_n"), "n2": Mat.tex("water_n2"), "caus": Mat.tex("caustics"), "shallow": a, "deep": b, "flow": flow})

func _put(T: Dictionary, n: String, t: Transform3D):
	var k := n + "|" + str(int(floor(t.origin.x / 40.0))); if not T.has(k): T[k] = []
	T[k].append(t)
func _emit(k: String, a: Array):
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Mat.mesh(k.get_slice("|", 0)); mm.instance_count = a.size()
	for i in a.size(): mm.set_instance_transform(i, a[i])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(mi)
func _ridge(z: float, top: float, amp: float, c: Color, step_: float):
	# Gebirgszug mit Tiefe, Fels, Schnee und Luftperspektive
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var x0 := -200.0; var nx := int((length + 400.0) / (step_ * 0.55)); var nz := 14; var q := FastNoiseLite.new(); q.seed = seed_ + int(top); q.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; q.fractal_type = FastNoiseLite.FRACTAL_RIDGED; q.fractal_octaves = 5; q.frequency = 0.011
	for i in nx + 1:
		for j in nz + 1:
			var x := x0 + i * step_ * 0.55; var v := float(j) / nz; var zz := z + 20.0 - v * 52.0; var e := sin(PI * clampf(v * 1.15, 0, 1)); var y := -12.0 + e * (top * 0.42 + (q.get_noise_2d(x, zz * 1.3) * 0.5 + 0.5) * amp * 2.1 + 8.0)
			st.add_vertex(Vector3(x + _n.get_noise_2d(zz * 3.0, x) * 2.0, y, zz))
	for i in nx:
		for j in nz: var o := i * (nz + 1) + j; for k in [o, o + 1, o + nz + 2, o, o + nz + 2, o + nz + 1]: st.add_index(k)
	st.generate_normals()
	var schnee: float = Welt.v("schnee"); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = Mat.make("berg", {"dunst": c, "unten": Welt.v("ridge_low"), "rock_t": Mat.tex("rock"), "noise_t": Mat.tex("noise"), "schnee_y": top * 0.42 + amp * 0.55 if schnee > 0 else 999.0, "haze": 0.42 if top < 25 else 0.62}); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)

func _clouds(x0: float, x1: float, r: RandomNumberGenerator):
	var T := {}
	for i in int((x1 - x0) / 3.4): var z := -9.0 - pow(r.randf(), 1.2) * 62.0; _put(T, "wolke", Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(1.6, 1, 1) * r.randf_range(1.0, 2.6)), Vector3(r.randf_range(x0, x1), r.randf_range(-6.0, 3.0) - z * r.randf_range(-0.06, 0.22), z)))
	var x := x0
	while x < x1:
		# schwebende Inseln mit Türmen
		var z := r.randf_range(-46, -17); var y := r.randf_range(-3.0, 5.0) - z * 0.05; var s := r.randf_range(1.0, 1.7); _put(T, "rock_pillar", Transform3D(Basis(Vector3.RIGHT, PI).scaled(Vector3(2.6, 0.75, 2.4) * s), Vector3(x, y - 1.6 * s, z)))
		for k in 3: _put(T, "wolke", Transform3D(Basis(Vector3.UP, r.randf() * 6.0).scaled(Vector3.ONE * s * r.randf_range(0.8, 1.3)), Vector3(x + (k - 1) * 3.0 * s, y - 0.4, z + r.randf_range(-1, 1.6))))
		for k in 3: _put(T, ["turm_blau", "turm_rosa", "turm_uhr", "tree_blossom", "windrad"][r.randi() % 5], Transform3D(Basis(Vector3.UP, r.randf_range(-0.5, 0.5)).scaled(Vector3.ONE * s * r.randf_range(0.8, 1.15)), Vector3(x + (k - 1) * 2.5 * s, y, z - r.randf_range(-0.4, 1.5))))
		if r.randf() < 0.5: _put(T, "ballon", Transform3D(Basis().scaled(Vector3.ONE * r.randf_range(0.9, 1.6)), Vector3(x + 8, y + r.randf_range(6, 11), z + 4)))
		x += r.randf_range(12, 19)
	for k in T: _emit(k, T[k])
func _planets(r: RandomNumberGenerator):
	var x := 6.0; var i := 0
	while x < length + 30.0:
		var m := Mat.inst(["planet_ring", "planet_blau", "planet_lila"][i % 3], self, Vector3(x, r.randf_range(12, 27), r.randf_range(-95, -70)), r.randf_range(0.9, 1.5)); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x += r.randf_range(34, 52); i += 1
		var s := Mat.inst("satellit" if i % 2 else "rakete", self, Vector3(x - 18, r.randf_range(8, 15), r.randf_range(-34, -22)), 1.3); s.rotation = Vector3(0.3, r.randf() * 6, 0.5 if i % 2 else -0.9)
