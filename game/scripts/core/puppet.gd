class_name Puppet extends Node3D
## 2D-Gliederpuppe in der 3D-Welt. Alle Animationen sind Posen (Winkel), die weich ineinander überblendet werden.
## Gelenkwinkel in Grad; + = nach vorn (Blickrichtung rechts).
const KEYS := ["torso", "head", "uaF", "laF", "uaB", "laB", "thF", "shF", "thB", "shB", "rot", "y", "sx", "sy", "prop"]
var hero := 0
var state := "idle": set = _set_state
var speed := 1.0       ## Bewegungsfaktor fuer Schrittfrequenz
var facing := 1.0
var joint := {}
var parts := {}
var info := {}
var heads: Array[MeshInstance3D] = []
var cur := {}
var t := 0.0
var once := ""
var once_t := 0.0
var once_len := 0.0
var face_override := -1
var blink := 2.0
var face := 0
var face_t := 9.0
var _tex: Texture2D
var _mat: ShaderMaterial
var step_cb := Callable()
var _phase := 0.0
var tilt := 0.0        ## Neigung beim Schwimmen (Grad)

func _set_state(s): if s != state: state = s; t = 0.0

func setup(h: int):
	hero = h; info = JSON.parse_string(FileAccess.get_file_as_string("res://art/sprites/hero%d.json" % h)); _tex = load("res://art/sprites/hero%d.png" % h); _mat = Mat.make("sprite", {"tex": _tex, "eigen": 0.42 if Welt.cur == "weltall" else 0.22})
	var J: Dictionary = info.joints
	var root := _j("root", self, Vector3(0, J.hip[1], 0)); var torso := _j("torso", root, Vector3.ZERO)
	_part("larm", _j("laB", _j("uaB", torso, _v(J.shoulderB, -0.05)), _v(J.elbow, -0.005))); _part("uarm", joint.uaB, 0.002)
	_part("shin", _j("shB", _j("thB", root, _v(J.legB, -0.035)), _v(J.knee, -0.004))); _part("thigh", joint.thB, 0.002)
	if h == 0: _part("prop", _j("prop", torso, _v(J.prop, -0.06)))
	_part("shin", _j("shF", _j("thF", root, _v(J.legF, -0.012)), _v(J.knee, -0.004))); _part("thigh", joint.thF, 0.002)
	_part("torso", torso)
	var hd := _j("head", torso, _v(J.neck, 0.025))
	for i in 5: heads.append(_part("head%d" % i, hd)); heads[i].visible = i == 0
	_j("laF", _j("uaF", torso, _v(J.shoulderF, 0.05)), _v(J.elbow, 0.004))
	if h == 1: _part("prop", _j("prop", joint.laF, _v(J.prop, -0.012)))
	_part("larm", joint.laF, 0.0); _part("uarm", joint.uaF, 0.008)
	for k in KEYS: cur[k] = 0.0
	cur.sx = 1.0; cur.sy = 1.0; dress()

func _v(a: Array, z: float) -> Vector3: return Vector3(a[0], a[1], z)
func _j(n: String, p: Node3D, o: Vector3) -> Node3D: var j := Node3D.new(); j.name = n; j.position = o; p.add_child(j); joint[n] = j; return j
func _part(n: String, p: Node3D, z := 0.0) -> MeshInstance3D:
	var d: Dictionary = info.parts[n]; var r: Array = d.r; var S: float = info.scale; var q := QuadMesh.new(); q.size = Vector2(r[2], r[3]) * S; var m := MeshInstance3D.new(); m.mesh = q; m.material_override = _mat
	m.position = Vector3((r[2] * 0.5 - d.p[0]) * S, (d.p[1] - r[3] * 0.5) * S, z); m.set_instance_shader_parameter("region", Vector4(r[0] / info.size[0], r[1] / info.size[1], r[2] / info.size[0], r[3] / info.size[1])); m.set_meta("part", n); p.add_child(m)
	if not parts.has(n): parts[n] = []
	parts[n].append(m); return m

## Kostüm anwenden: Kleidung umfärben, Kopf mit Kopfbedeckung wechseln
func dress(id := ""):
	var c: Dictionary = Game.COSTUMES[id] if id != "" else Game.costume_of(hero); var base: Array = info.recolor
	for n in info.cloth: for m in parts[n]: m.set_instance_shader_parameter("recol", Vector4(base[0], c.hue, 0, base[1] if c.hue != 0.0 else 0.0)); m.set_instance_shader_parameter("satval", Vector2(c.get("sat", 1.0), c.get("val", 1.0)))
	_koepfe(id if id != "" else Game.data.wear[hero])

## Gemalte Kostümköpfe (Kopfbedeckung gehört fest zum Kopf, alle fünf Gesichtsausdrücke), sonst die Originalköpfe
static var _kopf := {}
func _koepfe(id: String):
	if _kopf.is_empty(): _kopf = JSON.parse_string(FileAccess.get_file_as_string("res://art/sprites/kopf.json"))
	var S: float = info.scale
	for i in 5:
		var m := heads[i] as MeshInstance3D; var q := QuadMesh.new(); var z := m.position.z; m.mesh = q
		if _kopf.has(id):
			var k: Dictionary = _kopf[id]; var s: float = S / k.k; q.size = Vector2(k.w, k.h) * s; m.position = Vector3((k.w * 0.5 - k.p[0]) * s, (k.p[1] - k.h * 0.5) * s, z)
			m.set_instance_shader_parameter("region", Vector4((i % 3) / 3.0, (i / 3) / 2.0, 1 / 3.0, 0.5)); m.material_override = Mat.make("sprite", {"tex": load("res://art/sprites/kopf_%s.png" % id), "eigen": _mat.get_shader_parameter("eigen")})
		else:
			var d: Dictionary = info.parts["head%d" % i]; var r: Array = d.r; q.size = Vector2(r[2], r[3]) * S; m.position = Vector3((r[2] * 0.5 - d.p[0]) * S, (d.p[1] - r[3] * 0.5) * S, z)
			m.set_instance_shader_parameter("region", Vector4(r[0] / info.size[0], r[1] / info.size[1], r[2] / info.size[0], r[3] / info.size[1])); m.material_override = _mat

func play(n: String, dur := 0.4): once = n; once_t = 0.0; once_len = dur
func flash(c: Color, a := 0.7):
	for k in parts: for m in parts[k]: m.set_instance_shader_parameter("flash", Color(c, a))
	create_tween().tween_callback(func(): for k in parts: for m in parts[k]: m.set_instance_shader_parameter("flash", Color(1, 1, 1, 0))).set_delay(0.12)

func _process(d):
	t += d; var s := state
	if once != "": once_t += d; s = once
	if once != "" and once_t >= once_len: once = ""; s = state
	var p := pose(s); var k := 1.0 - exp(-d * (22.0 if s in ["punch", "land", "hurt", "jump"] else 13.0))
	for q in KEYS: cur[q] = lerpf(cur[q], p.get(q, 1.0 if q in ["sx", "sy"] else 0.0), k)
	for q in ["torso", "head", "uaF", "laF", "uaB", "laB", "thF", "shF", "thB", "shB", "prop"]: if joint.has(q): joint[q].rotation_degrees.z = cur[q]
	# Idas Stab bleibt aufrecht in der Hand, egal wie der Arm steht ("prop" = Neigung)
	if hero == 1: joint.prop.rotation_degrees.z = cur.prop - cur.torso - cur.uaF - cur.laF
	var J: Array = info.joints.hip; joint.root.position.y = J[1] + cur.y; joint.root.rotation_degrees.z = cur.rot
	var fx := move_toward(scale.x / maxf(absf(cur.sx), 0.01) if scale.x != 0 else facing, facing, d * 11.0); if absf(fx) < 0.08: fx = 0.08 * signf(facing)
	scale = Vector3(fx * cur.sx, cur.sy, 1)
	var f: int = p.get("face", 0); blink -= d
	if face_override >= 0: f = face_override
	# Gesicht ruhig halten: nur echte Gefühle wechseln es, und jedes bleibt kurz stehen (kein Flackern)
	face_t += d
	if f != face and (face_t > 0.45 or f == 2): face = f; face_t = 0.0
	f = face
	if f == 0 and blink < 0.0: f = 4      # Blinzeln: nur die Augen, der Mund bleibt still
	if blink < -0.12: blink = randf_range(2.6, 6.0)
	for i in 5: heads[i].visible = i == f

func pose(s: String) -> Dictionary:
	var a := sin(t * 2.2); var P := {}
	match s:
		"idle": P = {"prop": 9, "torso": a * 1.2, "head": -a * 1.8, "uaF": 8 + a * 3, "laF": 14, "uaB": -10 - a * 3, "laB": 10, "thF": 5, "shF": -4, "thB": -7, "shB": -2, "y": a * 0.006, "sy": 1.0 + a * 0.008}
		"walk", "run":
			var run := s == "run"; _phase += get_process_delta_time() * (13.0 if run else 9.0) * clampf(speed, 0.6, 1.3); var f := _phase; var A := 46.0 if run else 27.0; var c := sin(f); var c2 := cos(f)
			P = {"prop": -16, "torso": -11.0 if run else -4.0, "head": 7.0 if run else 3.0, "thF": c * A + 6, "shF": -maxf(0.0, -c2) * (82.0 if run else 45.0) - 6, "thB": -c * A + 6, "shB": -maxf(0.0, c2) * (82.0 if run else 45.0) - 6, "uaF": -c * A * 0.95, "laF": 62.0 if run else 26.0, "uaB": c * A * 0.95, "laB": 62.0 if run else 26.0, "y": absf(c2) * (0.075 if run else 0.035) - 0.02}
			var st := int(floor(f / PI)); if st != get_meta("st", st) and step_cb.is_valid(): step_cb.call()
			set_meta("st", st)
		"jump": P = {"torso": -6, "head": 10, "uaF": -48, "laF": 35, "uaB": 148, "laB": 12, "thF": 48, "shF": -70, "thB": -18, "shB": -25, "sx": 0.93, "sy": 1.08}
		"double": var k := clampf(t / 0.42, 0, 1); P = {"torso": -30, "head": -10, "uaF": 80, "laF": 80, "uaB": 70, "laB": 80, "thF": 95, "shF": -110, "thB": 80, "shB": -110, "y": 0.1}; joint.root.rotation_degrees.z = -360.0 * k; cur.rot = -360.0 * k if k < 1 else 0.0; P.rot = cur.rot
		"fall": P = {"torso": -4, "head": -8, "uaF": -92 + a * 6, "laF": 14, "uaB": 112 - a * 6, "laB": 16, "thF": 26, "shF": -34, "thB": -10, "shB": -30, "sx": 0.97, "sy": 1.03}
		"glide": var g := sin(t * 14.0); P = {"torso": -14, "head": 6, "uaF": -98 + g * 8, "laF": 4, "uaB": 100 + g * 8, "laB": 5, "thF": 14 + g * 5, "shF": -30, "thB": -12 - g * 5, "shB": -30}
		"swim": var c := sin(t * 7.0 * speed); P = {"rot": -66 + tilt, "torso": -4, "head": 34, "uaF": 128 + c * 42, "laF": 26 - c * 18, "uaB": 118 - c * 42, "laB": 26 + c * 18, "thF": 8 + sin(t * 13) * 26, "shF": -18 - cos(t * 13) * 14, "thB": 4 - sin(t * 13) * 26, "shB": -18 + cos(t * 13) * 14, "y": sin(t * 3) * 0.03, "prop": 30}
		"float": var c := sin(t * 3.2); P = {"torso": -8 + c * 3, "head": 6 - c * 3, "uaF": 62 + c * 24, "laF": 24, "uaB": -46 - c * 24, "laB": 30, "thF": 22 + sin(t * 5) * 22, "shF": -40, "thB": -4 - sin(t * 5) * 22, "shB": -36, "y": c * 0.06, "prop": 8}
		"ride": var c := sin(t * 11.0 * speed); P = {"torso": -10 + c * 3, "head": 8 - c * 3, "uaF": 66 + c * 5, "laF": 24, "uaB": 58 + c * 5, "laB": 26, "thF": 74, "shF": -76, "thB": 66, "shB": -70, "y": absf(c) * 0.05, "prop": 10}
		"land": P = {"torso": -16, "head": 6, "uaF": 40, "laF": 30, "uaB": -45, "laB": 25, "thF": 46, "shF": -72, "thB": 12, "shB": -62, "y": -0.13, "sx": 1.12, "sy": 0.86}
		"climb": var c := sin(t * 9.0 * speed); P = {"torso": -5, "head": 12, "uaF": 140 + c * 28, "laF": 40 - c * 22, "uaB": 140 - c * 28, "laB": 40 + c * 22, "thF": 48 + c * 26, "shF": -78, "thB": 48 - c * 26, "shB": -78}
		"push": var c := sin(t * 7.0) * signf(speed); P = {"torso": -24, "head": 14, "uaF": 84, "laF": 14, "uaB": 78, "laB": 18, "thF": 24 + c * 26, "shF": -34, "thB": -14 - c * 26, "shB": -20, "y": -0.05}
		"pull": var c := sin(t * 7.0); P = {"torso": 17, "head": -8, "uaF": 78, "laF": 4, "uaB": 72, "laB": 6, "thF": 30 + c * 22, "shF": -22, "thB": -4 - c * 22, "shB": -40, "y": -0.05}
		"interact": P = {"torso": -10, "head": 4, "uaF": 82 + sin(t * 16) * 9, "laF": 16, "uaB": 20, "laB": 40, "thF": 10, "shF": -10, "thB": -10}
		"crank": var c := t * 8.0; P = {"torso": -12 + sin(c) * 7, "head": 6, "uaF": 78 + sin(c) * 28, "laF": 20 + cos(c) * 26, "uaB": 72 + sin(c) * 28, "laB": 24 + cos(c) * 26, "thF": 16, "shF": -14, "thB": -16, "shB": -6}
		"cheer", "win": var c := absf(sin(t * 7.0)); P = {"torso": sin(t * 7) * 5, "head": -6, "uaF": -152 + sin(t * 14) * 12, "laF": -8, "uaB": 156 - sin(t * 14) * 12, "laB": 8, "thF": 8 + c * 26, "shF": -c * 46, "thB": -8 + c * 8, "shB": -c * 40, "y": c * (0.26 if s == "cheer" else 0.18), "face": 1, "sy": 0.96 + c * 0.07}
		"shock": P = {"torso": 14, "head": 10, "uaF": -70 + sin(t * 40) * 4, "laF": 60, "uaB": 105 + sin(t * 40) * 4, "laB": 50, "thF": 14, "shF": -20, "thB": -16, "shB": -4, "y": 0.03, "sy": 1.07, "sx": 0.94, "face": 2}
		"laugh": var c := sin(t * 18); P = {"torso": 8 + c * 5, "head": 14 + c * 5, "uaF": 48, "laF": 105, "uaB": 40, "laB": 100, "thF": 8, "thB": -8, "y": absf(c) * 0.025, "face": 1}
		"sad": P = {"torso": -13, "head": -20 + a * 3, "uaF": 4, "laF": 6, "uaB": -2, "laB": 6, "thF": 4, "shF": -6, "thB": -2, "shB": -6, "y": -0.03, "sy": 0.96, "face": 3}
		"ability": var c := sin(t * 20) * 3; P = {"torso": 6, "head": -4, "uaF": 78 + c, "laF": 26, "uaB": 128, "laB": 10, "thF": 18, "shF": -10, "thB": -20, "shB": -6, "y": 0.02, "prop": -22, "face": 0} if hero == 1 else {"torso": -34, "head": 16, "uaF": 48, "laF": 20, "uaB": 42, "laB": 20, "thF": 58, "shF": -86, "thB": 6, "shB": -60, "y": -0.16, "sx": 1.1, "sy": 0.9}
		"channel": P = {"torso": 4 + a * 2, "head": 6, "uaF": 74 + sin(t * 6) * 6, "laF": 24, "uaB": 118 - sin(t * 6) * 8, "laB": 12, "thF": 14, "shF": -8, "thB": -16, "shB": -4, "y": 0.02 + a * 0.02, "prop": -16}
		"punch": var k := clampf(once_t / maxf(once_len, 0.01), 0, 1); var w := smoothstep(0.0, 0.25, k) * (1.0 - smoothstep(0.6, 1.0, k)); P = {"torso": lerpf(10, -20, w), "head": 6, "uaF": lerpf(-50, 96, w), "laF": lerpf(90, 0, w), "uaB": lerpf(60, -40, w), "laB": 70, "thF": 34 * w, "shF": -30 * w, "thB": -26, "shB": -8, "sx": 1.0 + 0.08 * w} if hero == 0 else {"torso": -8, "head": 2, "uaF": lerpf(30, 84, w), "laF": 8, "uaB": -30, "laB": 30, "thF": 18, "shF": -10, "thB": -18, "prop": lerpf(25, -62, w)}
		"hurt": P = {"torso": 26, "head": 18, "uaF": -80, "laF": 30, "uaB": 100, "laB": 30, "thF": 36, "shF": -20, "thB": -8, "shB": -40, "rot": 10, "face": 2}
		"talk": P = {"torso": a * 2, "head": sin(t * 5) * 4, "uaF": 50 + sin(t * 4) * 18, "laF": 50 + sin(t * 5.3) * 16, "uaB": 6, "laB": 30, "thF": 5, "thB": -7}
		"bubble": P = {"torso": -20 + a * 4, "head": 8, "uaF": 60, "laF": 90, "uaB": 50, "laB": 90, "thF": 88, "shF": -100, "thB": 76, "shB": -100, "rot": a * 14, "face": 3 if t < 1.5 else 0}
	return P
