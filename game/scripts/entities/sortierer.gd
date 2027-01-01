@tool
class_name Sortierer extends Entity
## Sortiermaschine: Dinge kommen aus der Röhre und gehören in den linken oder rechten Korb. Wer auf der einen Seite steht, stößt sie zur anderen.
## Oranger Ring = Theo schlägt, lila Ring = Ida schießt Funken. Falsch ist nicht schlimm: Das Ding kommt später noch einmal.
@export var thema := "fliegen"
@export var flag := "sortiert"
@export var anzahl := 7
const T := {
 "fliegen": ["KANN FLIEGEN", "KANN NICHT FLIEGEN", [["Eule", "eule"], ["Flatterling", "flatter"], ["Flugsaurier", "ptero"], ["Tickvogel", "uhrvogel"]], [["Igel", "igel"], ["Schnecke", "schnecke"], ["Fuchs", "fuchs"], ["Frosch", "frosch"]]],
 "wasser": ["LEBT IM WASSER", "LEBT AN LAND", [["Kugelfisch", "kugelfisch"], ["Qualle", "qualle"], ["Seepferdchen", "seepferd"], ["Seestern", "frage_seestern"], ["Krake", "krake_froh"]], [["Igel", "igel"], ["Schaf", "schaf"], ["Eichhörnchen", "eichhorn"], ["Hamster", "hamster"], ["Fuchs", "fuchs"]]],
 "dino": ["DINOSAURIER", "KEIN DINOSAURIER", [["Raptor", "raptor"], ["Triceratops", "trike"], ["Langhals", "langhals"], ["T-Rex", "trex_froh"]], [["Schaf", "schaf"], ["Frosch", "frosch"], ["Hamster", "hamster"], ["Schnecke", "schnecke"], ["Igel", "igel"]]],
 "tag": ["AM TAG", "IN DER NACHT", [["Sonne", "sym_sonne"], ["Mittagessen", ""], ["Regenbogen", "frage_regenbogen"], ["Schulpause", ""]], [["Sterne", "sym_stern"], ["Mond", "sym_mond"], ["Eule jagt", "eule"], ["Tief schlafen", ""]]],
 "zahn": ["GUT FÜR DIE ZÄHNE", "MACHT KARIES", [["Apfel", "frage_apfel"], ["Zähneputzen", "frage_zahn"], ["Wasser", ""], ["Möhre", ""], ["Nüsse", ""]], [["Bonbon", ""], ["Limonade", ""], ["Törtchen", "muffin"], ["Gummibär", "gummi"], ["Karamell", ""]]],
 "himmel": ["AM HIMMEL", "AUF DER ERDE", [["Mond", "sym_mond"], ["Sonne", "sym_sonne"], ["Saturn", "frage_saturn"], ["Stern", "sym_stern"]], [["Blatt", "sym_blatt"], ["Iglu", "frage_iglu"], ["Klavier", "frage_klavier"], ["Seestern", "frage_seestern"], ["Igel", "igel"]]],
 "zahlen": ["KLEINER ALS 10", "GRÖSSER ALS 10", [["3 + 4", ""], ["5 + 2", ""], ["10 − 3", ""], ["4 + 4", ""], ["9", ""]], [["6 + 6", ""], ["10 + 5", ""], ["9 + 4", ""], ["20 − 5", ""], ["12", ""]]],
 "buchstaben": ["BEGINNT MIT S", "BEGINNT MIT M", [["Schaf", "schaf"], ["Sonne", "sym_sonne"], ["Schnecke", "schnecke"], ["Seestern", "frage_seestern"]], [["Mond", "sym_mond"], ["Maus", "mondmaus"], ["Muffin", "muffin"], ["Münze", "ui_muenze"]]]}
const KORB := 6.6
var n := 0
var ding: Node3D
var d := []              ## [Name, Bild, Korb 0/1, Held 0/1]
var reihe: Array = []
var phase := "aus"       ## aus | kommt | liegt | fliegt | zu
var t := 0.0
var ziel := 0
var hit_r := 1.15
var mid := 1.45
var lampen: Array = []
var kette := 0
func build():
	for i in 2:
		var s := -1.0 if i == 0 else 1.0; var k := Node3D.new(); k.position = Vector3(s * KORB, 0, -2.0); add_child(k)
		for q in [[Vector3(3.0, 1.0, 0.18), Vector3(0, 0.5, 0.9)], [Vector3(3.0, 1.5, 0.18), Vector3(0, 0.75, -0.9)], [Vector3(0.18, 1.2, 1.8), Vector3(-1.5, 0.6, 0)], [Vector3(0.18, 1.2, 1.8), Vector3(1.5, 0.6, 0)]]: var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[0]; m.mesh = b; m.material_override = Mat.get_mat("wood"); m.position = q[1]; k.add_child(m)
		var br := MeshInstance3D.new(); var bb := BoxMesh.new(); bb.size = Vector3(4.3, 1.5, 0.2); br.mesh = bb; br.material_override = Mat.get_mat("wood"); br.position = Vector3(s * KORB, 3.35, -2.95); add_child(br); for px in [-1.5, 1.5]: var pf := MeshInstance3D.new(); var pb := BoxMesh.new(); pb.size = Vector3(0.2, 3.0, 0.2); pf.mesh = pb; pf.material_override = br.material_override; pf.position = Vector3(s * KORB + px, 1.5, -3.1); add_child(pf)
		_text(self, T[thema][i], 104, Vector3(s * KORB, 3.35, -2.8), Color("3a1c0c"), Color("fff3d0"), 680)
	Mat.inst("emitter", self, Vector3(0, 0, -0.1), 0.8); Mat.inst("arch", self, Vector3(0, 0, -2.6), 1.2); var r := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 1.25; c.bottom_radius = 0.95; c.height = 2.6; r.mesh = c; r.material_override = Mat.get_mat("wood"); r.position = Vector3(0, 7.6, -0.3); add_child(r)
	for i in anzahl: var l := Mat.inst("orb", self, Vector3((i - (anzahl - 1) / 2.0) * 0.75, 5.7, -1.0), 0.42); l.set_instance_shader_parameter("icol", Color(0.25, 0.22, 0.35)); lampen.append(l)
func start():
	add_to_group("smash"); add_to_group("hittable")
	if lvl.flag(flag): phase = "zu"; n = anzahl; for l in lampen: l.set_instance_shader_parameter("icol", Color("8aff7a")); return
	for i in 2: for a in T[thema][2 + i]: reihe.append([a[0], a[1], i, 0])
	reihe.shuffle(); for i in reihe.size(): reihe[i][3] = i % 2
func on_respawn(): if phase == "fliegt": phase = "kommt"; t = 0
func _neu():
	d = reihe.pop_front(); reihe.append(d); phase = "kommt"; t = 0; if ding: ding.queue_free()
	ding = Node3D.new(); add_child(ding); ding.position = Vector3(0, 7, 0.2); var c: Color = [Color("ff7a14"), Color("8a55ff")][d[3]]
	var k := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 1.05; sm.height = 2.1; k.mesh = sm; k.material_override = Mat.get_mat("bubble"); k.set_instance_shader_parameter("icol", c); ding.add_child(k)
	if d[1] != "": var s := Sprite3D.new(); s.texture = load("res://art/sprites/%s.png" % d[1]); s.shaded = false; s.position = Vector3(0, -0.1, 0.1); s.pixel_size = 1.5 / maxf(s.texture.get_width(), s.texture.get_height()); s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED; s.render_priority = 2; ding.add_child(s)
	var ring := MeshInstance3D.new(); var to := TorusMesh.new(); to.inner_radius = 1.02; to.outer_radius = 1.22; ring.mesh = to; ring.rotation.x = PI / 2; var rm := StandardMaterial3D.new(); rm.albedo_color = c; rm.emission_enabled = true; rm.emission = c; rm.emission_energy_multiplier = 0.9; ring.material_override = rm; ding.add_child(ring)
	_text(ding, d[0], 150 if d[1] == "" else 120, Vector3(0, 0.0 if d[1] == "" else 2.25, 1.25), Color.WHITE, Color("2a1f4a"), 400 if d[1] == "" else 0); _text(ding, "für " + ["Theo", "Ida"][d[3]], 92, Vector3(0, 1.62, 1.25), c.lightened(0.35), Color("2a1f4a"))
func _text(wo: Node3D, t_: String, gr: int, pos: Vector3, f: Color, rand: Color, br := 0):
	var l := Label3D.new(); l.text = t_; l.font = load("res://art/fonts/Fredoka-Bold.ttf"); l.font_size = gr; l.pixel_size = 0.0058; l.outline_size = 36; l.modulate = f; l.outline_modulate = rand; l.position = pos; l.render_priority = 6; l.outline_render_priority = 5; l.line_spacing = -22
	if br > 0: l.width = br; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wo.add_child(l)
func _physics_process(dt):
	if ed() or phase == "zu": return
	t += dt
	match phase:
		"aus": if lvl.players.any(func(p): return p.alive() and absf(p.global_position.x - global_position.x) < 11.0 and absf(p.global_position.y - global_position.y) < 8.0) and t > 0.5: _neu()
		"kommt":
			ding.position.y = lerpf(7.0, mid, minf(1.0, ease(t / 0.9, 2.0))); if t > 0.9: phase = "liegt"; Snd.sfx("bubble", -6)
		"liegt": ding.position.y = mid + sin(t * 2.5) * 0.1
		"fliegt":
			var k := t / 0.75; ding.position = Vector3(ziel * KORB * k, mid + sin(k * PI) * 3.4 - 0.5 * k, lerpf(0.2, -2.0, k)); ding.rotation.z -= ziel * dt * 5; if k >= 1.0: _da()
func _da():
	var ok: bool = (ziel > 0) == (d[2] == 1); var wo := global_position + Vector3(ziel * KORB, 1.2, 0); ding.queue_free(); ding = null; t = 0; phase = "aus"
	if ok:
		n += 1; kette += 1; reihe.erase(d); reihe.push_back(d); lampen[n - 1].set_instance_shader_parameter("icol", Color("8aff7a")); lampen[n - 1].set_instance_shader_parameter("energy", 2.0); Snd.sfx("success"); Fx.sparkle(lvl, wo); Game.add_coin(1); lvl.stats.coins += 1
		if n >= anzahl: phase = "zu"; lvl.set_flag(flag, true, true); Snd.sfx("cheer"); Fx.confetti(self, global_position + Vector3(0, 4, 0)); lvl.hud.hint("Alles richtig sortiert! Das Tor ist offen.", 4.0); for p in lvl.players: p.pup.play("cheer", 1.4)
	else: kette = 0; reihe.erase(d); reihe.insert(mini(2, reihe.size()), d); Snd.sfx("wrong"); Fx.poof(lvl, wo); lvl.hud.hint("Hoppla! „%s“ gehört in den anderen Korb. Kommt gleich noch mal!" % d[0], 3.5)
func _stoss(p: Player, h: int):
	if phase != "liegt": return
	if d[3] != h: Snd.sfx("bubble", -4); lvl.hud.hint("Dieses Ding ist für %s! Achtet auf den Namen." % ["Theo", "Ida"][d[3]], 2.0); return
	ziel = 1 if p.global_position.x < global_position.x else -1; phase = "fliegt"; t = 0; Snd.sfx("punch" if h == 0 else "magic"); Snd.sfx("whoosh")
func smash(p): _stoss(p, p.hero)
func spark(p): _stoss(p, 1)
