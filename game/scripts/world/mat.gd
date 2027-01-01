class_name Mat
## Zentrale Material- und Modellbibliothek. Materialnamen aus Blender werden auf Shader abgebildet.
static var _m := {}
static var _mesh := {}
const TEX := "res://art/textures/"

static func tex(n: String) -> Texture2D: return load(TEX + n + ".png")
static func shader(n: String) -> Shader: return load("res://shaders/" + n + ".gdshader")

static func make(sh: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = shader(sh)
	for k in p: m.set_shader_parameter(k, p[k])
	return m

static func _std(t: String, p := {}) -> ShaderMaterial:
	var d := {"moss_t": tex("grass")}
	if t != "": d.tex = tex(t)
	if t != "" and ResourceLoader.exists(TEX + t + "_n.png"): d.ntex = tex(t + "_n")
	else: d.nstr = 0.0
	if t == "": d.tex_amt = 0.0
	d.merge(p, true); return make("model", d)

static func get_mat(n: String) -> Material:
	if _m.has(n): return _m[n]
	var m: Material
	var nz := tex("noise")
	match n:
		"bark": m = _std("bark", {"tscale": 0.45, "moss": 0.35, "nstr": 1.0, "bright": 1.9})
		"rock": m = _std("rock", {"tscale": 0.45, "bright": 1.7})
		"rockmoss": m = _std("rock", {"tscale": 0.3, "moss": 1.0, "bright": 1.7})
		"bricks": m = _std("bricks", {"tscale": 0.42, "moss": 0.35, "bright": 1.9})
		"wood": m = _std("wood", {"tscale": 0.55, "bright": 2.0, "rough": 0.65})
		"dirt": m = _std("dirt", {"tscale": 0.5, "bright": 1.7})
		"metal": m = _std("", {"metal": 0.75, "rough": 0.28, "spec": 0.6, "rim": 0.4})
		"mirror": m = _std("", {"metal": 1.0, "rough": 0.03, "rim": 0.6})
		"plain", "solid_leaf": m = _std("noise", {"sss": 0.35, "tex_amt": 0.18, "tscale": 0.25, "nstr": 0.0, "rough": 0.7, "rim": 0.25})
		"mushcap": m = _std("noise", {"sss": 0.6, "tex_amt": 0.12, "tscale": 0.2, "nstr": 0.0, "rough": 0.3, "spec": 0.55, "rim": 0.35})
		"cloth": m = _std("", {"rough": 0.95, "rim": 0.3})
		"cloudmat": m = _std("noise", {"tex_amt": 0.1, "tscale": 0.4, "nstr": 0.0, "rough": 1.0, "rim": 0.2, "bright": 0.92, "tint": Color(0.86, 0.88, 0.94)})
		"leaves", "leaves_round", "needles", "blossom": m = make("leaves", {"tex": tex(n), "noise_t": nz})
		"grass": m = make("foliage", {"noise_t": nz, "flatn": 0.85})
		"foliage": m = make("foliage", {"noise_t": nz})
		"petal_glow": m = make("foliage", {"noise_t": nz, "glow": 1.6})
		"crystal": m = make("crystal", {"noise_t": nz})
		"stargold": m = make("glow", {"pulse": 0.1, "tint": Color(1.0, 0.85, 0.5)})
		"glow", "glowtint", "window": m = make("glow")
		"portal": m = make("portal", {"noise_t": nz, "disc": false})
		"portal_disc": m = make("portal", {"noise_t": nz})
		"kuchenmat": m = _std("kuchen", {"sss": 0.4, "tscale": 0.55, "bright": 1.55, "nstr": 0.0})
		"panel": m = _std("panel", {"tscale": 0.5, "bright": 1.35, "nstr": 0.6, "metal": 0.25, "rough": 0.45})
		"planet": m = _std("noise", {"tex_amt": 0.15, "tscale": 0.1, "nstr": 0.0, "rough": 1.0, "rim": 0.6})
		"karamell": m = _std("noise", {"sss": 0.7, "tex_amt": 0.25, "tscale": 0.5, "nstr": 0.0, "rough": 0.08, "spec": 0.9, "rim": 0.5, "tint": Color(1.0, 0.8, 0.55)})
		"lava": m = make("lava", {"noise_t": nz, "caus": tex("caustics")})
		"wolkenmeer": m = make("wolkenmeer", {"noise_t": nz})
		"unterseite": m = make("unterseite", {"caus": tex("caustics")})
		"schnitt": m = make("schnitt", {})
		"ranke": m = _std("bark", {"tscale": 0.9, "moss": 0.5, "nstr": 1.0, "bright": 1.5, "tint": Color(0.72, 0.85, 0.5)})
		"schleier": m = make("schleier", {"noise_t": nz})
		"stroemung": m = make("stroemung", {"noise_t": nz})
		"beam": m = make("beam", {"noise_t": nz})
		"bubble": m = make("bubble")
		"flag": m = make("flag")
		"wing": m = make("wing")
		"shaft": m = make("shaft", {"tex": tex("p_shaft"), "noise_t": nz})
		"scan_flower_yellow", "scan_flower_pink", "scan_flower_blue": m = make("scan", {"tex": tex("scan_flower_gazania"), "ntex": tex("scan_flower_gazania_n"), "noise_t": nz, "wind": 1.0, "durch": 0.5, "bright": 1.7, "bluete": {"scan_flower_yellow": Vector3.ZERO, "scan_flower_pink": Vector3(1.0, 0.28, 0.5), "scan_flower_blue": Vector3(0.3, 0.42, 1.1)}[n]})
		"scan_fern_02", "scan_calathea_orbifolia_01": m = make("scan", {"tex": tex(n), "ntex": tex(n + "_n"), "noise_t": nz, "wind": 0.7, "durch": 0.5, "bright": 1.7})
		"scan_rock_moss_set_01", "scan_tree_stump_01", "scan_moon_rock_01": m = make("scan", {"tex": tex(n), "ntex": tex(n + "_n"), "noise_t": nz, "bright": 1.5})
		_: m = _std("")
	_m[n] = m; return m

static func mesh(n: String) -> Mesh:
	if _mesh.has(n): return _mesh[n]
	var sc: Node = load("res://art/models/%s.glb" % n).instantiate()
	var mi: MeshInstance3D = sc if sc is MeshInstance3D else sc.find_children("*", "MeshInstance3D", true, false)[0]
	var ms: Mesh = mi.mesh.duplicate()
	for i in ms.get_surface_count():
		var sm := mi.mesh.surface_get_material(i)
		ms.surface_set_material(i, get_mat(sm.resource_name if sm else ""))
	sc.free(); _mesh[n] = ms; return ms

static func inst(n: String, parent: Node = null, pos := Vector3.ZERO, sc := 1.0, roty := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh(n); mi.position = pos; mi.scale = Vector3.ONE * sc; mi.rotation.y = roty
	if parent: parent.add_child(mi)
	return mi

static func quad(m: Material, size: Vector2, parent: Node = null, pos := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = size; mi.mesh = q; mi.material_override = m; mi.position = pos; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if parent: parent.add_child(mi)
	return mi
