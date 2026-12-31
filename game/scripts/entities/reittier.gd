@tool
class_name Reittier extends Entity
## Triceratops zum Reiten: Mika lenkt und springt, Luma sitzt hinten und verschießt Funken. Rammstoß zerschlägt Felsen und Kreaturen.
@export var strecke := 80.0     ## so weit nach rechts geht der Ritt
@export var flag := "ritt"
var s: CreatureSprite
var p: Player                   ## Mika
var o: Player                   ## Luma
var ziel := 0.0
var ramm := 0.0
var cd := 0.0
var coy := 0.0
var buf := 0.0
var home := Vector3.ZERO
var luft := 0.0
var st := 0.0
func build(): s = CreatureSprite.new(); add_child(s); s.setup("trike", 2.7); s.breathe = 0.8
func start(): home = global_position; ziel = home.x + strecke; radius = 2.4; add_to_group("interact"); if lvl.flag(flag): global_position.x = ziel; global_position.y = maxf(lvl.ground_y(ziel), -90)
func on_respawn(): if not lvl.flag(flag): off(false); global_position = home; s.facing = 1
func can_use(_q, _g) -> bool: return p == null and not lvl.flag(flag)
func prompt(_g) -> String: return "Aufsteigen"
func use(q):
	if not q.partner().alive() or q.partner().global_position.distance_to(q.global_position) > 7.0: lvl.hud.hint("Trixi wartet auf euch beide! Kommt zusammen.", 2.5); return
	p = q if q.hero == 0 else q.partner(); o = p.partner(); if o.op: o.release()
	if p.op: p.release()
	p.global_position = global_position + Vector3(0, 0.1, 0); p.ride = self; p.velocity = Vector3.ZERO; o.mode = "carried"; o.collision_mask = 0; Snd.sfx("trike"); s.hit(0.3); Fx.dust(self, global_position, 14)
	lvl.hud.hint(Zone.fill("Mika lenkt! Springen {0:jump}, Rammstoß {0:attack}. Luma schießt Funken {1:attack}."), 7.0); _seat()
func _seat():
	var f := p.facing; global_position = p.global_position; s.facing = f; p.holder.position = Vector3(0.05 * f, 1.12, -0.05); o.global_position = p.global_position + Vector3(-0.75 * f, 1.02, 0); o.facing = f; o.pup.facing = f; o.pup.state = "ride"; o.pup.speed = absf(p.velocity.x) / 7.0; o.velocity = Vector3.ZERO
func drive(q: Player, d: float):
	var a := q.ax(); var fl := q.is_on_floor(); cd -= d; ramm -= d; buf = 0.14 if q.just("jump") else buf - d; coy = 0.12 if fl else coy - d
	if fl:
		if luft > 0.3: Snd.sfx("boss_stomp", -12); Fx.dust(self, q.global_position, 12); s.hit(0.2)
		luft = 0
	else: luft += d
	if buf > 0 and coy > 0: q.velocity.y = 15.8; buf = 0; coy = 0; Snd.sfx("jump", -2); s.hit(-0.2)
	if not fl: q.velocity.y = maxf(q.velocity.y - 34.0 * d * (1.0 if q.velocity.y < 0 or q.held("jump") else 1.9), -20)
	if (q.just("attack") or q.just("ability")) and cd <= 0: cd = 1.1; ramm = 0.55; Snd.sfx("trike", -3); Snd.sfx("whoosh")
	var tgt := a.x * 9.6; if ramm > 0: tgt = q.facing * 15.0
	q.velocity.x = move_toward(q.velocity.x, tgt, d * (90.0 if ramm > 0 else (42.0 if fl else 26.0))); if a.x != 0 and ramm <= 0: q.facing = signf(a.x)
	q.velocity.z = 0; q.move_and_slide(); q.global_position.z = 0
	if ramm > 0: 
		st -= d; if st <= 0: st = 0.09; q._smash(2.4, 0.0); Fx.dust(self, q.global_position + Vector3(-q.facing, 0.1, 0.4), 4)
	if o.just("attack") and o.cd_attack <= 0: o._attack()
	if not s: return
	s.lean = clampf(-q.velocity.y * 0.012, -0.2, 0.2) * -1.0 * q.facing if not fl else sin(Time.get_ticks_msec() * 0.018) * 0.04 * absf(q.velocity.x) / 9.0; if fl: s.q.position.y = absf(sin(Time.get_ticks_msec() * 0.012)) * 0.12 * absf(q.velocity.x) / 9.0
	if fl and absf(q.velocity.x) > 5 and Engine.get_physics_frames() % 16 == 0: Snd.sfx("step1", -6); Fx.dust(self, q.global_position, 3)
	_seat()
	if q.global_position.x >= ziel and fl: lvl.set_flag(flag, true, true); off(true)
func hurt():
	if p.inv > 0 or ramm > 0: return
	p.inv = 1.5; p.velocity.x = -p.facing * 6.0; p.velocity.y = 7.0; Snd.sfx("hurt"); s.flash(Color(1, 0.4, 0.4)); if not Game.settings.easy: p.hearts -= 1
	lvl.hud.refresh(); if p.hearts <= 0: crash()
func crash():
	var a := p; var b := o; off(false); a.mode = "locked"; b.mode = "locked"; Snd.sfx("bubble"); lvl.both_down()
func off(ok: bool):
	if p == null: return
	p.ride = null; p.holder.position = Vector3.ZERO; o.mode = "normal"; o.collision_mask = 1 | 4 | 16; o.velocity = Vector3(-3, 6, 0); p.velocity = Vector3(3, 6, 0) if ok else Vector3.ZERO; p.inv = 1.0; o.inv = 1.0; var g := p.global_position; p = null; o = null; s.lean = 0; s.q.position.y = 0
	if ok: global_position = g; Snd.sfx("trike"); Snd.sfx("cheer"); Fx.confetti(self, g + Vector3(0, 2, 0)); lvl.hud.hint("Danke, Trixi! Das war ein wilder Ritt!", 4.0)
