@tool
class_name Ground extends Node3D
## Begehbares Gelände: Oberkante als Linienzug (x,y), daraus entstehen Mesh, Kollision und Bewuchs.
@export var points := PackedVector2Array([Vector2(0, 0), Vector2(10, 0)]): set = _p
@export var bottom := -9.0
@export var front := 2.7
@export var back := 6.0
@export var back_rise := 1.2
@export var solid := true
@export var path := true
@export var grass := 1.0
@export var flowers := 1.0
@export var overhang := 0.0
@export var seed_ := 1
var _noise := FastNoiseLite.new()
var _built := false

func _p(v): points = v; if _built: _build()
func _ready(): _build()

func h(x: float) -> float:
	if x <= points[0].x: return points[0].y
	for i in points.size() - 1:
		if x <= points[i + 1].x: return lerpf(points[i].y, points[i + 1].y, smoothstep(0, 1, inverse_lerp(points[i].x, points[i + 1].x, x)) * 0.35 + 0.65 * inverse_lerp(points[i].x, points[i + 1].x, x))
	return points[-1].y

func _surf(x: float, z: float) -> float:
	var y := h(x); var wx := x + global_position.x; var wz := z + global_position.z
	if z < -1.6: var k := smoothstep(-1.6, -back, z); y += k * back_rise + _noise.get_noise_2d(wx * 5.0, wz * 5.0) * 0.8 * smoothstep(-1.6, -3.5, z)
	if z > 1.5: y -= smoothstep(1.5, front, z) * (0.18 + 0.2 * absf(_noise.get_noise_2d(wx * 9.0, 7.0)))
	return y

## Raue Wand: verschiebt einen Punkt entlang ALLER Wände, auf denen er liegt. So treffen sich Kanten exakt und es entstehen keine Schlitze.
## Seitenwände wachsen nur nach außen, damit zum Nachbarblock keine Lücke bleibt.
func _wand(p: Vector3, d: float) -> Vector3:
	var w := p + global_position; var k := smoothstep(0.05, 1.2, d); var o := Vector3.ZERO
	var a := _noise.get_noise_3d(w.x * 7.0, w.y * 9.0, w.z * 7.0) * 0.75 + _noise.get_noise_3d(w.x * 20.0, w.y * 26.0, w.z * 20.0) * 0.3
	var rand := overhang * smoothstep(0.3, 6.0, d)
	if is_equal_approx(p.z, front): o.z += a * k - 0.16 * smoothstep(0.0, 0.25, d) * (1.0 - smoothstep(0.25, 0.8, d)) - rand
	if is_equal_approx(p.z, -back): o.z -= absf(a) * k - rand
	if is_equal_approx(p.x, points[0].x): o.x -= absf(a) * k * 0.8 + 0.04 * k - rand
	if is_equal_approx(p.x, points[-1].x): o.x += absf(a) * k * 0.8 + 0.04 * k - rand
	return p + o

func _build():
	_built = true
	for c in get_children(): if c.has_meta("gen"): c.free()
	_noise.seed = 5; _noise.frequency = 0.03
	var x0 := points[0].x; var x1 := points[-1].x; var nx := maxi(2, int((x1 - x0) / 0.55)); var nz := int((front + back) / 0.55); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var idx := [0]
	var panel := func(a: int, b: int, flip: bool, f: Callable):
		var o: int = idx[0]
		for i in a + 1:
			for j in b + 1: f.call(float(i) / a, float(j) / b)
		for i in a:
			for j in b:
				var q := o + i * (b + 1) + j
				for k in ([q, q + b + 2, q + 1, q, q + b + 1, q + b + 2] if flip else [q, q + 1, q + b + 2, q, q + b + 2, q + b + 1]): st.add_index(k)
		idx[0] += (a + 1) * (b + 1)
	st.set_smooth_group(0)
	panel.call(nx, nz, true, func(u, v):
		var x := lerpf(x0, x1, u); var z := lerpf(-back, front, v); var e := minf(x - x0, x1 - x); var y := _surf(x, z)
		var pm := 0.0
		if path: pm = smoothstep(1.35, 0.6, absf(z + 0.2 + _noise.get_noise_1d((x + global_position.x) * 6.0) * 0.8)) * smoothstep(-0.2, 1.2, e)
		st.set_color(Color(0, pm, 0)); st.add_vertex(Vector3(x, y, z)))
	var ny := int(clampf((h((x0 + x1) / 2) - bottom) / 0.6, 4, 26)); var dep := func(v: float, top: float) -> float: return pow(v, 1.5) * (top - bottom)
	panel.call(nx, ny, true, func(u, v):
		var x := lerpf(x0, x1, u); var t := _surf(x, front); var d: float = dep.call(v, t); st.set_color(Color(clampf(d * 0.5, 0, 1), 0, 0)); st.add_vertex(_wand(Vector3(x, t - d, front), d)))
	# Rückwand und Unterseite: der Block ist rundum geschlossen
	panel.call(nx, ny, false, func(u, v):
		var x := lerpf(x0, x1, u); var t := _surf(x, -back); var d: float = dep.call(v, t); st.set_color(Color(clampf(d * 0.5, 0, 1), 0, 0)); st.add_vertex(_wand(Vector3(x, t - d, -back), d)))
	panel.call(nx, nz, false, func(u, v):
		var x := lerpf(x0, x1, u); var z := lerpf(-back, front, v); st.set_color(Color(1, 0, 0)); st.add_vertex(_wand(Vector3(x, bottom, z), _surf(x, z) - bottom)))
	for s in 2:
		panel.call(ny if s == 0 else nz, nz if s == 0 else ny, false, func(u, v):
			var q: float = u if s == 0 else v; var w: float = v if s == 0 else u
			var x := x0 if s == 0 else x1; var z := lerpf(-back, front, w); var t := _surf(x, z); var d: float = dep.call(q, t); st.set_color(Color(clampf(d * 0.5, 0, 1), 0, 0)); st.add_vertex(_wand(Vector3(x, t - d, z), d)))
	st.generate_normals()
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = terrain_mat(); _add(mi)
	if solid:
		var body := StaticBody3D.new(); body.collision_layer = 1; body.collision_mask = 0; body.add_to_group("ground")
		for i in points.size() - 1:
			var a := points[i]; var b := points[i + 1]
			if b.x - a.x < 0.01: continue
			var c := ConvexPolygonShape3D.new(); var by := minf(bottom, minf(a.y, b.y) - 1.0); var pts := PackedVector3Array()
			for z in [-2.5, 2.5]: for p in [a, b, Vector2(a.x, by), Vector2(b.x, by)]: pts.append(Vector3(p.x, p.y, z))
			c.points = pts; var cs := CollisionShape3D.new(); cs.shape = c; body.add_child(cs)
		_add(body)
	_scatter(x0, x1)

func _add(n: Node): n.set_meta("gen", true); add_child(n)

static func terrain_mat() -> ShaderMaterial:
	if Mat._m.has("terrain"): return Mat._m.terrain
	var m := Mat.make("terrain", {"grass_t": Mat.tex("grass"), "rock_t": Mat.tex("rock"), "dirt_t": Mat.tex("dirt"), "grass_n": Mat.tex("grass_n"), "rock_n": Mat.tex("rock_n"), "dirt_n": Mat.tex("dirt_n"), "noise_t": Mat.tex("noise"), "caus_t": Mat.tex("caustics")}); Mat._m.terrain = m; Welt.paint(m); return m

## Meereswelt: was über der Wasserlinie wächst, ist Strandgrün statt Korallen
const LAND := {"seegras": "grass_tuft", "kelp_rot": "cycad", "anemone_a": "flower_yellow", "anemone_b": "flower_pink", "anemone_c": "flower_yellow"}
func _scatter(x0: float, x1: float):
	var r := RandomNumberGenerator.new(); r.seed = seed_ * 977 + int(x0 + global_position.x); var L := x1 - x0; var A := {}
	var an_land: bool = Welt.cur == "meer" and not Engine.is_editor_hint() and Level.me != null and absf(Level.me.swim_y) < 1.0
	var put := func(n: String, x: float, z: float, s: float, tilt := 0.15):
		if an_land and _surf(x, z) + global_position.y > 0.25: n = LAND.get(n, n)
		if not A.has(n): A[n] = []
		A[n].append(Transform3D(Basis.from_euler(Vector3(r.randf_range(-tilt, tilt), r.randf() * TAU, r.randf_range(-tilt, tilt))).scaled(Vector3(s, s * r.randf_range(0.8, 1.25), s)), Vector3(x, _surf(x, z) - 0.02, z)))
	if grass > 0:
		for i in int(L * 26 * grass * Welt.v("tuft_n")):
			var x := r.randf_range(x0 + 0.05, x1 - 0.05); var z: float = r.randf_range(-back, front - 0.05); 
			if path and absf(z + 0.2) < 0.95 and r.randf() < 0.88 and x > x0 + 1.0 and x < x1 - 1.0: continue
			var n := _noise.get_noise_2d((x + global_position.x) * 9.0, z * 9.0 + global_position.z)
			if n < -0.22 and r.randf() < 0.6: continue
			put.call(Welt.v("tuft"), x, z, r.randf_range(0.7, 1.25) * (1.0 if z < 1.4 else 0.75))
		for i in int(L * 5 * grass * Welt.v("tuft_n")): put.call(Welt.v("tuft"), r.randf_range(x0, x1), front - r.randf() * 0.12, r.randf_range(0.8, 1.2), 0.5)
		for i in int(L * 0.35 * grass): put.call(Welt.v("fern"), r.randf_range(x0 + 0.5, x1 - 0.5), r.randf_range(-back + 0.4, -2.0), r.randf_range(0.6, 1.1))
	if flowers > 0:
		for i in int(L * 0.32 * flowers):
			var cx := r.randf_range(x0 + 0.6, x1 - 0.6); var cz: float = r.randf_range(-4.8, -1.6) if r.randf() < 0.65 else r.randf_range(1.6, 2.3); var k: String = Welt.v("flowers")[r.randi() % 3]
			for j in r.randi_range(2, 6): put.call(k, clampf(cx + r.randfn() * 0.5, x0 + 0.2, x1 - 0.2), clampf(cz + r.randfn() * 0.4, -back + 0.3, 2.4), r.randf_range(0.7, 1.1) * (0.32 if cz > 0 and k.begins_with("drops") else 1.0))
	for n in A: _multi(n, A[n])

func _multi(n: String, tr: Array):
	# in 14-m-Abschnitte teilen, damit außerhalb des Bilds nichts gezeichnet wird
	var ch := {}
	for t in tr:
		var k := int(floor(t.origin.x / 14.0))
		if not ch.has(k): ch[k] = []
		ch[k].append(t)
	for k in ch:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Mat.mesh(n); mm.instance_count = ch[k].size()
		for i in ch[k].size(): mm.set_instance_transform(i, ch[k][i])
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if n in ["grass_tuft", "seegras", "streusel"] else GeometryInstance3D.SHADOW_CASTING_SETTING_ON; mi.visibility_range_end = 75.0; _add(mi)
