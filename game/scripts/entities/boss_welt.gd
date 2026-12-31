@tool
class_name BossWelt extends Entity
## Bosse der Welten 2-6. Immer gleich aufgebaut: Angriffen ausweichen -> Luma knackt den Schutz -> Mika ist dran. Drei Runden, danach werden alle Freunde.
@export_enum("krake", "trex", "uhrmacher", "kaiserin", "putzbot") var kind := "krake"
@export var arena := 11.0
@export var flag := "boss"
@export var decke := 7.0        ## Höhe der Decke (nur Putzroboter)
const D := {
 "krake": {"name": "Krakovius", "h": 5.4, "voice": "talk_krake", "y": 1.4, "karte": "krake", "kost": ["m5", "l5"], "erfolg": "krake", "top": 5.4, "col": "4a3a9a",
  "intro": [["krake", "Ooooh Mondfee, Mondfee mein! Du leuchtest so schön … und du antwortest NIE!"], ["hero0", "Mika: Äh. Er singt einen Leuchtturm an."], ["krake", "WER STÖRT MEIN LIEBESLIED?! Vor Kummer mach ich gleich alles voll Tinte!"], ["hero1", "Luma: Mein Zauberlicht vertreibt die Tinte. Und dann, Mika … kitzeln!"]],
  "tipp": "Luma: Zauberlicht {1:bumper} vertreibt die Tinte!  Mika: danach kitzeln {0:attack}!", "zu": "Alles voll Tinte! Luma muss sie mit dem Zauberlicht vertreiben.", "offen": "Die Tinte ist weg! Mika, kitzeln!",
  "outro": [["krake", "Hihihi! Aufhören! Acht Arme, und alle kitzelig!"], ["hero1", "Luma: Krakovius, die Mondfee ist ein Leuchtturm. Aber die Qualle Quirina da drüben, die winkt dir schon die ganze Zeit!"], ["krake", "Quirina?! Oh. OH! Sie leuchtet ja AUCH! Schnell, wie sieht meine Fliege aus?"], ["krake", "Nehmt diesen glitzernden Splitter. Ich wollte ihn der Mondfee schenken. Und das hier dazu!"]]},
 "trex": {"name": "Rexi Rumpelzahn", "h": 5.6, "voice": "talk_trex", "y": 0.0, "karte": "trex", "kost": ["m6", "l6"], "erfolg": "trex", "top": 5.0, "col": "ffb45a",
  "intro": [["trex", "AUAAAA! Mein Zahn! Mein ZAHN! ROAAAR!"], ["hero0", "Mika: Der hat ja riesige Zähne! Und einer wackelt!"], ["trex", "Ich bin erst sechs! Alle meine Milchzähne gehen raus, und das tut WEEEH! Bleibt weg!"], ["hero1", "Luma: Wir helfen dir! Meine Funken lockern den Zahn. Mika zieht ihn dann ganz schnell raus!"]],
  "tipp": "Luma: Funken {1:attack} lockern den Zahn!  Mika: am Zahn ziehen {0:interact} (halten)!", "zu": "Der Zahn sitzt noch fest! Luma muss ihn mit Funken lockern.", "offen": "Der Zahn wackelt! Mika, hingehen und {0:interact} halten!",
  "outro": [["trex", "… Oh. Es tut gar nicht mehr weh! Ich hab eine LÜCKE! Schaut mal! Schschön, oder?"], ["hero0", "Mika: Ich hab auch eine Zahnlücke! Da kann man super durchpfeifen."], ["trex", "Pfffiiit! Hihi! Hier, der Glitzerschplitter hat zwischen meinen Zähnen gesteckt. Und Koschtüme schenk ich euch auch!"]]},
 "uhrmacher": {"name": "Meister Tickotack", "h": 4.6, "voice": "talk_uhr", "y": 3.6, "karte": "uhrmacher", "kost": ["m7", "l7"], "erfolg": "uhrmacher", "top": 4.4, "col": "ffd35a",
  "intro": [["uhrmacher", "Zu spät! Zu früh! Welcher Tag ist heute? Und wo ist meine Brille?"], ["hero1", "Luma: Auf deiner Nase! Das kommt mir irgendwie bekannt vor …"], ["uhrmacher", "Ruhe! Ich habe den goldenen Zeitsplitter verlegt, und jetzt klingeln ALLE Wecker! ALLE!"], ["hero0", "Mika: Er wirft mit Weckern! Luma, frier sie ein, dann kicke ich sie zurück!"]],
  "tipp": "Luma: Wecker einfrieren {1:attack}!  Mika: gefrorene Wecker zurückschlagen {0:attack}!", "zu": "", "offen": "",
  "outro": [["uhrmacher", "Ding, dong … Moment. Der letzte Wecker hat etwas aufgeweckt: meine ERINNERUNG!"], ["uhrmacher", "Der Splitter steckt in meiner Taschenuhr! Damit ich ihn nicht vergesse! Haha! Hab ich dann vergessen."], ["hero1", "Luma: Schreib dir doch einen Zettel!"], ["uhrmacher", "Gute Idee! Wo ist mein Stift? … Hinter dem Ohr. Nehmt den Splitter und diese Festkleidung, ihr Pünktlichen!"]]},
 "kaiserin": {"name": "Kaiserin Karies-Schreck", "h": 5.2, "voice": "talk_kaiserin", "y": 0.0, "karte": "kaiserin", "kost": ["m8", "l8"], "erfolg": "kaiserin", "top": 5.2, "col": "ff8ac8",
  "intro": [["kaiserin", "HALT! In meinem Reich gibt es zum Frühstück Torte, mittags Torte und abends DOPPELTE Torte!"], ["hero0", "Mika: Klingt super! … Und Zähneputzen?"], ["kaiserin", "Zähne-WAS? Dieses Wort ist VERBOTEN! Seitdem hab ich Bauchweh, und niemand darf es wissen!"], ["hero1", "Luma: Ihre Bonbons kreisen wie ein Schild. Ich schieße sie weg, dann bist du dran, Mika!"]],
  "tipp": "Luma: die kreisenden Bonbons abschießen {1:attack}!  Mika: danach Krone wackeln lassen {0:attack}!", "zu": "Die Bonbons schützen sie! Luma muss sie erst abschießen.", "offen": "Keine Bonbons mehr! Mika, jetzt!",
  "outro": [["kaiserin", "Oh nein, meine Krone! … Hm. Ohne die ist mein Kopf ja ganz leicht."], ["hero1", "Luma: Ein Stück Torte ist toll. Aber mit einem Apfel, viel Wasser und Zähneputzen geht das Bauchweh weg."], ["kaiserin", "Wirklich? Na schön! Neues Gesetz: Torte am SONNTAG. Und jeden Abend großes Kaiser-Zähneputzen! Mit Musik!"], ["kaiserin", "Dieser Splitter war mein liebster Kuchenstreusel. Er gehört euch! Und zieht euch etwas Hübsches an."]]},
 "putzbot": {"name": "Wischbert 3000", "h": 4.6, "voice": "talk_bot", "y": 0.0, "karte": "putzbot", "kost": ["m9", "l9"], "erfolg": "putzbot", "top": 4.6, "col": "7ae8ff",
  "intro": [["putzbot", "PIEP. FUSSABDRUCK ERKANNT. ALLE SIND WEGGEFLOGEN. NUR DER SCHMUTZ IST GEBLIEBEN. ICH PUTZE. SEIT 4 000 TAGEN."], ["hero1", "Luma: Der Arme. Er ist ganz allein hier oben."], ["putzbot", "ALLEIN? WORT UNBEKANNT. BITTE HALTEN SIE STILL. SIE WERDEN JETZT GEWISCHT."], ["hero0", "Mika: Erst wischt er den Boden, dann die Decke! Wechselt die Seite! Luma, triff die Antenne!"]],
  "tipp": "Weicht den Schaumwellen aus: Boden oder Decke!  Luma: Funken auf den Roboter {1:attack}!  Mika: danach {0:attack}!", "zu": "Sein Putzschild ist noch an! Luma muss mit Funken auf ihn schießen.", "offen": "Sein Schild ist aus! Mika, drück den Freunde-Knopf!",
  "outro": [["putzbot", "PIEP … KNOPF GEDRÜCKT. NEUES PROGRAMM: FREUNDE. LADE … LADE … OH! DAS KRIBBELT IM KABEL!"], ["hero1", "Luma: Komm doch mit! In allen Welten gibt es viel zu putzen. Und viele, die sich über dich freuen."], ["putzbot", "ICH DARF … MIT? *SCHNIEF* DAS IST NUR WISCHWASSER. IN MEINEM AUGE."], ["putzbot", "DAS HIER IST DER LETZTE SPLITTER. ICH HABE IHN JEDEN TAG POLIERT. FÜR EUCH."]]}}
var s: CreatureSprite
var hit_r := 1.9
var mid := 2.2
var hp := 3
var state := "wait"
var t := 0.0
var home := Vector3.ZERO
var vy := 0.0
var dir := -1.0
var schutz: Node3D
var guard := 0                  ## verbleibender Schutz
var shots: Array = []
var waves: Array = []
var cols: Array = []
var kids: Array = []            ## Wecker, Bonbons
var n_att := 0
var walls: Array = []
var griff: Entity
var zug := 0.0
var time := 0.0
var dd := {}

## Teile, die Luma treffen oder Mika schlagen kann (Wecker, kreisende Bonbons)
class Teil extends Entity:
	var boss: BossWelt
	var hit_r := 0.7
	var mid := 0.0
	var art := "wecker"
	var v := Vector2.ZERO
	var kalt := 0.0
	var flug := false
	var t := 0.0
	var i := 0
	var m: MeshInstance3D
	func start():
		add_to_group("hittable")
		if art == "wecker": m = Mat.inst("wecker", self, Vector3(0, -0.7, 0), 1.0); mid = 0.0; add_to_group("smash")
		else: m = Mat.inst(["drops_rot", "drops_gelb", "drops_gruen"][i % 3], self, Vector3(0, -0.45, 0), 0.95)
	func spark(_p):
		if art == "bonbon": Snd.sfx("pop"); Snd.sfx("crystal", -6); Fx.burst(boss.lvl, global_position, "p_star", Color("ffd0f0"), 14, 0.6, {"size": 0.35, "v0": 2.0, "v1": 6.0}); boss.kids.erase(self); queue_free(); boss.treffer(); return
		if flug: return
		kalt = 6.0; v = Vector2(0, v.y); Snd.sfx("crystal"); m.set_instance_shader_parameter("icol", Color(0.5, 0.9, 1.6)); Fx.burst(self, global_position, "p_flake", Color("c8f4ff"), 16, 0.8, {"add": false, "size": 0.35, "v0": 1.0, "v1": 3.0}); lvl.hud.hint("Gefroren! Mika, schlag den Wecker zurück!", 2.0)
	func smash(p):
		if art != "wecker" or flug: return
		if kalt <= 0: v = Vector2(signf(global_position.x - p.global_position.x) * 5.0, 7.0); Snd.sfx("bubble"); lvl.hud.hint("Der klingelt zu wild! Luma, erst einfrieren!", 2.0); return
		flug = true; Snd.sfx("punch"); Snd.sfx("whoosh")
	func tick(d: float) -> bool:   # true = fertig
		t += d; kalt -= d
		if flug:
			var z := boss.global_position + Vector3(0, 2.0, 0); global_position = global_position.move_toward(z, 17.0 * d); m.rotation.z -= d * 14
			if global_position.distance_to(z) < 0.9: boss.hit_boss(); return true
			return false
		if kalt <= 0 and m.get_instance_shader_parameter("icol") != Color.WHITE: m.set_instance_shader_parameter("icol", Color.WHITE)
		v.y -= 20 * d; global_position += Vector3(v.x, v.y, 0) * d; var g := boss.home.y + 0.75
		if global_position.y < g: global_position.y = g; v.y = 5.5 if kalt <= 0 and t < 6.5 else 0.0; v.x *= 0.8; if v.y > 0: Snd.sfx("tick", -8)
		if absf(global_position.x - boss.home.x) > boss.arena - 0.8: global_position.x = boss.home.x + signf(global_position.x - boss.home.x) * (boss.arena - 0.8); v.x = -v.x
		if kalt <= 0:
			m.rotation.z = sin(t * 30) * 0.12 * clampf(t - 3.0, 0.2, 2.0)
			for p in lvl.players: if p.alive() and t > 0.4 and p.global_position.distance_to(global_position - Vector3(0, 0.6, 0)) < 0.95: p.hurt(global_position)
			if t > 8.0: Snd.sfx("wecker", -4); Fx.poof(lvl, global_position, Color("ffe08a")); return true
		return false
class Zahn extends Entity:
	var boss: BossWelt
	func start(): add_to_group("interact"); radius = 3.2
	func near(p: Player, _r := 0.0) -> bool: return absf(p.global_position.x - boss.global_position.x) < 3.4 and p.global_position.y < boss.home.y + 3.0
	func can_use(p, _g) -> bool: return boss.state == "dizzy" and p.hero == 0
	func prompt(_g) -> String: return "Halten: Zahn ziehen"
	func begin(_p): boss.zug = 0.0; Snd.sfx("boss_roar", -6)
	func hold(p, d) -> bool:
		boss.zug += d; boss.s.lean = sin(boss.t * 30) * 0.08; boss.t = minf(boss.t, 3.0)
		if boss.zug > 1.1: Snd.sfx("pop"); var z := Mat.inst("knochen", boss.lvl, boss.global_position + Vector3(2.0 * boss.s.facing, 3.0, 0.5), 0.5); var tw := z.create_tween(); tw.tween_property(z, "position", p.global_position + Vector3(0, 4, 0), 0.5); tw.tween_callback(z.queue_free); boss.hit_boss(); return false
		return boss.state == "dizzy"
	func end(_p): boss.zug = 0.0
	func anim(_p) -> String: return "pull"

func build():
	dd = D[kind]; s = CreatureSprite.new(); add_child(s); s.setup(kind, dd.h); s.facing = -1; s.scale.x = -1; s.breathe = 0.7; s.position.y = dd.y; mid = dd.y + dd.h * 0.45
	schutz = Node3D.new(); add_child(schutz)
	match kind:
		"krake": 
			for i in 3: var e := Fx.emitter(schutz, Vector3(0, mid, 0.6), "p_smoke", Color(0.16, 0.10, 0.36, 0.95), 34, 1.8, {"add": false, "size": 3.0, "v0": 0.2, "v1": 1.0, "ball": 2.4, "grav": Vector3.ZERO, "fade": true}); e.local_coords = true; e.visibility_aabb = AABB(Vector3(-6, -6, -4), Vector3(12, 12, 8))
		"putzbot": var b := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 2.9; sm.height = 5.8; b.mesh = sm; b.position = Vector3(0, 2.4, 0.1); b.material_override = Mat.get_mat("bubble"); b.set_instance_shader_parameter("icol", Color("7ae8ff")); schutz.add_child(b)
func start():
	home = global_position; if lvl.flag(flag): _freund(); return
	add_to_group("smash"); add_to_group("hittable"); add_to_group("reveal")
	if kind == "trex": griff = Zahn.new(); griff.boss = self; griff.name = "Zahn"; add_child(griff)
func _freund(): state = "done"; schutz.visible = false; global_position = home + Vector3(6, 0, 0); s.breathe = 1.8
func on_respawn():
	if state not in ["wait", "done"]: _clear(); state = "wait"; global_position = home; hp = 3; s.lean = 0; _frei(); lvl.cam.zone = {}; Snd.music(lvl.music)
	if state != "done": lvl.hud.boss(-1)
func _frei():
	for b in walls: b.queue_free()
	walls = []
func _clear():
	for a in shots + waves + cols: if is_instance_valid(a.n): a.n.queue_free()
	for k in kids: if is_instance_valid(k): k.queue_free()
	shots = []; waves = []; cols = []; kids = []
func _to(n: String): state = n; t = 0
func _near() -> Player: var a: Player = lvl.players[0]; var b: Player = lvl.players[1]; return a if a.alive() and (not b.alive() or absf(a.global_position.x - global_position.x) < absf(b.global_position.x - global_position.x)) else b
func _wer(i: int) -> Player: var p: Player = lvl.players[i % 2]; return p if p.alive() else p.partner()
func _physics_process(d):
	if ed() or state == "done" or lvl.cut: return
	t += d; time += d; _dinge(d); var leicht: bool = Game.settings.easy
	match state:
		"wait": if lvl.players.all(func(p): return p.alive() and p.global_position.x > home.x - arena + 1.0): _intro()
		"idle":
			s.lean = 0; _move(d)
			if t > (1.7 if not leicht else 2.6): n_att += 1; _attack()
		"jump":
			vy -= 24 * d; global_position += Vector3(dir * 5.0, vy, 0) * d; global_position.x = clampf(global_position.x, home.x - arena + 2.2, home.x + arena - 2.2)
			if global_position.y <= home.y: global_position.y = home.y; vy = 0; _stomp(); _to("idle")
		"dizzy":
			s.lean = sin(t * 4) * 0.10; global_position.y = move_toward(global_position.y, home.y, d * 4)
			if t > (6.5 if not leicht else 10.0): _schutz(true); _to("idle"); _platz()
	if state in ["idle", "jump"] and (state != "idle" or t > 0.9 or n_att == 0):
		s.facing = signf(_near().global_position.x - global_position.x)
		for p in lvl.players: if p.alive() and absf(p.global_position.x - global_position.x) < hit_r * 0.75 and absf(p.global_position.y + 0.8 * p.gdir - global_position.y - mid) < dd.h * 0.42: p.hurt(global_position)
## Schiebt alle sanft weg, damit niemand beim Weiterkämpfen direkt am Boss klebt
func _platz(): for p in lvl.players: if p.alive() and absf(p.global_position.x - global_position.x) < 4.0: p.velocity = Vector3(signf(p.global_position.x - global_position.x + 0.01) * 11.0, 7.0 * p.gdir, 0); p.knock = 0.35
func _move(d):
	match kind:
		"krake": global_position.x = home.x + sin(time * 0.5) * (arena - 4.0); global_position.y = home.y + sin(time * 1.3) * 0.5
		"uhrmacher": global_position.x = home.x + sin(time * 0.6) * (arena - 3.0); global_position.y = home.y + sin(time * 1.7) * 0.4
		"putzbot": global_position.x = move_toward(global_position.x, home.x + sin(time * 0.35) * (arena - 3.5), d * 2.0); s.lean = sin(time * 6) * 0.03
		"kaiserin": global_position.x = home.x + sin(time * 0.4) * 3.0
	for i in kids.size(): var k: Teil = kids[i]; if k.art == "bonbon": var a := time * 1.5 + TAU * k.i / 4.0; k.global_position = global_position + Vector3(cos(a) * 3.0, mid + sin(a) * 2.0 * 0.9, 0.3)
func _intro():
	state = "intro"; Snd.music("boss"); lvl.cam.film_to(global_position + Vector3(-1.5, mid + 0.5, 0), 16, 0.1, 2.5)
	if not lvl.flag(flag + "_intro"): await lvl.say(_zeilen(dd.intro)); lvl.set_flag(flag + "_intro", true)
	lvl.cam.film_end(); lvl.cam.zone = {"pos": home + Vector3(0, 3.8, 0), "dist": 21.5, "w": 0.75}
	for x in [-1.0, 1.0]: var b := body(Vector3(1, 40, 4), Vector3.ZERO); b.top_level = true; b.global_position = home + Vector3(x * (arena + 0.5), 10, 0); walls.append(b)
	Snd.sfx("boss_roar"); lvl.cam.shake(0.4); lvl.hud.boss(hp, dd.name, kind); lvl.hud.hint(Zone.fill(dd.tipp), 8.0); _schutz(true); _to("idle")
func _zeilen(a: Array) -> Array:
	var o := []
	for l in a:
		if l[0].begins_with("hero"): o.append([l[0], l[1].get_slice(": ", 0), l[1].substr(l[1].find(": ") + 2), "talk_hero"])
		else: o.append([l[0], dd.name, l[1], dd.voice])
	return o
func _schutz(on: bool):
	guard = {"krake": 1, "trex": 4, "uhrmacher": 99, "kaiserin": 3, "putzbot": 4}[kind]; schutz.visible = on
	if on and kind == "kaiserin":
		for k in kids: if is_instance_valid(k): k.queue_free()
		kids = []
		for i in 4: var b := Teil.new(); b.art = "bonbon"; b.i = i; b.boss = self; lvl.add_child(b); kids.append(b)
## Angriffe -----------------------------------------------------------------
func _attack():
	s.hit(0.3); var a := n_att % 2; var k := 2 if hp > 1 else 3; _to("idle")
	match kind:
		"krake":
			if a == 1: for i in k: _col("tentakel", clampf(_wer(i).global_position.x + (i / 2) * 3.5, home.x - arena + 1, home.x + arena - 1), 0.35 * i)
			else: Snd.sfx("spit"); for i in k: _ball("orb", Vector2((_wer(i).global_position.x - global_position.x) * 0.45, randf_range(-2.0, 1.0)), 0.0, Color("3a1a7a"), 2.2)
		"trex":
			if a == 1: vy = 12.5; dir = signf(_near().global_position.x - global_position.x) * minf(1.0, absf(_near().global_position.x - global_position.x) / 5.0); Snd.sfx("boss_roar", -4); _to("jump")
			else: Snd.sfx("boss_roar"); lvl.cam.shake(0.4); for i in k: _col("brocken", clampf(_wer(i).global_position.x + (i / 2) * 3.0, home.x - arena + 1, home.x + arena - 1), 0.4 * i)
		"uhrmacher":
			if kids.size() < 3: Snd.sfx("wecker", -10); var b := Teil.new(); b.boss = self; lvl.add_child(b); b.global_position = global_position + Vector3(0, 1.0, 0.1); b.v = Vector2(clampf((_near().global_position.x - global_position.x) * 0.7, -6, 6), 4.0); b.reset_physics_interpolation(); kids.append(b)
			if a == 0 and hp < 3: _col("wecker", clampf(_near().global_position.x, home.x - arena + 1, home.x + arena - 1), 0.5)
			t = -1.2
		"kaiserin":
			if a == 1: Snd.sfx("roll"); for x in ([signf(_near().global_position.x - global_position.x)] if hp > 1 else [-1.0, 1.0]): _welle("kugel", x, 6.5)
			else: Snd.sfx("spit"); for i in k: _col("donut", clampf(_wer(i).global_position.x + (i / 2) * 2.6 * (1 if i % 2 else -1), home.x - arena + 1, home.x + arena - 1), 0.3 * i)
		"putzbot":
			var oben := a == 0; Snd.sfx("putz"); lvl.hud.hint("Achtung, er wischt %s!" % ("die DECKE" if oben else "den BODEN"), 1.6); for x in [-1.0, 1.0]: _welle("schaum", x, 6.0, oben, 1.1)
			t = -1.6
func _stomp(): Snd.sfx("boss_stomp"); lvl.cam.shake(0.5); s.hit(0.35); Fx.dust(self, global_position + Vector3(0, 0.1, 0.8), 26); for x in [-1.0, 1.0]: _welle("staub", x, 6.5)
func _welle(m: String, x: float, sp: float, oben := false, warten := 0.0):
	var n := Node3D.new(); lvl.add_child(n); var r := 0.9; n.global_position = home + Vector3(global_position.x - home.x + x * 1.8, decke if oben else 0.0, 0)
	if m == "kugel": Mat.inst("kugel", n, Vector3(0, 0.95, 0), 0.6)
	elif m == "schaum": var u := -1.0 if oben else 1.0; r = 1.1; Fx.emitter(n, Vector3(0, 0.6 * u, 0.2), "p_bubble", Color(0.85, 0.97, 1), 46, 0.8, {"add": false, "size": 0.9, "v0": 0.5, "v1": 2.0, "box": Vector3(0.7, 0.7, 0.8), "grav": Vector3(0, u, 0), "pre": 0.3}); Fx.emitter(n, Vector3(0, 0.5 * u, 0.1), "p_smoke", Color(0.8, 0.95, 1, 0.9), 20, 0.6, {"add": false, "size": 1.3, "v0": 0.2, "v1": 1.0, "box": Vector3(0.6, 0.4, 0.6), "grav": Vector3.ZERO, "pre": 0.3})
	else: Fx.emitter(n, Vector3(0, 0.3, 0.2), "p_smoke", Color(dd.col), 16, 0.4, {"add": false, "size": 1.0, "v0": 1.0, "v1": 2.5, "spread": 30.0, "pre": 0.0}); Fx.emitter(n, Vector3(0, 0.4, 0.3), "p_star", Color("ffe27a"), 6, 0.4, {"add": false, "size": 0.35, "v0": 1.0, "v1": 3.0, "pre": 0.0})
	waves.append({"n": n, "d": x, "l": -warten, "v": sp, "r": r, "oben": oben, "h": 1.5 if m == "kugel" else 0.85, "roll": m == "kugel"})
func _ball(m: String, v: Vector2, g: float, c: Color, sz := 1.0): var n := Mat.inst(m, lvl, Vector3.ZERO, sz); n.set_instance_shader_parameter("icol", c); n.global_position = global_position + Vector3(0, mid, 0.4); shots.append({"n": n, "v": v, "g": g, "l": 0.0})
func _col(m: String, x: float, warten: float):
	var n := Node3D.new(); lvl.add_child(n); n.global_position = Vector3(x, home.y, 0); var w := Mat.inst("plate", n, Vector3(0, 0.02, 0), 1.1); w.set_instance_shader_parameter("icol", Color("ff4a5a")); w.set_instance_shader_parameter("energy", 3.0); w.name = "Warnung"
	cols.append({"n": n, "m": m, "l": -warten, "o": null})
func _dinge(d):
	for a in shots.duplicate():
		a.v.y -= a.g * d; a.l += d; a.n.global_position += Vector3(a.v.x, a.v.y, 0) * d; var end: bool = a.l > 4.0 or absf(a.n.global_position.x - home.x) > arena
		for p in lvl.players: if p.alive() and p.global_position.distance_to(a.n.global_position - Vector3(0, 0.7, 0)) < 1.15: p.hurt(a.n.global_position); end = true
		if end: Fx.poof(lvl, a.n.global_position, Color(dd.col)); a.n.queue_free(); shots.erase(a)
	for w in waves.duplicate():
		w.l += d; if w.l < 0: continue
		w.n.global_position.x += w.d * w.v * d; if w.roll: w.n.get_child(0).rotation.z -= w.d * w.v * d / 0.93
		for p in lvl.players: if p.alive() and absf(p.global_position.x - w.n.global_position.x) < w.r and (absf(p.global_position.y - home.y - (decke if w.oben else 0.0)) < w.h) and (p.gdir < 0) == w.oben: p.hurt(w.n.global_position)
		if w.l > 4.0 or absf(w.n.global_position.x - home.x) > arena: w.n.queue_free(); waves.erase(w)
	for c in cols.duplicate():
		var v: float = c.l; c.l += d; if c.l < 0: continue
		var W: Node3D = c.n.get_child(0); W.visible = c.l < 0.95 and fmod(c.l, 0.2) < 0.13
		if v < 0.95 and c.l >= 0.95:
			c.o = Mat.inst(c.m, c.n, Vector3(0, -6.0 if c.m == "tentakel" else 12.0, 0), 1.0 if c.m != "brocken" else 0.7); Snd.sfx("whoosh" if c.m != "tentakel" else "schwimm")
		if c.o == null: continue
		var k: float = c.l - 0.95
		if c.m == "tentakel":
			c.o.position.y = lerpf(-6.0, 0.0, smoothstep(0.0, 0.18, k)) if k < 1.0 else lerpf(0.0, -6.5, smoothstep(1.0, 1.5, k)); c.o.rotation.z = sin(k * 9) * 0.08
			if k > 0.05 and k < 1.05: for p in lvl.players: if p.alive() and absf(p.global_position.x - c.n.global_position.x) < 0.95 and p.global_position.y < home.y + 5.2: p.hurt(c.n.global_position)
			if k > 1.5: c.n.queue_free(); cols.erase(c)
		else:
			c.o.position.y -= 19.0 * d; c.o.rotation.z += d * 4; var y: float = c.o.position.y
			for p in lvl.players: if p.alive() and absf(p.global_position.x - c.n.global_position.x) < 1.05 and absf(p.global_position.y + 0.8 - home.y - y) < 1.1: p.hurt(c.n.global_position)
			if y < 0.4: Fx.poof(lvl, c.n.global_position + Vector3(0, 0.5, 0.3), Color(dd.col)); Snd.sfx("crack", -8); lvl.cam.shake(0.15); c.n.queue_free(); cols.erase(c)
	for k in kids.duplicate(): if k.art == "wecker" and k.tick(d): kids.erase(k); k.queue_free()
## Schutz und Treffer --------------------------------------------------------
func reveal(): if kind == "krake" and state == "idle": treffer()
func spark(_p):
	if state == "dizzy": lvl.hud.hint(Zone.fill(dd.offen), 2.0); return
	if kind in ["trex", "putzbot"] and state in ["idle", "jump"]: s.flash(Color("8affea")); Snd.sfx("crystal", -4); treffer()
	elif kind == "krake" and state == "idle": lvl.hud.hint(Zone.fill("Die Funken verschwinden in der Tinte. Nimm das Zauberlicht {1:bumper}!"), 2.5)
func treffer():
	if state not in ["idle", "jump"]: return
	guard -= 1; s.hit(0.15)
	if guard > 0: return
	schutz.visible = false; vy = 0; Snd.sfx("pop"); Snd.sfx("stun"); Fx.burst(self, global_position + Vector3(0, mid, 1), "p_bubble" if kind != "trex" else "p_star", Color(dd.col).lightened(0.4), 40, 0.9, {"add": false, "size": 0.5, "v0": 3.0, "v1": 9.0, "damp": 4.0}); _to("dizzy"); lvl.hud.hint(Zone.fill(dd.offen), 3.0)
func smash(p):
	if state == "dizzy":
		if kind == "trex": lvl.hud.hint(Zone.fill("Nicht hauen! Vorsichtig am Zahn ziehen: {0:interact} halten."), 2.5); return
		hit_boss(); return
	if state in ["idle", "jump"] and dd.zu != "": Snd.sfx("bubble"); p.velocity = Vector3(signf(p.global_position.x - global_position.x) * 9, 5 * p.gdir, 0); p.knock = 0.2; lvl.hud.hint(dd.zu, 2.5)
func hit_boss():
	if state == "done": return
	hp -= 1; lvl.hud.boss(hp, dd.name, kind); Snd.sfx("punch"); Snd.sfx("boss_hurt"); s.flash(Color.WHITE); s.hit(0.5); lvl.cam.shake(0.5); s.lean = 0; Fx.burst(self, global_position + Vector3(0, mid + 1, 1), "p_star", Color("ffe27a"), 26, 1.0, {"add": false, "size": 0.5, "v0": 3.0, "v1": 9.0}); if lvl.players[Game.player_of(0)].alive(): lvl.players[Game.player_of(0)].pup.play("cheer", 0.7)
	if hp <= 0: _defeat(); return
	_schutz(true); _to("idle"); t = -1.0; _platz()
func _defeat():
	state = "done"; _clear(); remove_from_group("smash"); remove_from_group("hittable"); lvl.hud.boss(-1); schutz.visible = false; Snd.music(lvl.music); for p in lvl.players: if p.op: p.release()
	for p in lvl.players: p.velocity.x = 0; if not p.alive(): p.global_position = p.partner().global_position; p.pop()
	for p in lvl.players: if p.gdir < 0: p.flip()
	await lvl.wait(0.8); lvl.cam.film_to(global_position + Vector3(0, mid + 0.4, 0), 15, 0.1, 2.5); s.hit(0.4)
	await lvl.say(_zeilen(dd.outro)); var top: float = dd.y + dd.top; var sh := Mat.inst("shard", self, Vector3(0, top, 0.4), 0.9); light(Color("8affff"), 3.0, 8.0, Vector3(0, top, 1)); Snd.sfx("pop"); create_tween().tween_property(sh, "position", Vector3(0, top + 1.0, 0.4), 0.8).set_trans(Tween.TRANS_BACK); await lvl.wait(1.0)
	Fx.confetti(self, sh.global_position); Snd.sfx("star"); create_tween().tween_property(sh, "scale", Vector3.ZERO, 0.4); for k in dd.kost: Game.unlock_costume(k)
	Game.erfolg(dd.erfolg); Game.card(dd.karte); if not Game.data.artefakte.has("splitter_" + kind): Game.data.artefakte.append("splitter_" + kind)
	Game.toast.emit("Sternsplitter erhalten!", "stern"); lvl.cam.film_end(); lvl.cam.zone = {}; _frei(); lvl.set_flag(flag, true, true); Game.save(); s.breathe = 2.0; s.lean = 0
