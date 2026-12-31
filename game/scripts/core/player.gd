class_name Player extends CharacterBody3D
## Spielfigur. hero 0 = Mika (Kraft), hero 1 = Luma (Magie). idx = Eingabe-Spieler (0/1).
const GRAV := 34.0
const COYOTE := 0.12
const BUFFER := 0.14
var idx := 0
var hero := 0
var lvl: Level
var pup := Puppet.new()
var mode := "normal"   ## normal | climb | operate | bubble | locked | carried
var hearts := 3
var inv := 0.0
var facing := 1.0
var coyote := 0.0
var buffer := 0.0
var jumps := 0
var air_t := 0.0
var cloud_ok := true
var cloud: CloudPlatform
var op: Entity
var vine: Node3D
var bub: MeshInstance3D
var cd_attack := 0.0
var cd_ability := 0.0
var last_safe := Vector3.ZERO
var push: PushStone
var prompt: Label3D
var ring: MeshInstance3D
var trail: GPUParticles3D
var bubble_t := 0.0
var gliding := false
var emote_t := 0.0
var knock := 0.0
var idle_t := 0.0
var boost_t := 0.0
var tag: Label3D

func setup(i: int, l: Level):
	idx = i; hero = Game.hero_of(i); lvl = l; name = "Spieler%d" % (i + 1); add_to_group("player"); collision_layer = 2; collision_mask = 1 | 4 | 16
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.36; s.height = 1.5; c.shape = s; c.position.y = 0.75; add_child(c)
	floor_snap_length = 0.25; floor_max_angle = deg_to_rad(52); platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_ADD_VELOCITY
	add_child(pup); pup.setup(hero); pup.position.z = 0.25 if hero == 1 else -0.1; pup.step_cb = func(): if is_on_floor(): Snd.sfx("step%d" % randi_range(1, 3), -13, 0.12); if randf() < 0.4: Fx.dust(self, global_position, 2)
	tag = Label3D.new(); tag.text = "%d" % (i + 1); tag.font = load("res://art/fonts/Fredoka-Bold.ttf"); tag.font_size = 72; tag.outline_size = 26; tag.pixel_size = 0.0055; tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED; tag.modulate = Color.WHITE; tag.outline_modulate = Game.COLORS[hero].darkened(0.15); tag.position.y = 2.25; tag.no_depth_test = true; add_child(tag)
	prompt = Label3D.new(); prompt.font = tag.font; prompt.font_size = 62; prompt.outline_size = 28; prompt.pixel_size = 0.0058; prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED; prompt.outline_modulate = Color("241a45"); prompt.position.y = 2.75; prompt.no_depth_test = true; prompt.modulate = Color("fff0b8"); add_child(prompt); prompt.visible = false; tag.visible = false
	bub = MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 1.15; sm.height = 2.3; bub.mesh = sm; bub.material_override = Mat.get_mat("bubble"); bub.position.y = 0.95; bub.visible = false; bub.set_instance_shader_parameter("icol", Game.COLORS[hero].lightened(0.4)); add_child(bub)
	var cs := Game.costume_of(hero); if cs.has("spur"): trail = Fx.emitter(self, Vector3(0, 0.7, -0.2), cs.spur, Game.COLORS[hero].lightened(0.35), 10, 0.9, {"size": 0.22, "v0": 0.1, "v1": 0.6, "grav": Vector3(0, -0.8, 0), "ball": 0.3}); trail.local_coords = false
	hearts = 3

func feet() -> float: return global_position.y
func busy() -> bool: return mode != "normal" or lvl.cut
func partner() -> Player: return lvl.players[1 - idx]
func alive() -> bool: return mode != "bubble"
func ax() -> Vector2: return Vector2.ZERO if lvl.cut else Inp.axis(idx)
func just(a: String) -> bool: return not lvl.cut and Inp.just(idx, a)
func held(a: String) -> bool: return not lvl.cut and Inp.held(idx, a)

func _physics_process(d):
	inv = maxf(0, inv - d); cd_attack -= d; cd_ability -= d; emote_t -= d; knock = maxf(0, knock - d); boost_t -= d
	pup.visible = inv <= 0 or fmod(inv, 0.16) > 0.06 or mode == "bubble"
	RenderingServer.global_shader_parameter_set("player_a" if idx == 0 else "player_b", global_position)
	_oneway()
	match mode:
		"normal": _normal(d)
		"climb": _climb(d)
		"operate": _operate(d)
		"bubble": _bubble(d)
		"locked", "carried": pass
	global_position.z = 0.0; _anim(); _prompt()
	if mode in ["normal", "climb"] and global_position.y < lvl.water_y - 0.2: Fx.splash(lvl, Vector3(global_position.x, lvl.water_y + 0.2, 0.4)); fell()

func _oneway():
	for q in get_tree().get_nodes_in_group("oneway"):
		if absf(q.global_position.x - global_position.x) > 9: continue
		if feet() < q.get_meta("top").call() - 0.16 or (mode == "normal" and ax().y < -0.7 and held("jump")): add_collision_exception_with(q)
		else: remove_collision_exception_with(q)

func _normal(d):
	var a := ax(); var fl := is_on_floor(); var run := 7.4 if hero == 0 else 6.9
	if fl:
		coyote = COYOTE; jumps = 0; gliding = false; cloud_ok = cloud_ok or not _on_cloud()
		if air_t > 0.32: Snd.sfx("land", -5); Fx.dust(self, global_position, 6); pup.play("land", 0.14)
		air_t = 0
		if absf(a.x) < 0.1 and get_floor_normal().y > 0.9 and not _on_cloud(): last_safe = global_position
	else: coyote -= d; air_t += d
	buffer = BUFFER if just("jump") and a.y > -0.7 else buffer - d
	if buffer > 0 and coyote > 0: _jump(12.9); jumps = 1; coyote = 0; buffer = 0
	elif just("jump") and not fl and coyote <= 0 and jumps < 2 and boost_t < 0: jumps = 2; _jump(11.8 if hero == 0 else 12.0); pup.state = "double"; pup.t = 0; Snd.sfx("jump2"); Fx.burst(self, global_position + Vector3(0, 0.1, 0), "p_ring", Game.COLORS[hero].lightened(0.3), 2, 0.35, {"size": 1.5, "v0": 0.0, "v1": 0.1, "grav": Vector3.ZERO, "s0": 0.2})
	if not fl:
		var g := GRAV * (1.25 if velocity.y < 0 else 1.0)
		if velocity.y > 5.0 and not held("jump") and boost_t < 0: g *= 2.1
		velocity.y = maxf(velocity.y - g * d, -19.0)
		gliding = hero == 1 and held("jump") and velocity.y < -2.4 and jumps >= 1
		if gliding: velocity.y = maxf(velocity.y, -2.6)
	var tgt := a.x * run
	# Mikas Weitsprung: in der Luft schneller
	if hero == 0 and not fl and absf(a.x) > 0.8: tgt *= 1.16
	if push and is_instance_valid(push): tgt = clampf(tgt, -2.6, 2.6)
	if knock <= 0: velocity.x = move_toward(velocity.x, tgt, d * (75.0 if fl else 48.0))
	if a.x != 0 and not push: facing = signf(a.x)
	pup.facing = facing; velocity.x = lvl.cam.clamp_vx(self, velocity.x); velocity.z = 0
	_push(d); move_and_slide()
	if a.y > 0.5 and vine == null: 
		for v in get_tree().get_nodes_in_group("vine"): if v.can_climb(self): vine = v; mode = "climb"; velocity = Vector3.ZERO; break
	if not lvl.cut: _actions()

func _jump(v: float): velocity.y = v; air_t = 0.01; Snd.sfx("jump", -5); coyote = 0
func boost(v: float): velocity.y = v; boost_t = 0.35; jumps = 1; air_t = 0.2; coyote = 0; buffer = 0; if mode != "normal": release()
func _on_cloud() -> bool:
	for i in get_slide_collision_count(): var c := get_slide_collision(i).get_collider(); if c and c.get_parent() is CloudPlatform: return true
	return false

func _push(_d):
	push = null
	if not is_on_floor(): return
	for s in get_tree().get_nodes_in_group("pushstone"):
		var dx: float = s.global_position.x - global_position.x; if absf(dx) > 1.42 or absf(s.global_position.y - global_position.y) > 0.6: continue
		var toward := signf(dx); var pull := held("interact") and signf(ax().x) == -toward; var psh := signf(ax().x) == toward
		if not (pull or psh):
			if held("interact"): push = s; facing = toward
			continue
		if hero == 1:
			if psh: s.too_heavy(self)
			continue
		push = s; facing = toward; pup.facing = facing; s.move(signf(ax().x) * 2.6); velocity.x = signf(ax().x) * 2.6
		if pull: velocity.x = signf(ax().x) * 2.6
		return

func target(group: String) -> Entity:
	var best: Entity = null; var bd := 99.0
	for e in get_tree().get_nodes_in_group(group):
		if not e.can_use(self, group) or not e.near(self): continue
		var q := global_position.distance_to(e.global_position); if q < bd: bd = q; best = e
	return best

func _actions():
	if just("interact"):
		var e := target("interact")
		if e: 
			if e.has_method("hold"): op = e; mode = "operate"; velocity = Vector3.ZERO; e.begin(self)
			else: pup.play("interact", 0.35); e.use(self)
		elif is_on_floor() and not push:
			for g in get_tree().get_nodes_in_group("interact"): if g.near(self) and g.has_method("refuse"): g.refuse(self); break
	if just("ability") and cd_ability <= 0: _ability()
	if just("attack") and cd_attack <= 0: _attack()
	if just("bumper"): _bumper()
	if just("cheer"): emote_t = 1.6; pup.play("cheer", 1.6); Snd.sfx("cheer"); Fx.sparkle(self, global_position + Vector3(0, 2, 0))
	if just("laugh"): emote_t = 1.4; pup.play("laugh", 1.4); Snd.sfx("laugh")

func _ability():
	cd_ability = 0.35
	if hero == 1:
		var e := target("magic")
		if e:
			pup.play("ability", 0.5); Snd.sfx("magic", -3); Fx.burst(self, e.global_position + Vector3(0, 1, 0.3), "p_spark", Color("8affea"), 16, 0.8, {"size": 0.35})
			if e.has_method("hold"): op = e; mode = "operate"; velocity = Vector3.ZERO; e.begin(self)
			else: e.magic(self)
			return
		if not cloud_ok: Snd.sfx("wrong", -10); return
		cloud_ok = false; pup.play("ability", 0.35); Snd.sfx("cloud"); if cloud and is_instance_valid(cloud): cloud.vanish()
		cloud = CloudPlatform.new(); lvl.add_child(cloud); var fl := is_on_floor()
		cloud.global_position = global_position + (Vector3(facing * 2.7, 1.75, 0) if fl else Vector3(facing * 0.5, -0.35, 0)); cloud.reset_physics_interpolation(); velocity.y = maxf(velocity.y, 0) if not fl else velocity.y
	else:
		# Bodenschlag: zerbricht Risssteine, betäubt Gegner rundum, schlägt Trommeln
		cd_ability = 0.6; pup.play("ability", 0.4); if not is_on_floor(): velocity.y = -19
		await get_tree().create_timer(0.12, false).timeout
		if mode != "normal": return
		Snd.sfx("punch"); lvl.cam.shake(0.18); Inp.rumble(idx, 0.6, 0.7, 0.2); Fx.dust(self, global_position + Vector3(0, 0.1, 0.3), 14); Fx.burst(self, global_position + Vector3(0, 0.15, 0.3), "p_ring", Color("ffc46a"), 2, 0.4, {"size": 4.0, "v0": 0.0, "v1": 0.0, "grav": Vector3.ZERO, "s0": 0.1}); _smash(2.6, 0)

func _attack():
	cd_attack = 0.36
	if hero == 0: pup.play("punch", 0.3); Snd.sfx("whoosh", -6); Fx.burst(self, global_position + Vector3(facing * 0.9, 0.9, 0.4), "p_spark", Color("ffd27a"), 5, 0.3, {"size": 0.4}); _smash(1.9, facing)
	else: pup.play("punch", 0.3); Snd.sfx("shoot", -6); var s := Spark.new(); s.dir = facing; s.owner_p = self; lvl.add_child(s); s.global_position = global_position + Vector3(facing * 0.8, 1.05, 0.1); s.reset_physics_interpolation()

func _smash(r: float, dir: float):
	for e in get_tree().get_nodes_in_group("smash"):
		var v: Vector3 = e.global_position - global_position; var rr: float = r + e.get("hit_r") if e.get("hit_r") else r
		if absf(v.x) < rr and v.y > -1.8 and v.y < 2.6 and (dir == 0 or signf(v.x) == dir or absf(v.x) < 0.7): e.smash(self)

func _bumper():
	if hero == 1:
		pup.play("ability", 0.6); Snd.sfx("magic"); lvl.light_pulse(global_position + Vector3(0, 1, 0))
	else:
		# Räuberleiter: Luma hochwerfen
		var o := partner(); if o.mode == "normal" and is_on_floor() and o.global_position.distance_to(global_position) < 1.9: pup.play("cheer", 0.35); o.boost(19.5); Snd.sfx("jump2"); Fx.dust(self, o.global_position, 10); Game.data.boosts += 1; if Game.data.boosts >= 5: Game.erfolg("team")

func _climb(_d):
	if vine == null or not is_instance_valid(vine) or not vine.can_climb(self): vine = null; mode = "normal"; return
	var a := ax(); global_position.x = move_toward(global_position.x, vine.global_position.x, 0.12); velocity = Vector3(0, a.y * 4.2, 0); pup.speed = 1.0 if a.y != 0 else 0.0; move_and_slide()
	if just("jump"): vine = null; mode = "normal"; velocity = Vector3(a.x * 6, 11 if a.y >= 0 else 0, 0); jumps = 1; air_t = 0.05; global_position.x += a.x * 0.5
	elif global_position.y > vine.top_y() - 0.1 and a.y > 0: vine = null; mode = "normal"; velocity = Vector3(facing * 2, 9.0, 0); jumps = 1; air_t = 0.05
	elif is_on_floor() and a.y < 0: vine = null; mode = "normal"

func _operate(d):
	velocity.y = velocity.y - GRAV * d if not is_on_floor() else -1.0; velocity.x = 0; move_and_slide()
	var key := "ability" if op and op.is_in_group("magic") and hero == 1 else "interact"
	if op == null or not is_instance_valid(op) or not held(key) or not op.hold(self, d): release()
func release():
	var o := op; op = null; vine = null
	if mode in ["operate", "climb"]: mode = "normal"
	if o and is_instance_valid(o): o.end(self)

func hurt(from: Vector3, dmg := 1):
	if inv > 0 or mode in ["bubble", "locked", "carried"] or lvl.cut: return
	if op: release()
	mode = "normal"; vine = null; inv = 1.6; if not Game.settings.easy: hearts -= dmg
	velocity = Vector3(signf(global_position.x - from.x + 0.01) * 7, 8, 0); knock = 0.25; pup.play("hurt", 0.4); pup.flash(Color(1, 0.4, 0.4)); Snd.sfx("hurt"); Inp.rumble(idx, 0.5, 0.5, 0.25); lvl.hud.refresh()
	if hearts <= 0: to_bubble()
func fell():
	if not Game.settings.easy: hearts = maxi(0, hearts - 1)
	lvl.hud.refresh(); to_bubble(); global_position = Vector3(global_position.x, lvl.water_y + 2.0, 0); reset_physics_interpolation()
func to_bubble():
	if op: release()
	mode = "bubble"; vine = null; bubble_t = 0; velocity = Vector3.ZERO; bub.visible = true; bub.scale = Vector3.ONE * 0.1; create_tween().tween_property(bub, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK); Snd.sfx("bubble"); collision_mask = 0; pup.state = "bubble"
	if not partner().alive(): lvl.both_down()
func pop():
	bub.visible = false; mode = "normal"; collision_mask = 1 | 4 | 16; hearts = maxi(hearts, 2) if hearts < 2 else hearts; inv = 1.4; velocity = Vector3(0, 6, 0); jumps = 0; Snd.sfx("pop"); Fx.burst(self, global_position + Vector3(0, 1, 0), "p_bubble", Color(0.7, 0.95, 1), 16, 0.6, {"add": false, "size": 0.4, "v0": 2.0, "v1": 5.0, "damp": 4.0}); lvl.hud.refresh()
func _bubble(d):
	bubble_t += d; var o := partner(); if not o.alive(): return
	var tgt := o.global_position + Vector3(-o.facing * 1.8, 1.6 + sin(bubble_t * 2.0) * 0.4, 0); var v := tgt - global_position; var a := ax()
	velocity = velocity.lerp(v.limit_length(1.0) * minf(4.0 + bubble_t * 1.5, 13.0) + Vector3(a.x, a.y, 0) * 4.0, 1 - exp(-d * 4)); global_position += velocity * d
	# platzt bei Berührung – und nach kurzer Zeit von selbst, damit niemand warten muss
	if bubble_t > 0.7 and (global_position.distance_to(o.global_position) < 1.5 or bubble_t > 6.0) and o.mode in ["normal", "climb", "operate"] and (o.is_on_floor() or o.mode != "normal"): global_position = o.global_position + Vector3(-o.facing * 0.3, 0.9, 0) if test_block() else global_position; pop()
func test_block() -> bool:
	var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = 0.5; q.shape = s; q.transform.origin = global_position + Vector3(0, 0.8, 0); q.collision_mask = 1; return get_world_3d().direct_space_state.intersect_shape(q, 1).size() > 0 or lvl.no_ground(global_position)

func warp(p: Vector3): 
	if op: release()
	global_position = p; velocity = Vector3.ZERO; mode = "normal"; vine = null; bub.visible = false; collision_mask = 1 | 4 | 16; reset_physics_interpolation(); jumps = 0; air_t = 0; inv = 1.0

func _anim():
	pup.speed = absf(velocity.x) / 7.0; if mode == "climb": pup.speed = 1.0 if absf(velocity.y) > 0.3 else 0.0
	if mode == "operate" and op: pup.state = op.anim(self); return
	if mode == "bubble": pup.state = "bubble"; return
	if mode == "climb": pup.state = "climb"; return
	if mode != "normal": return
	if push: pup.state = "push" if signf(velocity.x) == facing else ("pull" if velocity.x != 0 else "push"); pup.speed = 1; return
	if not is_on_floor() and air_t > 0.06:
		if gliding: pup.state = "glide"; return
		if pup.state == "double" and pup.t < 0.42: return
		pup.state = "jump" if velocity.y > 0 else "fall"; return
	if absf(velocity.x) > 0.6 and knock <= 0: pup.state = "run" if absf(velocity.x) > 4.2 else "walk"; idle_t = 0
	else: idle_t += get_physics_process_delta_time(); pup.state = lvl.mood_pose if lvl.mood_pose != "" else "idle"
func _prompt():
	prompt.text = ""
	if mode != "normal" or lvl.cut: return
	var e := target("interact"); if e: prompt.text = "[%s]  %s" % [Inp.glyph(idx, "interact"), e.prompt("interact")]; return
	if hero == 1: e = target("magic"); if e: prompt.text = "[%s]  %s" % [Inp.glyph(idx, "ability"), e.prompt("magic")]
