@tool
class_name BossKing extends Entity
## König Grummelpilz. Runde: Angriffe -> Luma zerplatzt seinen Zauberschild -> er ist benommen -> Mika haut auf den Hut. 3 Runden.
@export var arena := 11.0       ## halbe Breite
@export var flag := "koenig"
var s: CreatureSprite
var hit_r := 2.0
var mid := 2.0
var hp := 3
var state := "wait"
var t := 0.0
var shield: MeshInstance3D
var home := Vector3.ZERO
var vy := 0.0
var dir := -1.0
var shots: Array = []
var waves: Array = []
var n_att := 0
var b1: PhysicsBody3D
var b2: PhysicsBody3D
var shield_hp := 2
var warn: MeshInstance3D
func build():
	s = CreatureSprite.new(); add_child(s); s.setup("koenig", 5.0); s.facing = -1; s.scale.x = -1; s.breathe = 0.7
	shield = MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 2.75; sm.height = 5.5; shield.mesh = sm; shield.position = Vector3(0, 2.4, 0.1); shield.material_override = Mat.get_mat("bubble"); shield.set_instance_shader_parameter("icol", Color("c06aff")); add_child(shield)
func start():
	home = global_position; if lvl.flag(flag): visible = false; state = "done"; return
	add_to_group("smash"); add_to_group("hittable")
func on_respawn():
	if state not in ["wait", "done"]: _clear(); state = "wait"; global_position = home; hp = 3; _shield(true); if b1: b1.queue_free(); b2.queue_free(); b1 = null
	if state != "done": lvl.hud.boss(-1)
func _clear():
	for a in shots + waves: if is_instance_valid(a.n): a.n.queue_free()
	shots = []; waves = []
func _shield(on: bool): shield.visible = on; shield_hp = 2; if on: shield.scale = Vector3.ONE * 0.2; create_tween().tween_property(shield, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK)
func _physics_process(d):
	if ed() or state == "done" or lvl.cut: return
	t += d; _shots(d)
	match state:
		"wait": if lvl.players.all(func(p): return p.alive() and p.global_position.x > home.x - arena + 1.0): _intro()
		"idle": if t > (1.5 if not Game.settings.easy else 2.4): _attack()
		"jump":
			vy -= 24 * d; global_position += Vector3(dir * 5.2, vy, 0) * d; global_position.x = clampf(global_position.x, home.x - arena + 3, home.x + arena - 3)
			if global_position.y <= home.y and vy < 0: global_position.y = home.y; _stomp(); _to("idle")
		"dizzy":
			s.lean = sin(t * 5) * 0.13; if t > 7.0: s.lean = 0; _shield(true); Snd.sfx("boss_roar"); lvl.hud.hint("Der Schild ist wieder da! Schnell noch mal, Luma!", 3.0); _to("idle")
	if state in ["idle", "jump"]:
		var o := _near(); if state == "idle": s.facing = signf(o.global_position.x - global_position.x)
		for p in lvl.players: if p.alive() and absf(p.global_position.x - global_position.x) < 1.7 and p.global_position.y < global_position.y + 3.6 and p.global_position.y > global_position.y - 1: p.hurt(global_position)
func _to(x: String): state = x; t = 0
func _near() -> Player: var a: Player = lvl.players[0]; var b: Player = lvl.players[1]; return a if a.alive() and (not b.alive() or absf(a.global_position.x - global_position.x) < absf(b.global_position.x - global_position.x)) else b
func _intro():
	state = "intro"; Snd.music("boss"); lvl.cam.film_to(global_position + Vector3(-2, 2.5, 0), 16, 0.1, 2.5)
	if not lvl.flag("koenig_intro"):
		await lvl.say([["koenig", "König Grummelpilz", "GRUMMEL! Wer trampelt da auf meinem Moos herum?!", "talk_king"], ["hero0", "Mika", "Wir brauchen den Sternsplitter in deiner Krone, damit wir das Portal reparieren können!", "talk_hero"], ["koenig", "König Grummelpilz", "Der gehört MIR! Seit er mir auf den Kopf gefallen ist, hab ich Kopfweh und miese Laune! GRUMMEL!", "talk_king"], ["hero1", "Luma", "Mika, sein Schild ist aus Magie! Ich zerplatze ihn mit meinen Funken. Dann bist du dran!", "talk_hero"]]); lvl.set_flag("koenig_intro", true)
	lvl.cam.film_end(); lvl.cam.zone = {"pos": home + Vector3(0, 3.6, 0), "dist": 21.0, "w": 0.75}; b1 = body(Vector3(1, 30, 4), Vector3(-arena - 0.5, 15, 0)); b2 = body(Vector3(1, 30, 4), Vector3(arena + 0.5, 15, 0)); for b in [b1, b2]: b.top_level = true; b.global_position = home + Vector3(-arena - 0.5 if b == b1 else arena + 0.5, 15, 0)
	Snd.sfx("boss_roar"); lvl.cam.shake(0.5); lvl.hud.boss(hp); lvl.hud.hint(Zone.fill("Luma: Zauberfunken {1:attack} auf den Schild!  Mika: danach draufhauen {0:attack}!"), 6.0); _to("idle")
func _attack():
	n_att += 1
	if n_att % 2 == 1: vy = 13.0; dir = signf(_near().global_position.x - global_position.x); Snd.sfx("boss_roar", -4); s.hit(-0.25); _to("jump")
	else:
		s.hit(0.3); Snd.sfx("spit"); var k := 3 if hp > 1 else 4
		for i in k: var n := Mat.inst("mush_red", lvl, Vector3.ZERO, 0.9); n.global_position = global_position + Vector3(0, 4.6, 0.2); shots.append({"n": n, "v": Vector2(randf_range(-7.5, 7.5) if i > 0 else (_near().global_position.x - global_position.x) / 1.35, 11.0 + i), "l": 0.0})
		_to("idle"); t = -0.6
func _stomp():
	Snd.sfx("boss_stomp"); lvl.cam.shake(0.55); s.hit(0.35); Fx.dust(self, global_position + Vector3(0, 0.1, 0.8), 26); for p in lvl.players: Inp.rumble(p.idx, 0.7, 0.5, 0.25)
	for x in [-1.0, 1.0]: var n := Node3D.new(); lvl.add_child(n); n.global_position = global_position + Vector3(x * 1.8, 0, 0); Fx.emitter(n, Vector3(0, 0.3, 0.2), "p_smoke", Color("d8b0ff"), 14, 0.4, {"add": false, "size": 0.9, "v0": 1.0, "v1": 2.5, "spread": 30.0, "pre": 0.0}); Fx.emitter(n, Vector3(0, 0.4, 0.3), "p_star", Color("ffe27a"), 6, 0.4, {"add": false, "size": 0.35, "v0": 1.0, "v1": 3.0, "pre": 0.0}); waves.append({"n": n, "d": x, "l": 0.0})
func _shots(d):
	for a in shots.duplicate():
		a.v.y -= 15 * d; a.l += d; a.n.global_position += Vector3(a.v.x, a.v.y, 0) * d; a.n.rotation.z += d * 6; var end: bool = a.n.global_position.y < home.y + 0.1
		for p in lvl.players: if p.alive() and p.global_position.distance_to(a.n.global_position - Vector3(0, 0.6, 0)) < 0.95: p.hurt(a.n.global_position); end = true
		if end: Fx.poof(lvl, a.n.global_position, Color("e0b0ff")); Snd.sfx("poof", -8); a.n.queue_free(); shots.erase(a)
	for w in waves.duplicate():
		w.l += d; w.n.global_position.x += w.d * 7.0 * d
		for p in lvl.players: if p.alive() and absf(p.global_position.x - w.n.global_position.x) < 0.7 and p.global_position.y < home.y + 0.75: p.hurt(w.n.global_position)
		if w.l > 1.7 or absf(w.n.global_position.x - home.x) > arena: w.n.queue_free(); waves.erase(w)
func spark(_p):
	if state not in ["idle", "jump"]:
		if state == "dizzy": lvl.hud.hint("Er ist benommen! Mika, hau auf den Hut!", 2.0)
		return
	shield_hp -= 1; Snd.sfx("crystal"); s.flash(Color("c08aff")); shield.scale = Vector3.ONE * 0.85; create_tween().tween_property(shield, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC)
	if shield_hp <= 0: _shield(false); shield.visible = false; Snd.sfx("pop"); Snd.sfx("stun"); Fx.burst(self, global_position + Vector3(0, 2.4, 1), "p_bubble", Color("d8a0ff"), 40, 0.9, {"add": false, "size": 0.5, "v0": 3.0, "v1": 9.0, "damp": 4.0}); global_position.y = home.y; vy = 0; _to("dizzy"); lvl.hud.hint("Der Schild ist weg! Mika, jetzt du!", 3.0)
func smash(p):
	if state != "dizzy": 
		if state in ["idle", "jump"]: Snd.sfx("bubble"); p.velocity = Vector3(signf(p.global_position.x - global_position.x) * 9, 6, 0); p.knock = 0.2; lvl.hud.hint("Boing! Der Schild federt. Luma muss ihn erst zerplatzen!", 2.5)
		return
	hp -= 1; lvl.hud.boss(hp); Snd.sfx("punch"); Snd.sfx("boss_hurt"); s.flash(Color.WHITE); s.hit(0.5); lvl.cam.shake(0.6); s.lean = 0; Fx.burst(self, global_position + Vector3(0, 3.5, 1), "p_star", Color("ffe27a"), 26, 1.0, {"add": false, "size": 0.5, "v0": 3.0, "v1": 9.0}); p.pup.play("cheer", 0.7)
	if hp <= 0: _defeat(); return
	_shield(true); _to("idle"); t = -1.2
func _defeat():
	state = "done"; _clear(); remove_from_group("smash"); remove_from_group("hittable"); lvl.hud.boss(-1); shield.visible = false; Snd.music("village"); for p in lvl.players: p.velocity.x = 0
	await lvl.wait(0.8); lvl.cam.film_to(global_position + Vector3(0, 2.5, 0), 15, 0.1, 2.5); s.hit(0.4); var sh := Mat.inst("shard", self, Vector3(0, 5.0, 0.4), 0.9); light(Color("8affff"), 3.0, 8.0, Vector3(0, 5, 1)); Snd.sfx("pop"); create_tween().tween_property(sh, "position", Vector3(0, 6.2, 0.4), 1.2).set_trans(Tween.TRANS_BACK)
	await lvl.say([["koenig", "König Grummelpilz", "Autsch! Oh… Moment mal. Mein Kopfweh ist weg! Der Splitter hat die ganze Zeit gepikst!", "talk_king"], ["koenig", "König Grummelpilz", "Ich… ich bin ja gar nicht grummelig! Ich bin KITZELIG! Hihihi! Danke, ihr zwei!", "talk_king"], ["hero1", "Luma", "Dürfen wir den Splitter mitnehmen? Damit können wir das Portal reparieren.", "talk_hero"], ["koenig", "König Grummelpilz", "Aber klar! Und diese königlichen Kostüme schenke ich euch dazu. Ihr seid ab jetzt meine Ehrenpilze!", "talk_king"]])
	Fx.confetti(self, sh.global_position); Snd.sfx("star"); create_tween().tween_property(sh, "scale", Vector3.ZERO, 0.4); Game.unlock_costume("m4"); Game.unlock_costume("l4"); Game.erfolg("koenig"); Game.card("koenig"); if not Game.data.artefakte.has("splitter"): Game.data.artefakte.append("splitter")
	Game.toast.emit("Sternsplitter erhalten!", "stern"); lvl.cam.film_end(); lvl.cam.zone = {}; for b in [b1, b2]: b.queue_free()
	b1 = null; lvl.set_flag(flag, true, true); Game.save(); s.breathe = 2.0
