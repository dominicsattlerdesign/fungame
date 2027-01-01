@tool
class_name BossWelt extends Entity
## Alle sechs Bosse. Immer gleich aufgebaut: Angriffen ausweichen -> Ida knackt den Schutz -> Theo ist dran. Fünf Runden in drei Phasen
## (leichter Modus: drei), jede Phase schneller und mit neuen Angriffen. Danach verwandelt sich der Boss sichtbar (<name>_froh.png) und wird ein Freund.
@export_enum("koenig", "krake", "trex", "uhrmacher", "kaiserin", "putzbot") var kind := "krake"
@export var arena := 11.0
@export var flag := "boss"
@export var decke := 7.0        ## Höhe der Decke (nur Putzroboter)
const D := {
 "koenig": {"name": "König Grummelpilz", "h": 5.0, "voice": "talk_king", "y": 0.0, "karte": "koenig", "kost": ["m4", "l4"], "erfolg": "koenig", "top": 5.0, "col": "d8b0ff", "helfer": "pilz", "freunde": [["igel", 1.35, -3.6], ["pilz", 1.1, 3.0], ["frosch", 1.3, 4.6]],
  "intro": [["koenig", "GRUMMEL! Wer trampelt da auf meinem Moos herum?!"], ["hero0", "Theo: Wir brauchen den Sternsplitter in deiner Krone, damit wir das Portal reparieren können!"], ["koenig", "Der gehört MIR! Seit er mir auf den Kopf gefallen ist, hab ich Kopfweh und miese Laune! GRUMMEL!"], ["hero1", "Ida: Theo, sein Schild ist aus Magie! Ich zerplatze ihn mit meinen Funken. Dann bist du dran!"]],
  "tipp": "Ida: Zauberfunken {1:attack} auf den Schild!  Theo: danach draufhauen {0:attack}!", "zu": "Boing! Der Schild federt. Ida muss ihn erst zerplatzen!", "offen": "Der Schild ist weg! Theo, jetzt du!", "wut": ["GRUMMEL! Pilze, kommt mir zu Hilfe!", "GRRRUMMEL! Jetzt hüpf ich, bis der Wald wackelt!"],
  "outro": [["koenig", "Autsch! Oh … Moment mal. Mein Kopfweh ist weg! Der Splitter hat die ganze Zeit gepikst!"], ["froh", "Ich … ich bin ja gar nicht grummelig! Ich bin KITZELIG! Hihihi! Danke, ihr zwei!"], ["hero1", "Ida: Dürfen wir den Splitter mitnehmen? Damit können wir das Portal reparieren."], ["froh", "Aber klar! Und diese königlichen Kostüme schenke ich euch dazu. Ihr seid ab jetzt meine Ehrenpilze!"]],
  "danke": "Hihihi! Seht ihr die Blumen auf meinem Hut? Die sind heute Morgen gewachsen. Vor lauter guter Laune!"},
 "krake": {"name": "Krakovius", "h": 5.4, "voice": "talk_krake", "y": 1.4, "karte": "krake", "kost": ["m5", "l5"], "erfolg": "krake", "top": 5.4, "col": "4a3a9a", "helfer": "kugelfisch", "freunde": [["qualle", 2.1, 4.2]],
  "wut": ["Ohhh, mein HERZ! Ihr müsst alle mitweinen!", "Jetzt singe ich die LETZTE Strophe! Die ist die traurigste!"],
  "danke": "Quirina und ich singen jetzt im Duett! Sie summt, ich gluckse. Wollt ihr zuhören? Es hat nur vierzig Strophen!",
  "intro": [["krake", "Ooooh Mondfee, Mondfee mein! Du leuchtest so schön … und du antwortest NIE!"], ["hero0", "Theo: Äh. Er singt einen Leuchtturm an."], ["krake", "WER STÖRT MEIN LIEBESLIED?! Vor Kummer mach ich gleich alles voll Tinte!"], ["hero1", "Ida: Mein Zauberlicht vertreibt die Tinte. Und dann, Theo … kitzeln!"]],
  "tipp": "Ida: Zauberlicht {1:bumper} vertreibt die Tinte!  Theo: danach kitzeln {0:attack}!", "zu": "Alles voll Tinte! Ida muss sie mit dem Zauberlicht vertreiben.", "offen": "Die Tinte ist weg! Theo, kitzeln!",
  "outro": [["krake", "Hihihi! Aufhören! Acht Arme, und alle kitzelig!"], ["hero1", "Ida: Krakovius, die Mondfee ist ein Leuchtturm. Aber die Qualle Quirina da drüben, die winkt dir schon die ganze Zeit!"], ["froh", "Quirina?! Oh. OH! Sie leuchtet ja AUCH! Schnell, wie sieht meine Fliege aus?"], ["froh", "Nehmt diesen glitzernden Splitter. Ich wollte ihn der Mondfee schenken. Und das hier dazu!"]]},
 "trex": {"name": "Rexi Rumpelzahn", "h": 5.6, "voice": "talk_trex", "y": 0.0, "karte": "trex", "kost": ["m6", "l6"], "erfolg": "trex", "top": 5.0, "col": "ffb45a", "helfer": "raptor", "freunde": [["trike", 1.9, -4.6], ["raptor", 1.5, 4.4]],
  "wut": ["AUAAA! Jetzt wackelt auch noch der ANDERE Zahn!", "ROAAAR! Das tut so weh, ich muss HÜPFEN!"],
  "danke": "Pfffiiit! Hört ihr? Ich kann jetscht pfeifen! Und Trixi hat mir eine weiche Banane gebracht. Die Zahnfee war auch schon da!",
  "intro": [["trex", "AUAAAA! Mein Zahn! Mein ZAHN! ROAAAR!"], ["hero0", "Theo: Der hat ja riesige Zähne! Und einer wackelt!"], ["trex", "Ich bin erst sechs! Alle meine Milchzähne gehen raus, und das tut WEEEH! Bleibt weg!"], ["hero1", "Ida: Wir helfen dir! Meine Funken lockern den Zahn. Theo zieht ihn dann ganz schnell raus!"]],
  "tipp": "Ida: Funken {1:attack} lockern den Zahn!  Theo: am Zahn ziehen {0:interact} (halten)!", "zu": "Der Zahn sitzt noch fest! Ida muss ihn mit Funken lockern.", "offen": "Der Zahn wackelt! Theo, hingehen und {0:interact} halten!",
  "outro": [["froh", "… Oh. Es tut gar nicht mehr weh! Ich hab eine LÜCKE! Schaut mal! Schschön, oder?"], ["hero0", "Theo: Ich hab auch eine Zahnlücke! Da kann man super durchpfeifen."], ["froh", "Pfffiiit! Hihi! Hier, der Glitzerschplitter hat zwischen meinen Zähnen gesteckt. Und Koschtüme schenk ich euch auch!"]]},
 "uhrmacher": {"name": "Meister Tickotack", "h": 4.6, "voice": "talk_uhr", "y": 3.6, "karte": "uhrmacher", "kost": ["m7", "l7"], "erfolg": "uhrmacher", "top": 4.4, "col": "ffd35a", "helfer": "uhrvogel", "freunde": [["hamster", 1.2, -3.6], ["schaf", 1.3, 3.6]],
  "wut": ["Fünf vor zwölf! Oder zwölf vor fünf? Mehr Wecker!", "Die Zeit RENNT! Und ich renne hinterher!"],
  "danke": "Heute ist … Moment, das steht auf meinem Zettel: Heute ist ein schöner Tag! Turbo Hamsterle und ich machen jetzt sogar Pausen.",
  "intro": [["uhrmacher", "Zu spät! Zu früh! Welcher Tag ist heute? Und wo ist meine Brille?"], ["hero1", "Ida: Auf deiner Nase! Das kommt mir irgendwie bekannt vor …"], ["uhrmacher", "Ruhe! Ich habe den goldenen Zeitsplitter verlegt, und jetzt klingeln ALLE Wecker! ALLE!"], ["hero0", "Theo: Er wirft mit Weckern! Ida, frier sie ein, dann kicke ich sie zurück!"]],
  "tipp": "Ida: Wecker einfrieren {1:attack}!  Theo: gefrorene Wecker zurückschlagen {0:attack}!", "zu": "", "offen": "",
  "outro": [["uhrmacher", "Ding, dong … Moment. Der letzte Wecker hat etwas aufgeweckt: meine ERINNERUNG!"], ["froh", "Der Splitter steckt in meiner Taschenuhr! Damit ich ihn nicht vergesse! Haha! Hab ich dann vergessen."], ["hero1", "Ida: Schreib dir doch einen Zettel!"], ["froh", "Gute Idee! Wo ist mein Stift? … Hinter dem Ohr. Nehmt den Splitter und diese Festkleidung, ihr Pünktlichen!"]]},
 "kaiserin": {"name": "Kaiserin Karies-Schreck", "h": 5.2, "voice": "talk_kaiserin", "y": 0.0, "karte": "kaiserin", "kost": ["m8", "l8"], "erfolg": "kaiserin", "top": 5.2, "col": "ff8ac8", "helfer": "gummi", "freunde": [["lebkuchen", 1.8, -4.4], ["muffin", 1.2, 4.0], ["gummi", 1.2, 5.3]],
  "wut": ["Majestätsbeleidigung! Gummibären, zu mir!", "Jetzt gibt es DREIFACHE Torte! Auf euren Kopf!"],
  "danke": "Schrubb, schrubb, blitz! Seht ihr, wie mein Zahn funkelt? Und stellt euch vor: So ein Apfel KNACKT ja beim Essen!",
  "intro": [["kaiserin", "HALT! In meinem Reich gibt es zum Frühstück Torte, mittags Torte und abends DOPPELTE Torte!"], ["hero0", "Theo: Klingt super! … Und Zähneputzen?"], ["kaiserin", "Zähne-WAS? Dieses Wort ist VERBOTEN! Seitdem hab ich Bauchweh, und niemand darf es wissen!"], ["hero1", "Ida: Ihre Bonbons kreisen wie ein Schild. Ich schieße sie weg, dann bist du dran, Theo!"]],
  "tipp": "Ida: die kreisenden Bonbons abschießen {1:attack}!  Theo: danach Krone wackeln lassen {0:attack}!", "zu": "Die Bonbons schützen sie! Ida muss sie erst abschießen.", "offen": "Keine Bonbons mehr! Theo, jetzt!",
  "outro": [["kaiserin", "Oh nein, meine Krone! … Hm. Ohne die ist mein Kopf ja ganz leicht."], ["hero1", "Ida: Ein Stück Torte ist toll. Aber mit einem Apfel, viel Wasser und Zähneputzen geht das Bauchweh weg."], ["froh", "Wirklich? Na schön! Neues Gesetz: Torte am SONNTAG. Und jeden Abend großes Kaiser-Zähneputzen! Mit Musik!"], ["froh", "Dieser Splitter war mein liebster Kuchenstreusel. Er gehört euch! Und zieht euch etwas Hübsches an."]]},
 "putzbot": {"name": "Wischbert 3000", "h": 4.6, "voice": "talk_bot", "y": 0.0, "karte": "putzbot", "kost": ["m9", "l9"], "erfolg": "putzbot", "top": 4.6, "col": "7ae8ff", "helfer": "drohne", "freunde": [["mondmaus", 1.6, -3.6], ["alien", 1.7, 3.8]],
  "wut": ["SCHMUTZ GEFUNDEN. PUTZSTUFE ZWEI. BOOST.", "PUTZSTUFE DREI. ALLES WIRD GEWISCHT. ALLES."],
  "danke": "PIEP! FREUNDE GEZÄHLT: EINS. ZWEI. DREI. VIER! SPEICHER FAST VOLL VOR FREUDE. WISCHEN JETZT NUR NOCH MIT MUSIK.",
  "intro": [["putzbot", "PIEP. FUSSABDRUCK ERKANNT. ALLE SIND WEGGEFLOGEN. NUR DER SCHMUTZ IST GEBLIEBEN. ICH PUTZE. SEIT 4 000 TAGEN."], ["hero1", "Ida: Der Arme. Er ist ganz allein hier oben."], ["putzbot", "ALLEIN? WORT UNBEKANNT. BITTE HALTEN SIE STILL. SIE WERDEN JETZT GEWISCHT."], ["hero0", "Theo: Erst wischt er den Boden, dann die Decke! Wechselt die Seite! Ida, triff die Antenne!"]],
  "tipp": "Weicht den Schaumwellen aus: Boden oder Decke!  Ida: Funken auf den Roboter {1:attack}!  Theo: danach {0:attack}!", "zu": "Sein Putzschild ist noch an! Ida muss mit Funken auf ihn schießen.", "offen": "Sein Schild ist aus! Theo, drück den Freunde-Knopf!",
  "outro": [["froh", "PIEP … KNOPF GEDRÜCKT. NEUES PROGRAMM: FREUNDE. LADE … LADE … OH! DAS KRIBBELT IM KABEL!"], ["hero1", "Ida: Komm doch mit! In allen Welten gibt es viel zu putzen. Und viele, die sich über dich freuen."], ["froh", "ICH DARF … MIT? *SCHNIEF* DAS IST NUR WISCHWASSER. IN MEINEM AUGE."], ["froh", "DAS HIER IST DER LETZTE SPLITTER. ICH HABE IHN JEDEN TAG POLIERT. FÜR EUCH."]]}}
var s: CreatureSprite
var hit_r := 1.9
var mid := 2.2
var hp := 5
var hpmax := 5
var spruenge := 0                ## noch folgende Sprünge einer Sprungkette
var gruppe: Array = []          ## kleine Helfer
var freund: Npc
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
var bonbons := 4
var gnade := 0                    ## nach jedem gemeinsamen Scheitern hält der Schutz etwas weniger aus
var hart := 0                   ## so viele Angriffe lang ist der Schutz noch golden und unverwundbar: erst ausweichen!
var gold: MeshInstance3D

## Teile, die Ida treffen oder Theo schlagen kann (Wecker, kreisende Bonbons)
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
		if art == "bonbon" and boss.hart > 0: boss._klirr(); return
		if art == "bonbon": Snd.sfx("pop"); Snd.sfx("crystal", -6); Fx.burst(boss.lvl, global_position, "p_star", Color("ffd0f0"), 14, 0.6, {"size": 0.35, "v0": 2.0, "v1": 6.0}); boss.kids.erase(self); queue_free(); boss.treffer(); return
		if flug: return
		kalt = 6.0; v = Vector2(0, v.y); Snd.sfx("crystal"); m.set_instance_shader_parameter("icol", Color(0.5, 0.9, 1.6)); Fx.burst(self, global_position, "p_flake", Color("c8f4ff"), 16, 0.8, {"add": false, "size": 0.35, "v0": 1.0, "v1": 3.0}); lvl.hud.hint("Gefroren! Theo, schlag den Wecker zurück!", 2.0)
	func smash(p):
		if art != "wecker" or flug: return
		if kalt <= 0: v = Vector2(signf(global_position.x - p.global_position.x) * 5.0, 7.0); Snd.sfx("bubble"); lvl.hud.hint("Der klingelt zu wild! Ida, erst einfrieren!", 2.0); return
		flug = true; Snd.sfx("punch"); Snd.sfx("whoosh")
	func tick(d: float) -> bool:   # true = fertig
		t += d; kalt -= d
		if flug:
			var z := boss.global_position + Vector3(0, 2.0, 0); global_position = global_position.move_toward(z, 17.0 * d); m.rotation.z -= d * 14
			if global_position.distance_to(z) < (0.9 if boss.hart <= 0 else 3.0):
				if boss.hart > 0: boss._klirr(); Fx.poof(lvl, global_position, Color("ffe08a"))
				else: boss.hit_boss()
				return true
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
	gold = MeshInstance3D.new(); var gs := SphereMesh.new(); gs.radius = dd.h * 0.62; gs.height = dd.h * 1.24; gold.mesh = gs; gold.position = Vector3(0, mid, 0.15); gold.material_override = Mat.get_mat("bubble"); gold.set_instance_shader_parameter("icol", Color("ffc21a")); gold.visible = false; add_child(gold); Fx.emitter(gold, Vector3.ZERO, "p_spark", Color("ffcf3a"), 26, 1.0, {"size": 0.5, "v0": 0.1, "v1": 0.6, "grav": Vector3(0, 0.6, 0), "ball": dd.h * 0.6})
	match kind:
		"krake": 
			for i in 3: var e := Fx.emitter(schutz, Vector3(0, mid, 0.6), "p_smoke", Color(0.16, 0.10, 0.36, 0.95), 34, 1.8, {"add": false, "size": 3.0, "v0": 0.2, "v1": 1.0, "ball": 2.4, "grav": Vector3.ZERO, "fade": true}); e.local_coords = true; e.visibility_aabb = AABB(Vector3(-6, -6, -4), Vector3(12, 12, 8))
		"putzbot", "koenig": var b := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 2.9; sm.height = 5.8; b.mesh = sm; b.position = Vector3(0, 2.4, 0.1); b.material_override = Mat.get_mat("bubble"); b.set_instance_shader_parameter("icol", Color("7ae8ff" if kind == "putzbot" else "c06aff")); schutz.add_child(b)
func start():
	home = global_position; hpmax = 3 if Game.settings.easy else 5; hp = hpmax; if lvl.flag(flag): _freund(); return
	add_to_group("smash"); add_to_group("hittable"); add_to_group("reveal")
	if kind == "trex": griff = Zahn.new(); griff.boss = self; griff.name = "Zahn"; add_child(griff)
func _freund(): state = "done"; global_position = home + Vector3(5, 0, 0); _froh()
## Der geheilte Boss: neues Bild, Freunde drumherum, man kann mit ihm reden
func _froh():
	schutz.visible = false; gold.visible = false; s.visible = false; global_position.y = home.y; freund = Npc.new(); freund.sprite = kind + "_froh"; freund.who = dd.name; freund.height = dd.h; freund.voice = dd.voice; freund.lines = dd.danke; freund.faces_left = true; freund.name = "Freund"; add_child(freund); freund.position.y = minf(dd.y, 0.5); freund.radius = 3.2; freund.s.breathe = 2.2; freund.bub.visible = false
	Fx.emitter(self, Vector3(0, dd.h * 0.6, 0.5), "p_star", Color("ff9ac8"), 7, 2.4, {"add": false, "size": 0.42, "v0": 0.5, "v1": 1.3, "dir": Vector3.UP, "spread": 50.0, "grav": Vector3(0, 0.3, 0), "ball": 1.8})
	for a in dd.freunde: var c := CreatureSprite.new(); add_child(c); c.setup(a[0], a[1]); c.position = Vector3(a[2], 0.9 if a[0] == "qualle" else 0.0, -0.7); c.facing = -signf(a[2]); c.scale.x = c.facing; c.breathe = 2.4; freunde.append(c)
var freunde: Array = []
func _feiern(d):   # alle hüpfen vor Freude
	time += d; for i in freunde.size(): var k := fmod(time * 0.55 + i * 0.37, 1.0); freunde[i].q.position.y = maxf(0, sin(k * TAU)) * 0.55; if k < d: freunde[i].hit(0.25)
	if freund and not freund.talking: var k := fmod(time * 0.28, 1.0); freund.s.q.position.y = maxf(0, sin(k * TAU * 2)) * 0.35 if k < 0.5 else 0.0; freund.s.lean = sin(time * 2.2) * 0.05
func _phase() -> int: return 1 if hp > hpmax - 2 and hpmax > 3 or hp == hpmax else (2 if hp > 1 or hpmax == 3 else 3)
## Nach einem Neustart geht es am Anfang der aktuellen Phase weiter, nicht ganz von vorn
func on_respawn():
	if state not in ["wait", "done"]: gnade = mini(gnade + 1, 3); _clear(); state = "wait"; global_position = home; hp = hpmax if _phase() == 1 else (hpmax - 2 if _phase() == 2 and hpmax > 3 else hp); s.lean = 0; vy = 0; _frei(); lvl.cam.zone = {}; Snd.music(lvl.music)
	if state != "done": lvl.hud.boss(-1)
func _frei():
	for b in walls: b.queue_free()
	walls = []
func _clear():
	for a in shots + waves + cols: if is_instance_valid(a.n): a.n.queue_free()
	for k in kids + gruppe: if is_instance_valid(k): k.queue_free()
	shots = []; waves = []; cols = []; kids = []; gruppe = []; spruenge = 0
func _to(n: String): state = n; t = 0
func _near() -> Player: var a: Player = lvl.players[0]; var b: Player = lvl.players[1]; return a if a.alive() and (not b.alive() or absf(a.global_position.x - global_position.x) < absf(b.global_position.x - global_position.x)) else b
func _wer(i: int) -> Player: var p: Player = lvl.players[i % 2]; return p if p.alive() else p.partner()
func _physics_process(d):
	if ed(): return
	if state == "done": _feiern(d); return
	if lvl.cut: return
	t += d; time += d; _dinge(d); var leicht: bool = Game.settings.easy; var ph := _phase()
	match state:
		"wait": if lvl.players.all(func(p): return p.alive() and p.global_position.x > home.x - arena + 1.0): _intro()
		"idle":
			s.lean = 0; _move(d)
			if t > ([1.45, 1.15, 0.85][ph - 1] if not leicht else 2.5): n_att += 1; _attack()
		"jump":
			vy -= 24 * d; global_position += Vector3(dir * 5.0, vy, 0) * d; global_position.x = clampf(global_position.x, home.x - arena + 2.2, home.x + arena - 2.2)
			if global_position.y <= home.y: global_position.y = home.y; vy = 0; _stomp(); _to("idle"); if spruenge > 0: spruenge -= 1; _sprung()
		"dizzy":
			s.lean = sin(t * 4) * 0.10; global_position.y = move_toward(global_position.y, home.y, d * 4)
			if t > ([5.2, 4.6, 4.2][ph - 1] if not leicht else 9.0): _schutz(true); _to("idle"); _platz()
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
	for i in kids.size(): var k: Teil = kids[i]; if k.art == "bonbon": var a := time * 1.5 + TAU * k.i / float(bonbons); k.global_position = global_position + Vector3(cos(a) * 3.0, mid - 0.3 + sin(a) * 1.25, 0.3)
func _intro():
	state = "intro"; Snd.music("boss"); lvl.cam.film_to(global_position + Vector3(-1.5, mid + 0.5, 0), 16, 0.1, 2.5)
	if not lvl.flag(flag + "_intro"): await lvl.say(_zeilen(dd.intro)); lvl.set_flag(flag + "_intro", true)
	lvl.cam.film_end(); lvl.cam.zone = {"pos": home + Vector3(0, 3.8, 0), "dist": 21.5, "w": 0.75}
	for x in [-1.0, 1.0]: var b := body(Vector3(1, 40, 4), Vector3.ZERO); b.top_level = true; b.global_position = home + Vector3(x * (arena + 0.5), 10, 0); walls.append(b)
	Snd.sfx("boss_roar"); lvl.cam.shake(0.4); lvl.hud.boss(hp, dd.name, kind, hpmax); lvl.hud.hint(Zone.fill(dd.tipp), 8.0); _schutz(true); _to("idle")
func _zeilen(a: Array) -> Array:
	var o := []
	for l in a:
		if l[0].begins_with("hero"): o.append([l[0], l[1].get_slice(": ", 0), l[1].substr(l[1].find(": ") + 2), "talk_hero"])
		else: o.append([kind + "_froh" if l[0] == "froh" else l[0], dd.name, l[1], dd.voice])
	return o
func _schutz(on: bool):
	var ph := _phase() if not Game.settings.easy else 0; bonbons = maxi(2, mini(3 + ph, 5) - 1 - gnade) if ph > 0 else 3; hart = ([0, 1, 2, 2][ph] if kind != "kaiserin" else mini(ph, 1)) if on else 0; gold.visible = hart > 0; guard = {"koenig": 2 + ph, "krake": [1, 2, 2, 3][ph], "trex": 3 + ph, "uhrmacher": 99, "kaiserin": bonbons, "putzbot": 4 + ph}[kind]; if kind not in ["uhrmacher", "kaiserin"]: guard = maxi(1, guard - gnade)
	schutz.visible = on
	if on and kind == "kaiserin":
		for k in kids: if is_instance_valid(k): k.queue_free()
		kids = []
		for i in bonbons: var b := Teil.new(); b.art = "bonbon"; b.i = i; b.boss = self; lvl.add_child(b); kids.append(b)
## Angriffe -----------------------------------------------------------------
## Phase 1: einzelne Angriffe. Phase 2: mehr davon, dazu ganze Reihen mit Lücke. Phase 3: Ketten und Kombinationen.
func _attack():
	hart -= 1; if hart <= 0 and gold.visible: _weich()
	s.hit(0.3); var ph := _phase(); var leicht: bool = Game.settings.easy; var a := n_att % (2 if ph == 1 else 3); _to("idle")
	match kind:
		"koenig":
			if a == 1: spruenge = ph - 1; _sprung()
			elif a == 0:
				Snd.sfx("spit"); for i in 2 + ph: _ball("mush_red", Vector2(randf_range(-7.5, 7.5) if i > 1 else (_wer(i).global_position.x - global_position.x) / 1.35, 9.0 + i), 15.0, Color.WHITE, 0.9)
				t = -0.5
			else: _reihe("mush_red")
		"krake":
			if a == 1: for i in 1 + ph: _col("tentakel", _grenze(_wer(i).global_position.x + (i / 2) * 3.5), 0.35 * i)
			elif a == 0: Snd.sfx("spit"); for i in 1 + ph: _ball("orb", Vector2((_wer(i).global_position.x - global_position.x) * 0.5, clampf((_wer(i).global_position.y - global_position.y - mid) * 0.5, -2.5, 2.5)), 0.0, Color("3a1a7a"), 2.2)
			else: _reihe("tentakel")
		"trex":
			if a == 1: spruenge = ph - 1; _sprung()
			elif a == 0: Snd.sfx("boss_roar"); lvl.cam.shake(0.4); for i in 1 + ph: _col("brocken", _grenze(_wer(i).global_position.x + (i / 2) * 3.0), 0.4 * i)
			else: _reihe("brocken")
		"uhrmacher":
			for i in 1 if ph < 3 else 2:
				if kids.size() < 2 + mini(ph, 2): Snd.sfx("wecker", -10); var b := Teil.new(); b.boss = self; lvl.add_child(b); b.global_position = global_position + Vector3(0, 1.0, 0.1); b.v = Vector2(clampf((_wer(i).global_position.x - global_position.x) * 0.7, -6, 6), 4.0); b.reset_physics_interpolation(); kids.append(b)
			if a == 0 and hp < hpmax: for i in ph: _col("wecker", _grenze(_wer(i).global_position.x), 0.5 + 0.4 * i)
			elif a == 1 and ph > 1: Snd.sfx("roll"); _welle("zahnrad", -1.0, 6.0, false, 0.5); _welle("zahnrad", 1.0, 6.0, false, 0.5)
			elif a == 2 and ph == 3: _reihe("wecker")
			t = -1.0 if not leicht else -1.4
		"kaiserin":
			if a == 1:
				Snd.sfx("roll"); for x in ([signf(_near().global_position.x - global_position.x)] if ph == 1 else [-1.0, 1.0]): _welle("kugel", x, 6.5); if ph == 3 and x == signf(_near().global_position.x - global_position.x): _welle("kugel", x, 6.5, false, 1.1)
			elif a == 0: Snd.sfx("spit"); for i in 1 + ph: _col("donut", _grenze(_wer(i).global_position.x + (i / 2) * 2.6 * (1 if i % 2 else -1)), 0.3 * i)
			else: _reihe("donut")
		"putzbot":
			if a == 2: _reihe("orb"); return
			var oben := n_att % 2 == 0; var w: PackedStringArray = []; Snd.sfx("putz")
			for i in ph: var o := oben if i % 2 == 0 else not oben; w.append("DECKE" if o else "BODEN"); for x in [-1.0, 1.0]: _welle("schaum", x, 6.0 + 0.5 * ph, o, 1.1 + i * 1.9)
			lvl.hud.hint("Achtung, er wischt: " + ", dann ".join(w) + "!", 1.6 + ph); t = -1.3 * ph
func _weich(): gold.visible = false; Snd.sfx("pop", -4); Fx.burst(self, global_position + Vector3(0, mid, 1), "p_spark", Color("ffd23f"), 22, 0.6, {"size": 0.45, "v0": 3.0, "v1": 8.0, "damp": 3.0}); lvl.hud.hint("Der goldene Schutz ist weg! Jetzt!", 2.0)
func _klirr(): Snd.sfx("bubble", -3); gold.scale = Vector3.ONE * 1.08; create_tween().tween_property(gold, "scale", Vector3.ONE, 0.25); lvl.hud.hint("Goldener Schutz! Weicht erst seinem Angriff aus.", 2.0)
func _grenze(x: float) -> float: return clampf(x, home.x - arena + 1, home.x + arena - 1)
func _sprung():
	vy = 12.5; var q := _near() if spruenge % 2 == 0 else _near().partner(); if not q.alive(): q = _near()
	var dx := q.global_position.x - global_position.x; dir = signf(dx) * minf(1.0, absf(dx) / 5.0); Snd.sfx("boss_roar", -6); s.hit(-0.25); _to("jump")
## Warnkreise über die ganze Arena, nur eine oder zwei Lücken sind sicher
func _reihe(m: String):
	Snd.sfx("boss_roar", -5); lvl.hud.hint("Schnell! Stellt euch in die Lücke!", 1.6); var ph := _phase(); var l: Array = [_grenze(_wer(n_att).global_position.x + [-5.0, 5.0, -3.5, 3.5][randi() % 4])]; if ph < 3 or Game.settings.easy: l.append(_grenze(home.x * 2.0 - l[0]))
	var x := home.x - arena + 1.2
	while x < home.x + arena - 0.5:
		if l.all(func(q): return absf(q - x) > 2.7): _col(m, x, 0.55)
		x += 2.3
	t = -1.9
## Kleine Helfer beim Phasenwechsel
func _helfer(n: int):
	for i in n:
		var e := Enemy.new(); e.kind = dd.helfer; e.range_ = 4.0; e.position = home + Vector3((arena - 4.5) * (1 if i % 2 == 0 else -1), 0.0 if Enemy.ART[dd.helfer][0] in ["geh", "hopp"] else 2.6, 0); lvl.add_child(e); gruppe.append(e); Fx.poof(lvl, e.global_position + Vector3(0, 0.8, 0.3))
func _stomp(): Snd.sfx("boss_stomp"); lvl.cam.shake(0.5); s.hit(0.35); Fx.dust(self, global_position + Vector3(0, 0.1, 0.8), 26); for x in [-1.0, 1.0]: _welle("staub", x, 6.5)
func _welle(m: String, x: float, sp: float, oben := false, warten := 0.0):
	var n := Node3D.new(); lvl.add_child(n); var r := 0.9; n.global_position = home + Vector3(global_position.x - home.x + x * 1.8, decke if oben else 0.0, 0)
	if m == "kugel": Mat.inst("kugel", n, Vector3(0, 0.95, 0), 0.6)
	elif m == "zahnrad": Mat.inst("zahnrad_kupfer", n, Vector3(0, 0.9, 0.2), 0.62)
	elif m == "schaum": var u := -1.0 if oben else 1.0; r = 1.1; Fx.emitter(n, Vector3(0, 0.6 * u, 0.2), "p_bubble", Color(0.85, 0.97, 1), 46, 0.8, {"add": false, "size": 0.9, "v0": 0.5, "v1": 2.0, "box": Vector3(0.7, 0.7, 0.8), "grav": Vector3(0, u, 0), "pre": 0.3}); Fx.emitter(n, Vector3(0, 0.5 * u, 0.1), "p_smoke", Color(0.8, 0.95, 1, 0.9), 20, 0.6, {"add": false, "size": 1.3, "v0": 0.2, "v1": 1.0, "box": Vector3(0.6, 0.4, 0.6), "grav": Vector3.ZERO, "pre": 0.3})
	else: Fx.emitter(n, Vector3(0, 0.3, 0.2), "p_smoke", Color(dd.col), 16, 0.4, {"add": false, "size": 1.0, "v0": 1.0, "v1": 2.5, "spread": 30.0, "pre": 0.0}); Fx.emitter(n, Vector3(0, 0.4, 0.3), "p_star", Color("ffe27a"), 6, 0.4, {"add": false, "size": 0.35, "v0": 1.0, "v1": 3.0, "pre": 0.0})
	waves.append({"n": n, "d": x, "l": -warten, "v": sp, "r": r, "oben": oben, "h": 1.5 if m in ["kugel", "zahnrad"] else 0.85, "roll": m in ["kugel", "zahnrad"]})
func _ball(m: String, v: Vector2, g: float, c: Color, sz := 1.0): var n := Mat.inst(m, lvl, Vector3.ZERO, sz); n.set_instance_shader_parameter("icol", c); n.global_position = global_position + Vector3(0, mid, 0.4); shots.append({"n": n, "v": v, "g": g, "l": 0.0})
func _col(m: String, x: float, warten: float):
	var n := Node3D.new(); lvl.add_child(n); n.global_position = Vector3(x, home.y, 0); var w := Mat.inst("plate", n, Vector3(0, 0.02, 0), 1.1); w.set_instance_shader_parameter("icol", Color("ff4a5a")); w.set_instance_shader_parameter("energy", 3.0); w.name = "Warnung"
	cols.append({"n": n, "m": m, "l": -warten, "o": null})
func _dinge(d):
	for a in shots.duplicate():
		a.v.y -= a.g * d; a.l += d; a.n.global_position += Vector3(a.v.x, a.v.y, 0) * d; var end: bool = a.l > 4.0 or absf(a.n.global_position.x - home.x) > arena or (a.g > 0 and a.n.global_position.y < home.y + 0.1)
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
			c.o = Mat.inst(c.m, c.n, Vector3(0, -6.0 if c.m == "tentakel" else 12.0, 0), {"brocken": 0.7, "orb": 2.6}.get(c.m, 1.0)); if c.m == "orb": c.o.set_instance_shader_parameter("icol", Color("c8f4ff")); Snd.sfx("whoosh" if c.m != "tentakel" else "schwimm")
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
func reveal():
	if kind == "krake" and state == "idle": 
		if hart > 0: _klirr()
		else: treffer()
func spark(_p):
	if state == "dizzy": lvl.hud.hint(Zone.fill(dd.offen), 2.0); return
	if kind in ["trex", "putzbot", "koenig"] and state in ["idle", "jump"]:
		if hart > 0: _klirr(); return
		s.flash(Color("8affea")); Snd.sfx("crystal", -4); treffer()
	elif kind == "krake" and state == "idle": lvl.hud.hint(Zone.fill("Die Funken verschwinden in der Tinte. Nimm das Zauberlicht {1:bumper}!"), 2.5)
func treffer():
	if state not in ["idle", "jump"]: return
	guard -= 1; s.hit(0.15)
	if guard > 0: return
	schutz.visible = false; vy = 0; spruenge = 0; Snd.sfx("pop"); Snd.sfx("stun"); Fx.burst(self, global_position + Vector3(0, mid, 1), "p_bubble" if kind != "trex" else "p_star", Color(dd.col).lightened(0.4), 40, 0.9, {"add": false, "size": 0.5, "v0": 3.0, "v1": 9.0, "damp": 4.0}); _to("dizzy"); lvl.hud.hint(Zone.fill(dd.offen), 3.0)
func smash(p):
	if state == "dizzy":
		if kind == "trex": lvl.hud.hint(Zone.fill("Nicht hauen! Vorsichtig am Zahn ziehen: {0:interact} halten."), 2.5); return
		hit_boss(); return
	if state in ["idle", "jump"] and dd.zu != "": Snd.sfx("bubble"); p.velocity = Vector3(signf(p.global_position.x - global_position.x) * 9, 5 * p.gdir, 0); p.knock = 0.2; lvl.hud.hint(dd.zu, 2.5)
func hit_boss():
	if state == "done": return
	var ph := _phase(); hp -= 1; lvl.hud.boss(hp, dd.name, kind, hpmax); Snd.sfx("punch"); Snd.sfx("boss_hurt"); s.flash(Color.WHITE); s.hit(0.5); lvl.cam.shake(0.5); s.lean = 0; Fx.burst(self, global_position + Vector3(0, mid + 1, 1), "p_star", Color("ffe27a"), 26, 1.0, {"add": false, "size": 0.5, "v0": 3.0, "v1": 9.0}); if lvl.players[Game.player_of(0)].alive(): lvl.players[Game.player_of(0)].pup.play("cheer", 0.7)
	if hp <= 0: _defeat(); return
	_schutz(true); _to("idle"); t = -1.0; _platz()
	if _phase() > ph: t = -2.2; Snd.sfx("boss_roar"); lvl.cam.shake(0.6); lvl.hud.hint("%s: „%s“" % [dd.name, dd.wut[_phase() - 2]], 3.0); Fx.burst(self, global_position + Vector3(0, mid, 1), "p_ring", Color(dd.col), 4, 0.8, {"size": 9.0, "v0": 0.0, "v1": 0.0, "grav": Vector3.ZERO, "s0": 0.1}); if not Game.settings.easy: _helfer(_phase() - 1)
func _defeat():
	state = "done"; _clear(); remove_from_group("smash"); remove_from_group("hittable"); lvl.hud.boss(-1); schutz.visible = false; gold.visible = false; Snd.music(lvl.music); for p in lvl.players: if p.op: p.release()
	for p in lvl.players: p.velocity.x = 0; if not p.alive(): p.global_position = p.partner().global_position; p.pop()
	for p in lvl.players: if p.gdir < 0: p.flip()
	await lvl.wait(0.8); lvl.cam.film_to(global_position + Vector3(0, mid + 0.4, 0), 15, 0.1, 2.5); s.hit(0.4)
	var vor: Array = []; var nach: Array = []
	for z in dd.outro:
		if z[0] == "froh" or not nach.is_empty(): nach.append(z)
		else: vor.append(z)
	if not vor.is_empty(): await lvl.say(_zeilen(vor))
	lvl.cam.film_to(Vector3(global_position.x, home.y + dd.h * 0.5 + 0.6, 0), 15, 0.1, 2.5); await _verwandeln(); await lvl.say(_zeilen(nach))
	var top: float = freund.position.y + dd.top; var sh := Mat.inst("shard", self, Vector3(0, top, 0.4), 0.9); light(Color("8affff"), 3.0, 8.0, Vector3(0, top, 1)); Snd.sfx("pop"); create_tween().tween_property(sh, "position", Vector3(0, top + 1.0, 0.4), 0.8).set_trans(Tween.TRANS_BACK); await lvl.wait(1.0)
	Fx.confetti(self, sh.global_position); Snd.sfx("star"); create_tween().tween_property(sh, "scale", Vector3.ZERO, 0.4); for k in dd.kost: Game.unlock_costume(k)
	Game.erfolg(dd.erfolg); Game.card(dd.karte); var art := "splitter" if kind == "koenig" else "splitter_" + kind; if not Game.data.artefakte.has(art): Game.data.artefakte.append(art)
	Game.toast.emit("Sternsplitter erhalten!", "stern"); lvl.cam.film_end(); lvl.cam.zone = {}; _frei(); lvl.set_flag(flag, true, true); Game.save()
## Alles Schlechte fällt ab: Der Boss dreht sich im Glitzerwirbel und steht danach fröhlich da
func _verwandeln():
	Snd.sfx("charge"); var z := home.y + minf(dd.y, 0.5); var tw := create_tween().set_parallel(); tw.tween_property(self, "global_position:y", home.y, 0.9); tw.tween_property(s, "position:y", z - home.y, 0.9); tw.tween_property(s, "rotation:y", TAU * 3, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in 6: Fx.burst(self, global_position + Vector3(0, mid, 1), "p_spark", Color(["ffe27a", "ff9ac8", "8affea"][i % 3]), 26, 0.9, {"size": 0.5, "v0": 2.0, "v1": 7.0, "damp": 2.0, "ball": 2.0}); await lvl.wait(0.18)
	Fx.burst(self, global_position + Vector3(0, mid, 1.2), "p_glow", Color.WHITE, 6, 0.5, {"size": 9.0, "v0": 0.0, "v1": 0.2, "grav": Vector3.ZERO}); Fx.burst(self, global_position + Vector3(0, mid, 1), "p_ring", Color("fff0b0"), 3, 0.7, {"size": 14.0, "v0": 0.0, "v1": 0.0, "grav": Vector3.ZERO, "s0": 0.05}); lvl.cam.shake(0.3); Snd.sfx("success"); Snd.sfx("laugh")
	_froh(); freund.s.scale = Vector3(-0.3, 0.3, 0.3); create_tween().tween_property(freund.s, "scale", Vector3(-1, 1, 1), 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); Fx.confetti(self, global_position + Vector3(0, mid + 1.5, 0.5)); for p in lvl.players: p.pup.play("cheer", 1.5)
	await lvl.wait(1.5)
