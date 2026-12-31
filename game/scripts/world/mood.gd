@tool
class_name Mood extends Node3D
## Licht- und Wetterstimmung: Himmel, Sonne, Nebel, Farbkorrektur. Übergänge mit blend_to().
const M := {
 "morgen": {"top": "1458e0", "hor": "8fd0ff", "cloud": "fffdf6", "csh": "c4d2ff", "sun": "ffdca8", "e": 1.55, "rot": Vector3(-34, -38, 0), "amb": 0.85, "fog": "ffe6c8", "fd": 0.0020, "stars": 0.0, "cover": 0.62},
 "tag": {"top": "0f55e0", "hor": "7fd0ff", "cloud": "ffffff", "csh": "a9bdec", "sun": "fff0cc", "e": 1.7, "rot": Vector3(-48, -32, 0), "amb": 0.95, "fog": "cdeaf5", "fd": 0.0016, "stars": 0.0, "cover": 0.64},
 "abend": {"top": "2f3fd0", "hor": "ff9a50", "cloud": "ffd9a8", "csh": "f08a78", "sun": "ffb06a", "e": 1.6, "rot": Vector3(-24, -48, 0), "amb": 0.8, "fog": "ffc49a", "fd": 0.0025, "stars": 0.25, "cover": 0.62},
 "strand": {"top": "0f6ae0", "hor": "9fe4ff", "cloud": "ffffff", "csh": "b4ccf4", "sun": "fff2cc", "e": 1.65, "rot": Vector3(-46, -32, 0), "amb": 0.95, "fog": "d4f2fa", "fd": 0.0014, "stars": 0.0, "cover": 0.66},
 "riff": {"top": "2ab4e8", "hor": "1a86c4", "cloud": "7ae8ff", "csh": "3ab0e0", "sun": "c8f8ff", "e": 1.35, "rot": Vector3(-66, -22, 0), "amb": 1.25, "fog": "1c86c0", "fd": 0.021, "stars": 0.0, "cover": 0.6, "sa": 1.0},
 "tiefsee": {"top": "1a4ab0", "hor": "123a8a", "cloud": "4a7ae0", "csh": "2a4aa0", "sun": "a8c8ff", "e": 0.95, "rot": Vector3(-68, -20, 0), "amb": 1.2, "fog": "143c8c", "fd": 0.026, "stars": 0.0, "cover": 0.7, "sa": 1.0},
 "urzeit": {"top": "3a7ae0", "hor": "ffd890", "cloud": "fff0d0", "csh": "f0b890", "sun": "ffe0a0", "e": 1.65, "rot": Vector3(-38, -36, 0), "amb": 0.95, "fog": "ffdca8", "fd": 0.0030, "stars": 0.0, "cover": 0.6},
 "vulkan": {"top": "6a2a5a", "hor": "ff8a4a", "cloud": "ff9a6a", "csh": "8a3a5a", "sun": "ffa870", "e": 1.5, "rot": Vector3(-30, -46, 0), "amb": 0.95, "fog": "e87a58", "fd": 0.0048, "stars": 0.0, "cover": 0.5},
 "himmel": {"top": "2a7af0", "hor": "c0e4ff", "cloud": "ffffff", "csh": "c4d2ff", "sun": "fff0d0", "e": 1.2, "rot": Vector3(-42, -34, 0), "amb": 0.95, "fog": "d8e8ff", "fd": 0.0030, "stars": 0.0, "cover": 0.5},
 "himmelabend": {"top": "3a4ac8", "hor": "ffb8a0", "cloud": "ffe0d8", "csh": "c890d0", "sun": "ffc890", "e": 1.25, "rot": Vector3(-28, -44, 0), "amb": 0.95, "fog": "f0b8c0", "fd": 0.0032, "stars": 0.4, "cover": 0.5},
 "zucker": {"top": "5ab0ff", "hor": "ffd8ee", "cloud": "fff4fa", "csh": "ffc0e0", "sun": "fff0dc", "e": 1.18, "rot": Vector3(-46, -32, 0), "amb": 0.95, "fog": "ffe0f0", "fd": 0.0022, "stars": 0.0, "cover": 0.54},
 "zuckerabend": {"top": "7a4ad8", "hor": "ff9ac0", "cloud": "ffc8e8", "csh": "c070d0", "sun": "ffc8b0", "e": 1.2, "rot": Vector3(-30, -42, 0), "amb": 0.95, "fog": "f4a0d0", "fd": 0.0032, "stars": 0.5, "cover": 0.52},
 "weltall": {"top": "0a0a30", "hor": "4a2a88", "cloud": "8a4ac8", "csh": "3a2a90", "sun": "e4e0ff", "e": 1.45, "rot": Vector3(-44, -34, 0), "amb": 1.15, "fog": "5a4aa8", "fd": 0.0012, "stars": 2.2, "cover": 0.62},
 "nebel": {"top": "120a3a", "hor": "a03a90", "cloud": "ff6ab8", "csh": "5a2a9a", "sun": "ffd8f0", "e": 1.4, "rot": Vector3(-40, -30, 0), "amb": 1.15, "fog": "8a4a9a", "fd": 0.0014, "stars": 2.0, "cover": 0.54},
 "zauber": {"top": "1c1f66", "hor": "7a5cc8", "cloud": "a890e8", "csh": "4a3f98", "sun": "b8b0ff", "e": 1.05, "rot": Vector3(-42, -30, 0), "amb": 0.95, "fog": "6a58b8", "fd": 0.0036, "stars": 1.6, "cover": 0.56},
}
@export var preset := "tag"
@export var volumetric := true
var env := Environment.new(); var sun := DirectionalLight3D.new(); var sky := ShaderMaterial.new(); var we := WorldEnvironment.new(); var fill := DirectionalLight3D.new()
var _tw: Tween

func _ready():
	sky.shader = Mat.shader("sky"); sky.set_shader_parameter("noise_t", Mat.tex("noise")); var s := Sky.new(); s.sky_material = sky; s.radiance_size = Sky.RADIANCE_SIZE_128; s.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY; env.sky = s; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 0.95; env.tonemap_white = 6.0
	env.glow_enabled = true; env.glow_intensity = 0.35; env.glow_bloom = 0.0; env.glow_hdr_threshold = 1.35; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	for i in 7: env.set_glow_level(i, [0.0, 0.6, 1.0, 0.8, 0.5, 0.2, 0.0][i])
	env.ssao_enabled = true; env.ssao_radius = 1.4; env.ssao_intensity = 2.2; env.ssao_power = 1.6
	env.fog_enabled = true; env.fog_sky_affect = 0.12; env.fog_aerial_perspective = 0.12; env.fog_sun_scatter = 0.18
	env.volumetric_fog_enabled = volumetric; env.volumetric_fog_density = 0.0016; env.volumetric_fog_anisotropy = 0.6; env.volumetric_fog_length = 60; env.volumetric_fog_gi_inject = 0.0; env.volumetric_fog_ambient_inject = 0.2
	env.adjustment_enabled = true; env.adjustment_saturation = 1.3; env.adjustment_contrast = 1.12
	we.environment = env; add_child(we)
	sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; sun.directional_shadow_max_distance = 75; sun.directional_shadow_split_1 = 0.18; sun.directional_shadow_split_2 = 0.36; sun.directional_shadow_split_3 = 0.6; sun.light_angular_distance = 0.8; sun.shadow_blur = 1.4; sun.shadow_opacity = 0.9; add_child(sun)
	fill.light_energy = 0.28; fill.light_color = Color("9fc4ff"); fill.rotation_degrees = Vector3(-20, 28, 0); fill.shadow_enabled = false; fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY; add_child(fill)
	apply(M[preset]); if not Engine.is_editor_hint(): Game.quality_changed.connect(_q); _q()

func _q():
	var q: int = Game.settings.quality; env.ssao_enabled = q > 0; env.volumetric_fog_enabled = volumetric and q > 1; env.glow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if q > 0 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS

func apply(d: Dictionary):
	sky.set_shader_parameter("top", Color(d.top)); sky.set_shader_parameter("horizon", Color(d.hor)); sky.set_shader_parameter("ground", Color(d.fog)); sky.set_shader_parameter("cloud", Color(d.cloud)); sky.set_shader_parameter("cloud_sh", Color(d.csh)); sky.set_shader_parameter("stars", d.stars); sky.set_shader_parameter("cover", d.cover)
	sun.light_color = Color(d.sun); sun.light_energy = d.e; sun.rotation_degrees = d.rot; env.ambient_light_energy = d.amb * 0.55; env.ambient_light_sky_contribution = 0.7; env.ambient_light_color = Color(d.fog); env.fog_light_color = Color(d.fog); env.fog_density = d.fd * 0.6; env.fog_sky_affect = d.get("sa", 0.12); env.volumetric_fog_albedo = Color(d.fog)

func blend_to(p: String, t := 3.0):
	if p == preset or not M.has(p): return
	var a: Dictionary = M[preset]; var b: Dictionary = M[p]; preset = p
	if _tw: _tw.kill()
	_tw = create_tween(); _tw.tween_method(func(k: float):
		var d := {}
		for q in a.keys() + (["sa"] if not a.has("sa") else []): d[q] = lerpf(a.get("sa", 0.12), b.get("sa", 0.12), k) if q == "sa" else (Color(a[q]).lerp(Color(b[q]), k)).to_html(false) if a[q] is String else (a[q].lerp(b[q], k) if a[q] is Vector3 else lerpf(a[q], b[q], k))
		apply(d), 0.0, 1.0, t)
