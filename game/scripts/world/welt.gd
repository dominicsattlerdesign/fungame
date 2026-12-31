class_name Welt
## Aussehen der sechs Welten: Bodentexturen, Bewuchs, Hintergrund, Wasserfarben. Das Level setzt beim Laden Welt.use("meer") usw.
static var cur := "wald"
const T := {
 "wald": {"schnee": 1.0, "dach": "laubdach", "dach_d": 1.5, "top": "grass", "side": "rock", "path": "dirt", "side_n": "rock_n", "path_n": "dirt_n", "ga": Vector3(0.78, 0.95, 0.72), "gb": Vector3(1.22, 1.1, 0.8), "rock_tint": Color.WHITE, "caus": 0.0, "bright": 1.0,
  "tuft": "grass_tuft", "fern": "fern", "flowers": ["flower_yellow", "flower_pink", "flower_blue"], "tuft_n": 1.0,
  "trees": ["tree_oak_a", "tree_oak_b", "tree_blossom", "tree_fir", "tree_teal"], "alt": "mush_violet", "small": ["bush_a", "bush_b", "bush_c", "fern", "rock_c", "mush_red", "stump", "mush_glow", "rock_a"],
  "species": ["tree_oak_a", "tree_oak_b", "tree_fir", "tree_blossom"], "bank": ["bush_a", "bush_b", "fern", "rock_a", "rock_b", "flower_yellow", "flower_pink", "fern", "bush_c"], "reed": "reed", "reed_rock": "rock_c", "lily": "lily",
  "ridge_a": Color(0.42, 0.62, 0.74), "ridge_b": Color(0.60, 0.76, 0.86), "ridge_low": Color(0.78, 0.90, 0.92), "shallow": Color(0.18, 0.78, 0.74), "deep": Color(0.02, 0.22, 0.42), "water": "water", "step": "step"},
 "meer": {"schnee": 0.0, "dach": "", "dach_d": 1.0, "top": "sand", "side": "riff", "path": "sand", "side_n": "riff_n", "path_n": "sand_n", "ga": Vector3(0.95, 0.92, 0.9), "gb": Vector3(1.12, 1.08, 1.0), "rock_tint": Color(0.95, 0.95, 1.05), "caus": 0.5,
  "tuft": "seegras", "fern": "kelp_rot", "flowers": ["anemone_a", "anemone_b", "anemone_c"], "tuft_n": 0.3,
  "trees": ["korall_rot", "korall_violett", "korall_gelb", "kelp", "korall_rohr"], "alt": "kelp", "small": ["korall_klein", "korall_hirn", "korall_rohr", "seestern", "muschel", "rock_a", "anemone_a", "kelp_rot"],
  "species": ["kelp", "korall_violett", "korall_rot", "kelp", "korall_gelb"], "bank": ["korall_klein", "korall_hirn", "seegras", "rock_a", "rock_b", "anemone_b", "anemone_c", "kelp_rot", "korall_rohr"], "reed": "seegras", "reed_rock": "korall_hirn", "lily": "seestern",
  "ridge_a": Color(0.10, 0.36, 0.56), "ridge_b": Color(0.12, 0.44, 0.64), "ridge_low": Color(0.10, 0.40, 0.60), "shallow": Color(0.12, 0.75, 0.85), "deep": Color(0.02, 0.28, 0.55), "water": ""},
 "dino": {"schnee": 0.0, "dach": "laubdach", "dach_d": 1.9, "top": "grass", "side": "rock_dino", "path": "dirt", "side_n": "rock_dino_n", "path_n": "dirt_n", "ga": Vector3(0.95, 0.85, 0.68), "gb": Vector3(1.3, 1.08, 0.75), "rock_tint": Color(1.1, 1.0, 0.95), "caus": 0.0,
  "tuft": "grass_tuft", "fern": "cycad", "flowers": ["flower_yellow", "fern", "flower_pink"], "tuft_n": 0.8,
  "trees": ["palme", "palme", "cycad", "riesenfarn", "tree_teal"], "alt": "riesenfarn", "small": ["cycad", "blattpflanze", "fern", "riesenfarn", "knochen", "rock_a", "dino_ei", "bush_a", "lavafels"],
  "species": ["palme", "riesenfarn", "cycad", "palme", "tree_oak_b"], "bank": ["cycad", "fern", "blattpflanze", "riesenfarn", "rock_a", "rock_b", "lavafels", "fern", "bush_a", "cycad"], "reed": "lavafels", "reed_rock": "lavafels", "lily": "",
  "ridge_a": Color(0.52, 0.42, 0.48), "ridge_b": Color(0.72, 0.56, 0.56), "ridge_low": Color(1.0, 0.76, 0.58), "shallow": Color(1.0, 0.55, 0.12), "deep": Color(0.85, 0.12, 0.02), "water": "lava"},
 "wolken": {"schnee": 1.0, "dach": "wolke", "dach_d": 7.0, "top": "pflaster", "side": "rock_wolken", "path": "pflaster", "side_n": "rock_wolken_n", "path_n": "pflaster_n", "ga": Vector3(0.98, 0.98, 1.0), "gb": Vector3(1.05, 1.02, 0.98), "rock_tint": Color(1.0, 1.02, 1.12), "caus": 0.0,
  "tuft": "grass_tuft", "fern": "bush_c", "flowers": ["flower_blue", "flower_pink", "flower_yellow"], "tuft_n": 0.0,
  "trees": ["turm_blau", "turm_rosa", "tree_blossom", "windrad", "ballon"], "alt": "turm_blau", "small": ["bush_c", "bush_b", "zahnrad_klein", "bush_c", "crystal_gold", "zahnrad_kupfer"],
  "species": [], "bank": [], "reed": "", "reed_rock": "", "lily": "",
  "ridge_a": Color(0.70, 0.80, 1.0), "ridge_b": Color(0.82, 0.88, 1.0), "ridge_low": Color(1.0, 0.95, 0.96), "shallow": Color(0.8, 0.9, 1.0), "deep": Color(0.6, 0.75, 1.0), "water": "wolkenmeer"},
 "zucker": {"schnee": 1.0, "dach": "wolke", "dach_d": 8.0, "top": "guss", "side": "kuchen", "path": "keks", "side_n": "keks_n", "path_n": "keks_n", "ga": Vector3(0.96, 0.96, 0.96), "gb": Vector3(1.06, 1.02, 1.04), "rock_tint": Color(1.25, 1.2, 1.15), "caus": 0.0,
  "tuft": "streusel", "fern": "drops_gruen", "flowers": ["drops_rot", "drops_gelb", "flower_pink"], "tuft_n": 0.12,
  "trees": ["lolli_rot", "lolli_blau", "lolli_gruen", "zuckerstange", "eistuete"], "alt": "eistuete", "small": ["drops_rot", "drops_gelb", "drops_gruen", "donut", "bush_c", "drops_rot"],
  "species": ["lolli_rot", "lolli_blau", "eistuete", "zuckerstange", "lolli_gruen", "tree_blossom"], "bank": ["drops_rot", "drops_gelb", "drops_gruen", "donut", "bush_c", "lolli_gruen", "streusel", "drops_gelb", "bush_c"], "reed": "zuckerstange", "reed_rock": "drops_gelb", "lily": "donut",
  "ridge_a": Color(0.86, 0.60, 0.80), "ridge_b": Color(0.96, 0.76, 0.86), "ridge_low": Color(1.0, 0.92, 0.88), "shallow": Color(0.98, 0.72, 0.80), "deep": Color(0.62, 0.30, 0.22), "water": "water"},
 "weltall": {"schnee": 0.0, "dach": "", "dach_d": 1.0, "top": "mond", "side": "mond", "path": "panel", "side_n": "mond_n", "path_n": "panel_n", "ga": Vector3(0.92, 0.9, 1.0), "gb": Vector3(1.12, 1.08, 1.1), "rock_tint": Color(0.8, 0.72, 1.05), "caus": 0.0,
  "tuft": "grass_tuft", "fern": "mondfels", "flowers": ["mush_glow", "flower_glow", "crystal_blue"], "tuft_n": 0.0,
  "trees": ["kuppel", "crystal_pink", "schuessel", "crystal_blue", "lampe"], "alt": "rakete", "small": ["mondfels", "krater", "crystal_blue", "mondfels", "crystal_pink", "mush_glow"],
  "species": ["mondfels", "crystal_pink", "mondfels", "crystal_blue", "kuppel"], "bank": ["mondfels", "krater", "mondfels", "crystal_blue", "krater"], "reed": "", "reed_rock": "", "lily": "",
  "ridge_a": Color(0.30, 0.24, 0.52), "ridge_b": Color(0.24, 0.20, 0.46), "ridge_low": Color(0.42, 0.34, 0.68), "shallow": Color(0.4, 0.3, 0.8), "deep": Color(0.1, 0.05, 0.3), "water": ""}}
static func v(k: String): return T[cur].get(k, T.wald.get(k))
static func use(n: String): cur = n if T.has(n) else "wald"; paint(Ground.terrain_mat())
static func paint(m: ShaderMaterial):
	for a in [["grass_t", "top"], ["rock_t", "side"], ["dirt_t", "path"], ["rock_n", "side_n"], ["dirt_n", "path_n"]]: m.set_shader_parameter(a[0], Mat.tex(v(a[1])))
	m.set_shader_parameter("ga", v("ga")); m.set_shader_parameter("gb", v("gb")); var c: Color = v("rock_tint"); m.set_shader_parameter("rock_mul", Vector3(c.r, c.g, c.b)); m.set_shader_parameter("caus", v("caus")); m.set_shader_parameter("flat_top", 0.0 if cur in ["wald", "dino"] else 1.0); m.set_shader_parameter("water_y", -100.0)
	# Scans an die Welt anpassen: Moosfelsen werden im Meer, im Dino-Tal und auf dem Mond umgefärbt
	var f: Array = {"meer": [Color(0.75, 0.9, 1.0), 0.7], "dino": [Color(1.15, 0.9, 0.7), 0.35], "wolken": [Color(1.1, 1.1, 1.2), 0.75], "zucker": [Color(1.3, 0.95, 1.1), 0.8], "weltall": [Color(0.9, 0.85, 1.25), 0.9]}.get(cur, [Color.WHITE, 0.0])
	for n in ["scan_rock_moss_set_01", "scan_moon_rock_01"]: var q: ShaderMaterial = Mat.get_mat(n); q.set_shader_parameter("tint", f[0]); q.set_shader_parameter("grau", f[1])
