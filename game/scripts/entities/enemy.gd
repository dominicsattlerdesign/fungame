@tool
class_name Enemy extends Entity
## Freche Kreaturen: pilz (läuft), schleim (hüpft), flatter (fliegt), gross (Koop: erst Lumas Funke, dann Mikas Schlag).
@export_enum("pilz", "schleim", "flatter", "gross") var kind := "pilz"
@export var range_ := 3.0
@export var flag := ""
@export var keep := false      ## bleibt nach Neustart besiegt
var s: CreatureSprite
var hit_r := 0.6
var mid := 0.6
var home := Vector3.ZERO
var dir := 1.0
var vy := 0.0
var stun := 0.0
var t := randf() * 5
var hop := 0.0
var dead := false
var hp := 1
var frozen := false
var ice: MeshInstance3D
func build():
	s = CreatureSprite.new(); add_child(s); s.setup({"gross": "schleim"}.get(kind, kind), {"pilz": 1.25, "schleim": 1.0, "flatter": 1.15, "gross": 2.9}[kind])
	if kind == "gross": hit_r = 1.5; mid = 1.2; hp = 3
func start():
	if keep and Game.taken(uid()): queue_free(); return
	home = global_position; add_to_group("smash"); add_to_group("hittable")
	if kind == "gross": ice = MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 1.7; sm.height = 3.2; ice.mesh = sm; ice.position.y = 1.4; ice.material_override = Mat.get_mat("bubble"); ice.set_instance_shader_parameter("icol", Color("7ad8ff")); ice.visible = false; add_child(ice)
func on_respawn(): if not dead: global_position = home; stun = 0
func _physics_process(d):
	if ed() or dead or lvl.cut: return
	t += d; stun -= d
	if frozen and stun <= 0: frozen = false; ice.visible = false; Snd.sfx("pop")
	if stun > 0: s.lean = sin(t * 20) * 0.05; return
	s.lean = 0; var sp: float = {"pilz": 1.7, "schleim": 2.2, "flatter": 1.8, "gross": 1.6}[kind]
	# neugierig: schaut zum nächsten Spieler
	if kind == "flatter": global_position.x += dir * sp * d; global_position.y = home.y + sin(t * 1.9) * 0.9; s.lean = sin(t * 9) * 0.08
	elif kind == "pilz": global_position.x += dir * sp * d; s.q.position.y = absf(sin(t * 9)) * 0.10; s.lean = sin(t * 9) * 0.09
	else:
		hop -= d
		if hop <= 0 and vy == 0: vy = 6.0 if kind == "schleim" else 7.0; hop = 1.3; s.hit(-0.25)
		if vy != 0 or global_position.y > _gy(): vy -= 20 * d; global_position.y += vy * d; global_position.x += dir * sp * d
		if global_position.y <= _gy() and vy < 0:
			global_position.y = _gy(); vy = 0; s.hit(0.3); if kind == "gross": Snd.sfx("boss_stomp", -12); lvl.cam.shake(0.12)
	if kind == "pilz": global_position.y = _gy()
	if absf(global_position.x - home.x) > range_ and signf(global_position.x - home.x) == dir: dir = -dir
	s.facing = dir
	for p in lvl.players:
		if not p.alive() or p.mode in ["locked", "carried"]: continue
		var v: Vector3 = p.global_position - global_position; var h: float = mid * 1.7
		if absf(v.x) < hit_r + 0.28 and v.y > -1.4 and v.y < h + 0.15:
			if v.y > h * 0.45 and p.velocity.y < 1 and not p.is_on_floor(): p.velocity.y = 12.5; p.jumps = 1; p.air_t = 0.1; stomped(p)
			else: p.hurt(global_position)
func _gy() -> float: var y := lvl.ground_y(global_position.x); return y if y > -900 else home.y
func stomped(p):
	if kind == "gross": s.hit(0.3); Snd.sfx("bubble"); p.velocity.y = 15.0
	else: defeat()
func smash(p):
	if dead: return
	if kind == "gross":
		if not frozen: Snd.sfx("bubble"); s.hit(0.3); lvl.hud.hint("Boing! Der Riesenschleim federt alles ab. Luma muss ihn erst einfrieren!", 3.0); return
		hp -= 1; Snd.sfx("punch"); s.flash(Color.WHITE); s.hit(0.4); lvl.cam.shake(0.3); frozen = false; ice.visible = false; stun = 0.4; Fx.burst(self, global_position + Vector3(0, 1.4, 0.8), "p_spark", Color("a0f0ff"), 24, 0.7, {"size": 0.5, "v0": 2.0, "v1": 7.0})
		if hp <= 0: defeat()
		else: s.create_tween().tween_property(s, "scale:y", 0.55 + 0.15 * hp, 0.2); lvl.hud.hint("Super Teamwork! Noch %d-mal." % hp, 2.0)
		return
	defeat()
func spark(_p):
	if kind == "gross": frozen = true; stun = 5.0; ice.visible = true; Snd.sfx("crystal"); return
	if stun <= 0 and kind == "pilz": stun = 3.0; Snd.sfx("stun"); Fx.burst(self, global_position + Vector3(0, 1.3, 0), "p_star", Color("ffe27a"), 5, 0.9, {"size": 0.25, "v0": 0.8, "v1": 1.6, "grav": Vector3.ZERO}); return
	defeat()
func defeat():
	if dead: return
	dead = true; if keep: Game.take(uid())
	remove_from_group("smash"); remove_from_group("hittable"); Snd.sfx("poof"); Fx.poof(lvl, global_position + Vector3(0, mid, 0.2)); Game.add_coin(1 if kind != "gross" else 10); Snd.sfx("coin", -8)
	# verwandelt sich in Schmetterlinge
	for i in 3 if kind != "gross" else 9: var b := Mat.inst("butterfly", lvl, Vector3.ZERO, 1.3); b.global_position = global_position + Vector3(randf_range(-0.4, 0.4), 0.8, 0.2); b.set_instance_shader_parameter("icol", [Color("ffb03a"), Color("ff7ac0"), Color("7ac8ff")][i % 3]); b.rotation = Vector3(0.7, randf() * 6, 0); var tw := b.create_tween(); tw.tween_property(b, "global_position", b.global_position + Vector3(randf_range(-4, 4), randf_range(4, 7), randf_range(-3, 1)), 3.0).set_trans(Tween.TRANS_SINE); tw.tween_callback(b.queue_free)
	if flag != "": lvl.set_flag(flag, true, true)
	queue_free()
