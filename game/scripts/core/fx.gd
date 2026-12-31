class_name Fx
## Partikeleffekte (GPU). Fx.burst(...) für einmalige, Fx.emitter(...) für dauerhafte Effekte.
static var _mats := {}
static func mat(tex: String, add := true) -> StandardMaterial3D:
	var k := tex + str(add)
	if not _mats.has(k):
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if add else BaseMaterial3D.BLEND_MODE_MIX
		m.albedo_texture = Mat.tex(tex); m.vertex_color_use_as_albedo = true; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_receive_shadows = true; _mats[k] = m
	return _mats[k]
static func curve(a: float, b: float, c: float) -> CurveTexture:
	var cv := Curve.new(); cv.add_point(Vector2(0, a)); cv.add_point(Vector2(0.25, b)); cv.add_point(Vector2(1, c)); var t := CurveTexture.new(); t.curve = cv; return t

static func make(tex: String, col: Color, n: int, life: float, p := {}) -> GPUParticles3D:
	var g := GPUParticles3D.new(); var m := ParticleProcessMaterial.new(); g.amount = maxi(1, n); g.lifetime = life; g.process_material = m
	var q := QuadMesh.new(); var s: float = p.get("size", 0.3); q.size = Vector2(s, s); q.material = mat(tex, p.get("add", true)); g.draw_pass_1 = q; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.direction = p.get("dir", Vector3.UP); m.spread = p.get("spread", 180.0); m.initial_velocity_min = p.get("v0", 1.0); m.initial_velocity_max = p.get("v1", 3.0); m.gravity = p.get("grav", Vector3(0, -3, 0)); m.damping_min = p.get("damp", 0.0); m.damping_max = m.damping_min
	m.scale_min = 0.5; m.scale_max = 1.2; m.scale_curve = curve(p.get("s0", 0.4), 1.0, 0.0); m.angle_min = -180; m.angle_max = 180; m.angular_velocity_min = -p.get("spin", 90.0); m.angular_velocity_max = p.get("spin", 90.0); m.color = col
	if p.has("col2"): var gr := Gradient.new(); gr.set_color(0, col); gr.set_color(1, p.col2); var gt := GradientTexture1D.new(); gt.gradient = gr; m.color = Color.WHITE; m.color_initial_ramp = gt
	if p.has("box"): m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = p.box
	elif p.has("ball"): m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = p.ball
	if p.has("turb"): m.turbulence_enabled = true; m.turbulence_noise_strength = p.turb; m.turbulence_noise_scale = 3.0; m.turbulence_influence_min = 0.05; m.turbulence_influence_max = 0.15
	if p.get("fade", false): var g2 := Gradient.new(); g2.set_color(0, Color(1, 1, 1, 0)); g2.set_color(1, Color(1, 1, 1, 0)); g2.add_point(0.25, Color.WHITE); g2.add_point(0.7, Color.WHITE); var t2 := GradientTexture1D.new(); t2.gradient = g2; m.color_ramp = t2
	return g
static func burst(parent: Node, pos: Vector3, tex: String, col: Color, n := 16, life := 0.7, p := {}):
	if not parent or not parent.is_inside_tree(): return
	var g := make(tex, col, n, life, p); g.one_shot = true; g.explosiveness = p.get("expl", 0.95); g.top_level = true; parent.add_child(g); g.global_position = pos; g.emitting = true
	parent.get_tree().create_timer(life + 0.4, false).timeout.connect(func(): if is_instance_valid(g): g.queue_free())
static func emitter(parent: Node, pos: Vector3, tex: String, col: Color, n: int, life: float, p := {}) -> GPUParticles3D:
	var g := make(tex, col, n, life, p); g.position = pos; g.preprocess = p.get("pre", life); parent.add_child(g); return g
static func sparkle(o: Node, pos: Vector3, c := Color(1, 0.85, 0.4)): burst(o, pos, "p_spark", c, 14, 0.7, {"size": 0.38, "v0": 1.5, "v1": 4.0, "damp": 3.0}); burst(o, pos, "p_ring", c, 1, 0.35, {"size": 1.6, "v0": 0.0, "v1": 0.0, "grav": Vector3.ZERO, "s0": 0.1})
static func poof(o: Node, pos: Vector3, c := Color(1, 1, 1, 0.9)): burst(o, pos, "p_smoke", c, 14, 0.7, {"add": false, "size": 1.0, "v0": 1.0, "v1": 3.0, "damp": 3.0, "grav": Vector3(0, 1, 0)}); burst(o, pos, "p_star", Color(1, 0.85, 0.3), 8, 0.8, {"size": 0.3, "v0": 2.5, "v1": 5.0, "damp": 2.0})
static func dust(o: Node, pos: Vector3, n := 6): burst(o, pos, "p_smoke", Color(0.95, 0.88, 0.75, 0.6), n, 0.5, {"add": false, "size": 0.45, "v0": 0.5, "v1": 1.6, "damp": 2.0, "dir": Vector3.UP, "spread": 80.0, "grav": Vector3(0, 0.5, 0)})
static func splash(o: Node, pos: Vector3): burst(o, pos, "p_glow", Color(0.75, 0.95, 1.0), 34, 0.9, {"size": 0.34, "v0": 3.0, "v1": 7.5, "spread": 32.0, "grav": Vector3(0, -13, 0), "add": false}); burst(o, pos, "p_ring", Color(0.9, 1, 1), 3, 0.7, {"size": 2.6, "v0": 0.1, "v1": 0.5, "grav": Vector3.ZERO, "s0": 0.1}); Snd.sfx("splash")
static func confetti(o: Node, pos: Vector3): for c in ["ff5a7a", "ffd23f", "5ad8ff", "8aff7a", "c07aff"]: burst(o, pos, "p_star", Color(c), 14, 2.0, {"add": false, "size": 0.28, "v0": 4.0, "v1": 9.0, "spread": 50.0, "grav": Vector3(0, -6, 0), "damp": 1.0, "spin": 300.0})
