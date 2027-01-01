extends "res://scripts/tools/level_builder.gd"
## Erzeugt die zehn Szenen der Welten 2-6. Aufruf: godot --headless --path game res://scenes/welten_builder.tscn [-- nur=meer1]
## ACHTUNG: überschreibt Handänderungen an diesen Leveln.
func _ready():
	var nur := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("nur="): nur = a.substr(4)
	for b in [meer1, meer2, dino1, dino2, wolken1, wolken2, zucker1, zucker2, weltall1, weltall2]: if nur == "" or nur in b.get_method(): b.call()
	get_tree().quit()
func welt(w: String, id: String, title: String, music: String, mood: String, length: float, wy: float, bd := {}, lf := {}, lp := {}):
	Welt.cur = w; begin(id, title, music, mood, length, wy, bd, lf); for k in lp: L.set(k, lp[k])
func strom(x: float, y: float, w: float, h: float, sx: float, sy: float, p := {}): p.merge({"size": Vector2(w, h), "schub": Vector2(sx, sy)}); add(Current.new(), "Stroemung", Vector3(x, y, 0), p)
func kristall(x: float, y: float, fl: String, t := "", p := {}): p.merge({"flag": fl, "done_text": t}); add(MagicCrystal.new(), "Zauberkristall", Vector3(x, y, 0), p)
func kurbel(x: float, y: float, fl: String, p := {}): p.merge({"flag": fl}); add(Kurbel.new(), "Rad", Vector3(x, y, 0), p)
func platte(x: float, y: float, fl: String, p := {}): p.merge({"flag": fl}); add(Plate.new(), "Platte", Vector3(x, y, 0), p)
func fels(x: float, y: float, h := 4.0, p := {}): p.merge({"height": h, "wall": true}); add(Cracked.new(), "Rissfels", Vector3(x, y, 0), p)
func quiz(x: float, y: float, n: int, f: Array, asker: String, fl := "quiz1", d := 2): add(QuizGate.new(), "Quiztueren", Vector3(x, y, 0), {"count": n, "filters": PackedStringArray(f), "asker": asker, "flag": fl, "difficulty": d})
func takt(x: float, y: float, g_: int, p := {}): p.merge({"gruppe": g_}); add(Taktstein.new(), "Taktstein", Vector3(x, y, 0), p)
func rad(x: float, y: float, p := {}): add(Riesenrad.new(), "Riesenrad", Vector3(x, y, 0), p)
func pudding(x: float, y: float, p := {}): add(Pudding.new(), "Pudding", Vector3(x, y, 0), p)
func karamell(x: float, y: float, w: float): add(Karamell.new(), "Karamell", Vector3(x, y, 0), {"width": w})
func deck(x0: float, x1: float, y: float, h := 1.0):
	var q := _schnitt(x0, x1); if not is_nan(q): deck(x0, q, y, h); deck(q, x1, y, h); return
	add(Deck.new(), "Deck", Vector3((x0 + x1) / 2, y, 0), {"size": Vector2(x1 - x0, h)}, "Boden")
func feld(x: float, y: float, oben := false, need := ""): add(Schwerefeld.new(), "Schwerefeld", Vector3(x, y, 0), {"oben": oben, "need_flag": need})
func laser(x: float, y: float, h: float, p := {}): p.merge({"hoehe": h}); add(Laser.new(), "Laser", Vector3(x, y, 0), p)
func boss(k: String, x: float, y: float, p := {}): p.merge({"kind": k}); add(BossWelt.new(), "Boss", Vector3(x, y, 0), p)
func bogen(x: float, y: float): prop("arch", x, y, -3.2, 0.9, {"turn": 0.0})
const STERN := Color("ffb0f0")

# ================================================================== Welt 2: Unterwasserreich
func meer1():
	welt("meer", "meer1", "Das bunte Riff", "meer", "strand", 208, -60.0, {"water_y": -13.0}, {"water_y": -60.0, "butterflies": 0, "fish": 0, "birds": 5, "shafts": 22, "petals": false, "schwarm": 16, "tiefe": Vector2(-11, -1.5), "blasen": true}, {"swim_y": 0.0, "mood_top": "strand", "mood_low": "riff"})
	# Möwenfels: eine Insel versperrt das ganze Wasser – auftauchen, hinaufklettern, oben weiter und drüben hineinspringen
	riffsuche(52.0, -8, 0.5); sortieren(112.0, -10.5, 1.6, "wasser", 8)
	ro = Vector3(_o(131.9).x, 0, 0); var r0 := ro; ro = Vector3.ZERO; steig(132, -10.5, 42, 0, [], {"boden": false, "wand": false}); ro = r0; roh = true; g([132, -10.5, 142.5, -10.5]); g([142, 0.9, 160, 1.3], {"bottom": -12.0}, 0.0)
	g([159.5, 15.0, 163, 15.4, 169, 15.0], {"bottom": -12.0}, 1.2); g([168.5, -10.5, 174, -10.5]); g([139, 9, 143, 12.5, 150, 17, 160, 17.6, 168, 15.5], {"solid": false, "path": false, "z": -7.4, "back": 5.0, "bottom": -12.0}, 1.0); g([132, -10.5, 174, -10.5], {"solid": false, "z": -7.0}, 0.6); roh = false
	kletterweg(141.5, 1.0, 18, 14, [["s", 4.6, 3.1], ["s", 9.6, 6.2], ["w", 5.4, 11.5], ["s", 13.0, 13.0]]); roh = true; cp(2.5, 144.0, 1.0); luft(138, -10.5); coins(145, 5.6, 3); foe("krabbe", 164.5, 15.3, 1.8); coins(170.2, 13, 1); coins(170.8, 9, 1); coins(171.0, 5, 1); prop("palme", 165, 15.3, -3.2, 1.0)
	zone(137.5, -4, 8, "Die Felseninsel versperrt das ganze Wasser! Schwimmt nach oben und springt an der Oberfläche mit {0:jump} heraus.", {"height": 16.0, "hint_time": 9.0}); zone(165.5, 17, 5, "Was für eine Aussicht! Und jetzt: Köpfer ins tiefe Blau!", {"hint_time": 6.0}); roh = false; ro = Vector3.ZERO
	arena(134.0, -10.5, 2.7, ["krabbe,krabbe", "kugelfisch,qualle", "kugelfisch,krabbe,qualle"]); labyrinth(191.5, -13.25, 3.5)
	add(Meeresspiegel.new(), "Meeresspiegel", Vector3.ZERO, {"x0": -60.0, "x1": 460.0}, "Umgebung")
	g([-16, 4, -4, 2, 6, 1.0, 13, 0.6, 18, -1.2, 27, -7, 40, -8, 52, -8], {"grass": 0.6}, 0.8); portal(4, 1.2, false); prop("palme", -2, 1.6, -3.6, 1.0); prop("palme", 9.5, 0.9, -4.0, 0.9); prop("amphore", 12, 0.6, -2.2, 0.8)
	zone(9, 2, 7, "Das Meer! Springt einfach hinein."); npc("seepferd", "Kapitänin Schaumkrönchen", 25.5, -5.2, 2.0, "Ahoi, ihr Landratten! Willkommen im Unterwasserreich!\nTheo|Wir können ja unter Wasser sprechen!\nNatürlich! Aber atmen müsst ihr trotzdem. Seht ihr den blauen Balken? Das ist eure Luft.\nHolt an den Blasenquellen Luft. Oder Ida zaubert eine Luftblase.\nIda|Und wo finden wir den Sternsplitter?\nKrakovius hat ihn. Der sitzt ganz unten in der Tiefe und singt. Seit WOCHEN. Bitte, bitte macht, dass es aufhört!", {"flag": "intro", "card": "seepferd", "voice": "talk_seepferd", "auto_": true, "faces_left": true, "lines_after": "Immer der Strömung nach, ihr Leichtmatrosen!"})
	zone(20, -2, 7, "Schwimmt in alle Richtungen! {0:jump} gibt einen kräftigen Schwimmstoß.", {"height": 14.0}); coins(15.5, 1.8, 3, 0.8); coins(18, -1.6, 3); coins(29, -5.4, 5, 1.2); foe("krabbe", 35, -8, 3.0); foe("kugelfisch", 43, -4.6, 3.0); item("karte:krabbe", 39.5, -5.4); luft(47, -8); coins(43, -2.4, 4, 0.6)
	zone(47, -6, 6, "Eine Blasenquelle! Hier holt ihr Luft. Theo kann sich mit {0:ability} wirbelnd durchs Wasser schießen.", {"height": 10.0})
	# Rätsel 1: Strömung unter der Insel
	g([52, -8, 78, -8]); g([52, 1.6, 57, 2.4, 70, 2.4, 77, 1.2], {"bottom": -3.6, "path": false}, 0.0); prop("palme", 58, 2.6, -3.0, 1.0); prop("palme", 68, 2.6, -3.4, 0.8); item("star", 63.5, 9.7); coins(60, 3.4, 3); chest(66.5, 2.4, "coins:15,gem:2")
	cp(1, 53, -8); kurbel(57, -8, "ventil", {"text": "Halten: Schleuse zudrehen"}); strom(66.5, -5.8, 12, 4.6, -17, 0, {"off_flag": "ventil,strom_aus"}); kristall(75, -8, "strom_aus", "Die Strömung ist aus. Theo, komm nach!"); zone(59, -6, 9, "Puh, starke Strömung! Theo hält das Rad fest ({0:interact} halten). Ida schwimmt durch und weckt den Kristall ({1:ability}).", {"until_flag": "strom_aus", "height": 6.0, "cam_dist": 18.0, "cam_pos": Vector3(5, 0, 0), "hint_time": 9.0})
	# Muschelgarten
	g([78, -8, 88, -10, 112, -10.5]); prop("wrack", 93, -9.4, -7.0, 1.15, {"turn": 12.0}); prop("anker", 85, -9.4, -2.4, 0.9); prop("amphore", 97, -10.2, -1.8, 0.8); foe("krabbe", 87, -10, 3.0); foe("kugelfisch", 92, -6, 3.5); luft(83, -8.8); coins(80, -5, 6, -1.5); chest(90, -10.1, "coins:20", {"hidden": true}); foe("qualle", 97, -5, 2.0)
	add(Riesenmuschel.new(), "Riesenmuschel", Vector3(102.5, -10.4, 0), {"flag": "perle"}); gate(109, -10.5, ["perle"], 12.4); zone(101, -8, 9, "Eine Riesenmuschel! Ida singt sie auf ({1:ability} halten). Theo schnappt sich schnell die Perle ({0:interact})!", {"until_flag": "perle", "height": 10.0, "hint_time": 9.0})
	g([112, -10.5, 132, -10.5]); cp(2, 112, -10.5); luft(114.5, -10.5); quiz(121.5, -10.5, 3, ["Meer", "Meer", "Meer"], "Kapitänin Schaumkrönchen", "quiz1", 1); npc("seepferd", "Kapitänin Schaumkrönchen", 116.5, -10.5, 1.8, "Seemannsprüfung! Wer durch das Korallentor will, muss drei Fragen beantworten.", {"voice": "talk_seepferd", "faces_left": true}); gate(130.5, -10.5, ["quiz1"], 12.2)
	# Strömungsbahn
	g([134, -10.5, 142, -13, 176, -13.4]); cp(3, 133, -10.5); zone(137, -8, 6, "Juhu, eine Strömungsbahn! Lasst euch tragen!", {"height": 12.0}); strom(144, -6.5, 14, 4, 13, 0); strom(157, -8.5, 13, 4, 13, -3); coins(139, -6.5, 8); coins(152, -8.6, 8, -0.8); foe("qualle", 152, -4.4, 2.0); foe("qualle", 161, -11, 1.6); item("star", 150.5, 7.2); luft(147, -13.1); item("karte:kugelfisch", 145, -11.6)
	g([166, 1.0, 172, 1.8, 186, 1.4], {"bottom": -8.6, "path": false}, 0.0); prop("palme", 176, 1.8, -3.4, 1.0); fels(172, -13.4, 4.6); zone(168, -12, 5, "Der Weg ist versperrt! Theo, wirble dagegen: {0:ability} oder {0:attack}.", {"height": 6.0})
	g([176, -13.4, 216, -13]); luft(181, -13.3); foe("kugelfisch", 184, -10.5, 2.5); item("star", 178.5, 9.2, true); coins(186, -11.5, 5, 1.0); portal(200, -13.1); zone(195, -11, 5, "Das nächste Portal führt in die Tiefe. Stellt euch gemeinsam hinein!", {"height": 12.0}); prop("korall_rot", 194, -13.2, -3.2, 1.2); prop("korall_violett", 206, -13.2, -3.4, 1.3)
	finish()
func meer2():
	welt("meer", "meer2", "Liebeslied der Tiefe", "tief", "tiefsee", 216, -60.0, {"water_y": -3.0}, {"water_y": -60.0, "butterflies": 0, "fish": 0, "birds": 0, "shafts": 10, "petals": false, "schwarm": 12, "tiefe": Vector2(1, 11), "blasen": true, "fireflies": true}, {"swim_y": 90.0, "max_y": 15.0})
	# Tiefseeschacht: ein Schlund führt senkrecht nach oben, Strömungen schieben mal mit und mal dagegen
	labyrinth(30.0, 0, 0.5); arena(64.0, 0, 1.5, ["qualle,kugelfisch", "krabbe,krabbe,qualle", "kugelfisch,kugelfisch,krabbe"])
	var r0 := Vector3(_o(103.9).x, 0, 0); steig(104, 0, 20, 18, [], {"boden": false, "wand": false}); roh = true; ro = r0; g([104, 0, 124.4, 0]); g([100, 12, 106, 19, 116, 23, 127, 22], {"solid": false, "path": false, "z": -7.4, "back": 5.0}, 0.9)
	g([103.5, 6.4, 109, 7.0, 114.5, 6.2], {"bottom": 4.0, "path": false}, 0.3); g([112, 13.0, 118, 13.6, 124.5, 13.0], {"bottom": 10.6, "path": false}, 0.3); strom(119.5, 5.5, 5, 9, 0, 9); strom(107, 11.5, 5, 7, 0, 9); strom(113.3, 9.0, 6, 2.6, 2.5, 0); luft(121.5, 0); luft(106.5, 6.7); foe("qualle", 113, 9.3, 1.8); foe("kugelfisch", 114, 17, 2.5); coins(119.5, 3, 1); coins(119.5, 5, 1); coins(119.5, 7, 1); coins(107, 9.6, 1); coins(107, 11.6, 1); coins(107, 13.6, 1)
	zone(106, 3, 4, "Ein Schacht nach oben! Die Strömung hilft euch hinauf.", {"hint_time": 6.0}); var wg := [["sw", 110.0, 2.0], ["sw", 116.0, 2.5], ["sw", 119.0, 8.6], ["sw", 110.8, 9.2], ["sw", 107.5, 10.0], ["sw", 107.5, 15.5], ["sw", 118.0, 17.0], ["sw", 124.5, 20.0]]; for q in wg: q[1] += r0.x
	L.steige.append({"x": 104.0 + r0.x, "ende": 124.0 + r0.x, "oben": 18.0, "weg": wg}); roh = false; ro = Vector3.ZERO; riffsuche(130.0, 0, 3.3); zweiwege(160.2, 0, 3.7, "krabbe", "qualle")
	g([-16, 3, 0, 0.3, 30, 0]); portal(4, 0.2, false); luft(9, 0)
	npc("qualle", "Quirina Qualle", 14, 0.8, 2.2, "Oh! Besuch! Hier unten kommt sonst nie jemand vorbei.\nIda|Du leuchtest ja wunderschön!\nDanke! Hört ihr ihn singen? Das ist Krakovius. Jeden Abend singt er für die Mondfee.\nTheo|Und wer ist die Mondfee?\nEin Leuchtturm. Aber pssst, das weiß er nicht. Ich winke ihm ja immer zu, aber er schaut nie her …", {"flag": "intro", "card": "qualle", "voice": "talk_seepferd", "auto_": true, "faces_left": true, "lines_after": "Wenn ihr Krakovius seht: Sagt ihm, dass ich auch leuchte!"})
	foe("kugelfisch", 22, 4, 3.0); coins(19, 2, 5, 1.6); foe("krabbe", 25, 0); for x in [8.0, 18.0, 27.0]: prop("anemone_c", x, 0.1, -1.9, 1.5, {"glow_color": Color("5af0ff"), "glow_range": 5.0})
	# Glockengrotte
	g([30, 0, 64, 0]); g([33, 9, 40, 11, 56, 11, 62, 9], {"bottom": 6.6, "path": false}, 0.6); cp(1, 32, 0); add(SymbolPuzzle.new(), "Symbolraetsel", Vector3(46, 0, 0), {"flag": "symbole", "order": PackedInt32Array([1, 2, 0, 3]), "kinds": PackedInt32Array([1, 0, 0, 1])}); luft(37, 0); gate(56.5, 0, ["symbole"], 20.0); zone(45, 2, 13, "Die versunkenen Glocken! Idas Zauberlicht ({1:bumper}) zeigt die Reihenfolge. Theo trommelt ({0:attack}), Ida läutet ({1:ability}).", {"until_flag": "symbole", "cam_dist": 17.0, "cam_pos": Vector3(0, 1.4, 0), "hint_time": 9.0, "music": "ruins"}); item("star", 60, 4.6, true)
	# Strudel
	g([64, 0, 104, 0]); zone(65, 3, 5, "Strudel! Die Strömung zieht euch hoch und runter. Bei Gegenwind kurz warten!"); strom(70, 5, 5, 11, 0, -10); strom(78, 5, 5, 11, 0, 10); foe("qualle", 74, 5, 2.4); coins(76.5, 8.6, 4); luft(82, 0); strom(91, 4.5, 15, 10, -13, 0, {"boe": 4.4}); foe("kugelfisch", 87, 7, 2.0); item("star", 84, 11.5); strom(84, 10.5, 6, 5, 0, -7.5); prop("anker", 88, 0, -2.6, 0.8); prop("amphore", 95, 0, -2.0, 0.9); coins(99.5, 2, 4, 0.8)
	g([104, 0, 130, 0]); cp(2, 102, 0); luft(105.5, 0); quiz(114, 0, 2, ["Meer", "ton"], "Quirina Qualle", "quiz1"); npc("qualle", "Quirina Qualle", 108.5, 1.0, 1.9, "Ich hab geübt, kluge Fragen zu stellen. Damit Krakovius mich mal bemerkt!", {"voice": "talk_seepferd", "faces_left": true}); gate(123, 0, ["quiz1"], 20.0)
	# Felsentor + Muschel
	g([130, 0, 168, 0]); cp(3, 126, 0); g([131, 20, 136, 20.5, 141, 20], {"bottom": 5.2, "path": false}, 0.4); fels(136, 0, 5.0); coins(138.5, 1.4, 4); add(Riesenmuschel.new(), "Riesenmuschel", Vector3(147, 0, 0), {"flag": "perle"}); gate(154, 0, ["perle"], 20.0); luft(142, 0); zone(146, 2, 8, "Noch eine schläfrige Riesenmuschel! Ihr wisst ja, wie es geht.", {"until_flag": "perle"}); item("star", 150, 8.0, true); chest(158, 0, "coins:25,gem:3")
	cp(4, 162, 0); zone(163, 2, 5, "Hört ihr das? Da singt jemand … ziemlich laut.", {"until_flag": "boss"}); bogen(166, 0); luft(164.5, 0)
	g([168, 0, 230, 0], {}, 0.8); boss("krake", 182, 0, {"arena": 13.0}); for x in [172.0, 178.0, 187.0, 193.0]: prop("anemone_c", x, 0, -2.4, 2.4, {"glow_color": Color("8a7aff"), "glow_range": 6.0})
	luft(171.2, 0); luft(193, 0); portal(206, 0, true, {"need_flag": "boss", "color": STERN}); zone(201, 2, 6, "Der zweite Sternsplitter! Springt gemeinsam ins Portal!")
	finish()

# ================================================================== Welt 3: Dino-Tal
func dino1():
	welt("dino", "dino1", "Ritt durchs Dino-Tal", "dino", "urzeit", 236, -5.0, {"vulkan": 150.0}, {"fish": 0, "birds": 4, "butterflies": 6, "petal_a": Color("d8e87a"), "petal_b": Color("ffc07a")})
	arena(36.5, 0.3, 0.5, ["raptor,raptor", "ptero,raptor", "raptor,raptor,ptero"]); sammeltor(75.0, 1, 2.3, ["dampf", "takt", "fels"], {"foes": [["raptor", 20.0, 0]]})
	steig(108.5, 1, 19, 15, [["s", 4.6, 3.2], ["d", 4.0, 3.2, 7.0], ["s", 9.6, 8.6], ["s", 6.0, 11.8], ["s", 13.2, 13.6]]); zone(105, 3, 4, "Eine Felswand aus der Urzeit! Der weiße Dampf pustet euch nach oben.", {"hint_time": 8.0}); sortieren(127.4, 1, 3.5, "dino")
	parcours(215.5, 1.22, 4.5, 50, [["t", 10.0, 1.0, 0], ["t", 14.2, 2.2, 1], ["s", 19.0, 3.0], ["d", 18.4, 3.0, 6.5], ["s", 24.2, 7.4], ["m", 30.2, 6.4, Vector3(3.2, 0, 0), 5.0], ["t", 38.0, 4.6, 0], ["t", 42.0, 2.4, 1]], "Takt, Dampf und schwebende Steine! Hüpft im Rhythmus über die Schlucht.")
	g([-16, 4, 0, 1, 12, 0.3, 30, 0.3]); portal(4, 0.8, false); prop("rippen", 24, 0.4, -4.6, 1.0, {"turn": 10.0}); prop("dino_ei", 10, 0.5, -2.2, 1.0); prop("dino_ei", 11.2, 0.4, -2.6, 0.8)
	npc("langhals", "Oma Brontina", 18, 0.3, 5.6, "Langsam, langsam, ihr Winzlinge! Beinahe hätte ich euch für Blumen gehalten.\nTheo|Ein echter Langhals! Boah!\nBei uns rumpelt der Vulkan. Und noch lauter rumpelt der kleine Rexi. Er brüllt seit Tagen, und niemand weiß, warum.\nIda|Vielleicht hat er unseren Sternsplitter?\nBis zu ihm ist es weit. Fragt Trixi, die trägt euch. Aber passt auf die Lava auf: Sie blubbert im Takt!", {"flag": "intro", "card": "langhals", "voice": "talk_langhals", "auto_": true, "lines_after": "Hört auf den Rhythmus des Vulkans, ihr zwei!"})
	foe("raptor", 26, 0.3, 2.6); coins(28.5, 1.8, 5, 1.3); g([34, 0.3, 40, 0.3, 52, 1]); foe("raptor", 42, 0.4, 3.0); item("karte:raptor", 38, 3.6); item("fossil:trilobit", 48.5, 1.9)
	zone(49, 2, 5, "Taktsteine! Sie verschwinden im Rhythmus der Trommel. Wartet kurz, dann hüpft im Takt!", {"hint_time": 7.0}); cp(1, 46, 0.7)
	for i in 5: takt(54.6 + i * 3.5, 1.2, i % 2)
	coins(54.6, 2.4, 5, 0.0, 3.5); item("star", 61.6, 8.8)
	g([71, 1, 92, 1]); cp(2, 73.5, 1); foe("ptero", 82, 4.4, 4.0); item("karte:ptero", 79, 4.8); foe("raptor", 85, 1, 3.0); coins(76, 2, 4); zone(89.5, 3, 5, "Diese Steine glühen! Ida kühlt sie mit Funken ab ({1:attack}). Dann schnell drüber!", {"hint_time": 7.0})
	for x in [94.6, 98.6, 102.6]: add(Lavaplatte.new(), "Lavastein", Vector3(x, 1, 0))
	coins(94.6, 2.4, 3, 0.0, 4.0); g([105.4, 1, 108.5, 1]); g([108.5, 1, 130, 1, 152, 1, 162, 3.4]); cp(2.5, 106.6, 1); cp(3, 110, 1); quiz(117, 1, 3, ["Dinos", "Dinos", "Dinos"], "Oma Brontina", "quiz1", 1); npc("langhals", "Oma Brontina", 111, 1, 5.6, "Nanu, da seid ihr ja schon! Mal sehen, ob ihr so schlau seid, wie ihr klein seid.", {"voice": "talk_langhals"}); gate(125.5, 1, ["quiz1"])
	cp(4, 128, 1); add(Reittier.new(), "Trixi", Vector3(133, 1, 0), {"strecke": 80.0, "flag": "ritt"}); zone(131, 3, 5, "Das ist Trixi! Steigt gemeinsam auf: {0:interact} oder {1:interact}.", {"until_flag": "ritt", "hint_time": 8.0}); item("karte:trike", 137, 3.4)
	coins(141, 2.2, 8, 0.0, 1.4); foe("raptor", 147, 1, 2.0); foe("raptor", 155, 1.6, 2.0); coins(161.5, 5.5, 4, 1.4, 1.4); item("star", 159.5, 9.9)
	g([167.4, 3.2, 184, 1.6]); fels(175, 2.2, 4.0); coins(178, 3.4, 4); coins(183.5, 4, 5, 1.6, 1.3); g([189.4, 2, 216, 1.2, 246, 1]); foe("ptero", 194, 5.0, 3.0); add(Geysir.new(), "Geysir", Vector3(197, 1.8, 0), {"periode": 4.0}); add(Geysir.new(), "Geysir", Vector3(204, 1.6, 0), {"periode": 4.0, "phase": 0.5}); foe("raptor", 209, 1.4, 2.0)
	prop("rippen", 219, 1, -4.4, 1.1, {"turn": -8.0}); item("fossil:dinozahn", 217.5, 1.9); item("star", 220.5, 8.5, true); chest(223, 1, "coins:20,gem:2"); portal(228, 1); prop("palme", 234, 1, -3.8, 1.1)
	finish()
func dino2():
	welt("dino", "dino2", "Der Vulkan hat Rhythmus", "dino", "vulkan", 250, -5.0, {"vulkan": 95.0}, {"fish": 0, "birds": 0, "butterflies": 2, "petals": false, "funken": true, "shafts": 6})
	zweiwege(42.0, 7, 0.5, "raptor", "ptero")
	steig(80, 3, 19, 16, [["t", 4.6, 3.0, 0], ["t", 9.6, 6.0, 1], ["s", 14.2, 9.0], ["t", 9.4, 12.0, 0], ["s", 14.8, 14.6]]); zone(77, 5, 4, "Der Takt geht senkrecht weiter! Hüpft im Rhythmus nach oben.", {"hint_time": 7.0}); cp(1.5, 78.5, 3); waage(82.4, 3, 2.3, "raptor"); sortieren(112.3, 3, 3.3, "zahlen", 8); sammeltor(202.6, 0, 4.3, ["ranke", "takt", "licht", "dampf"], {"foes": [["raptor", 24.0, 0]]})
	g([-16, 3, 0, 0.5, 20.5, 0]); portal(4, 0.3, false); npc("ptero", "Gleitfix", 12, 0, 1.9, "Krah! Vorsicht, hier dampft's!\nDie weißen Geysire sind nett, die pusten euch nach oben. Die roten … eher nicht so nett.\nIda|Weiß ist gut, Rot ist autsch. Verstanden!", {"flag": "intro", "card": "ptero", "voice": "talk_squirrel", "auto_": true, "faces_left": true})
	add(Geysir.new(), "Dampf", Vector3(18.5, 0, 0), {"lava": false, "hoehe": 8.6, "periode": 4.0, "dauer": 2.4}); zone(17, 2, 5, "Stellt euch auf den weißen Geysir und lasst euch hochpusten!"); g([21, 7, 45, 7]); foe("raptor", 28, 7, 3.0); foe("raptor", 36, 7, 3.0); coins(18.5, 3, 1); coins(24, 8.2, 5); item("gem", 40, 8.4)
	cp(1, 47.5, 3); g([45.5, 3, 80, 3]); for i in 5: add(Geysir.new(), "Geysir", Vector3(53.0 + i * 5.2, 3, 0), {"periode": 4.0, "phase": 0.5 * (i % 2), "hoehe": 5.5})
	zone(50, 5, 5, "Rote Geysire! Zählt mit: blubber, blubber, FAUCH! Danach schnell vorbei."); coins(55.6, 4, 4, 0.0, 5.2); item("star", 63.4, 10.6); foe("ptero", 77, 7, 2.0)
	# Rätsel: Platte + Taktsteine
	g([80, 3, 91, 3]); cp(2, 81.5, 3); platte(84.5, 3, "platte1"); gate(88.5, 3, ["platte1", "tor1"]); for i in 4: takt(93.5 + i * 3.5, 3.2, i % 2)
	g([106, 3, 136, 3, 162, -0.4, 172, 0.6]); kristall(108.5, 3, "tor1", "Das Tor bleibt offen. Theo, jetzt bist du dran mit Hüpfen!"); zone(85, 5, 7, "Theo hält das Tor mit der Platte offen. Ida hüpft im Takt hinüber und weckt den Kristall ({1:ability}).", {"until_flag": "tor1", "cam_dist": 20.0, "cam_pos": Vector3(6, 1, 0), "hint_time": 8.0})
	cp(3, 111, 3); quiz(118.5, 3, 2, ["Dinos", "bild"], "Gleitfix", "quiz1"); gate(127, 3, ["quiz1"]); item("star", 113.5, 12.6)
	sturm(133, 3, 58, "regen", "brocken", "Der Vulkan spuckt Brocken! Achtet auf die roten Kreise!"); zone(129, 5, 5, "Es rumpelt … Gleich wird es heiß!"); coins(141, 3.4, 4); coins(152, 2.2, 4); g([175.4, 0.6, 186, -1, 200, 0, 256, 0], {}, 0.8); coins(172, 2.6, 4, 1.0); coins(181, 1.2, 4)
	cp(4, 196, 0); item("fossil:bernstein", 194.5, 4.2); item("star", 199, 7.6, true); chest(200.5, 0, "coins:25,gem:3"); prop("rippen", 203, 0, -4.6, 1.3, {"turn": 6.0}); zone(201, 2, 4, "So laut brüllt nur einer: Rexi Rumpelzahn!", {"until_flag": "boss"})
	boss("trex", 219, 0, {"arena": 12.0}); for x in [209.0, 229.0]: prop("lavafels", x, 0, -2.6, 1.6, {"glow_color": Color("ff8a3a"), "glow_range": 6.0})
	portal(240, 0, true, {"need_flag": "boss", "color": STERN}); zone(236, 2, 6, "Der dritte Sternsplitter! Ab ins Portal!"); prop("palme", 247, 0, -3.8, 1.1)
	finish()

# ================================================================== Welt 4: Wolkenstadt
func insel(a: Array, p := {}, trees := 0.7) -> Ground:
	var qs := _schnitt(a[0], a[-2]); if not is_nan(qs): var z := _teilen(a, qs); insel(z[0], p.duplicate(), trees); return insel(z[1], p.duplicate(), trees)
	var lo := 1e9; for i in range(1, a.size(), 2): lo = minf(lo, a[i])
	var d := {"bottom": lo - 4.2, "back": 4.6}; d.merge(p, true); var o := g(a, d, trees); var x: float = a[0] + 1.0
	while x < a[-2]: prop("wolke", x, lo - 3.6 + r.randf_range(-0.6, 0.4), r.randf_range(-3.0, 1.0), r.randf_range(0.8, 1.35)); x += r.randf_range(2.6, 4.4)
	return o
const WIND := Color(1.0, 0.98, 0.94)
func auf(x: float, y: float, w: float, h: float, v := 11.0, p := {}): p.merge({"farbe": WIND}); strom(x, y, w, h, 0, v, p)
func wolken1():
	welt("wolken", "wolken1", "Straßen aus Wind", "wolken", "himmel", 226, -9.0, {"water_y": -7.0, "hills": false, "wolken": true}, {"fish": 0, "birds": 9, "butterflies": 4, "petal_a": Color("ffffff"), "petal_b": Color("bfe0ff")})
	sammeltor(44.6, 6, 0.5, ["fahrt", "wolke", "licht"], {"foes": [["schaf", 20.0, 0]]})
	steig(47.5, 6, 19, 15, [["s", 4.6, 3.2], ["m", 9.0, 6.2, Vector3(1.6, 0, 0), 5.0], ["w", 5.4, 11.4], ["s", 13.0, 13.4]]); zone(46.0, 8, 3, "Die Wolkentreppe! Immer höher hinauf. Wo es zu hoch ist, zaubert Ida eine Wolke ({1:ability}).", {"hint_time": 8.0}); sortieren(83.0, 6, 2.3, "tag"); zweiwege(112.4, 11, 3.3, "schaf", "uhrvogel")
	parcours(172.6, 17, 4.5, 52, [["s", 10.6, 1.6], ["m", 16.0, 2.6, Vector3(3.0, 0, 0), 5.0], ["s", 24.4, 4.0], ["m", 30.0, 4.4, Vector3(0, 4.6, 0), 5.5], ["s", 35.6, 9.4], ["w", 41.2, 14.4], ["s", 43.2, 8.6]], "Wolkenhüpfen! Von Insel zu Insel, immer höher. Zum höchsten Punkt braucht ihr Idas Wolke.")
	insel([-14, 1.5, 0, 0, 18, 0]); portal(3.5, 0, false); npc("hamster", "Turbo Hamsterle", 12.5, 0, 1.3, "Hallo-hallo-hallo! Keine Zeit, keine Zeit! Ich treibe die ganze Stadt an!\nTheo|Du? Ganz allein?\nMit dem Laufrad! Aber Meister Tickotack hat alle Uhren verstellt. Jetzt weiß keiner mehr, wann Pause ist!\nIda|Wir helfen dir. Und wo geht es lang?\nDie Straßen hier sind aus WIND! Reinspringen und hochsausen! Los-los-los!", {"flag": "intro", "card": "hamster", "voice": "talk_hamster", "auto_": true, "faces_left": true, "lines_after": "Keine Pause, keine Pause! Ihr macht das toll!"})
	zone(16.5, 2, 4, "Ein Aufwind! Springt hinein und lasst euch nach oben tragen."); auf(22, 3.5, 5.5, 13); coins(22, 3, 4, 0.0, 0.0); insel([26, 6, 47.5, 6]); foe("schaf", 32, 6, 2.5); foe("schaf", 41, 6, 2.5); item("karte:schaf", 36, 9.0); coins(28, 7.2, 4)
	insel([47.5, 6, 78, 6], {}, 0.4); cp(1, 49.5, 6); strom(64, 8.2, 23, 5.5, -11.5, 0, {"boe": 5.4, "schatten": true, "farbe": WIND}); zone(51, 8, 6, "Hui, Gegenwind! Theo ist schwer und stemmt sich dagegen. Ida bleibt dicht HINTER Theo im Windschatten!", {"hint_time": 8.0}); coins(56, 7.2, 8, 0.0, 2.2); item("star", 39, 13.6)
	insel([80, 6, 93, 6]); cp(2, 81.5, 6); kurbel(88, 6, "rad1", {"text": "Halten: Riesenrad drehen"}); rad(99.4, 8.4, {"need_flag": "rad1,rad1_auto", "tempo": -0.5}); insel([106, 11, 130, 11]); kristall(108.6, 11, "rad1_auto", "Das Riesenrad dreht sich jetzt von allein. Theo, spring auf!"); zone(87, 8, 9, "Theo dreht das Rad ({0:interact} halten). Ida fährt mit dem Zahnrad nach oben!", {"until_flag": "rad1_auto", "cam_dist": 21.0, "cam_pos": Vector3(8, 2.0, 0), "hint_time": 8.0})
	cp(3, 111, 11); quiz(119, 11, 3, ["Uhrzeit", "Uhrzeit", "Uhrzeit"], "Turbo Hamsterle", "quiz1", 1); gate(127.5, 11, ["quiz1"])
	auf(133.5, 14, 5.5, 13); mover("cloudplat", 140, 18, 3.4); foe("uhrvogel", 140, 21.0, 2.6); auf(146, 17, 5.0, 13); coins(133.5, 13, 3, 0.0, 0.0); coins(138.5, 19.2, 3); item("star", 140, 25.4); item("karte:uhrvogel", 146, 22.5); insel([150, 17, 176, 17]); zone(131, 13, 5, "Von Wind zu Wind! Unterwegs warten Tickvögel.")
	cp(4, 152, 17); add(Uhrraetsel.new(), "Uhrraetsel", Vector3(161, 17, 0), {"flag": "uhr"}); gate(170.5, 17, ["uhr"]); zone(161, 19, 13, "Die Turmuhr geht falsch! Theo stellt links den kurzen Zeiger, Ida rechts den langen. Schaut auf das Schild!", {"until_flag": "uhr", "cam_dist": 19.0, "cam_pos": Vector3(0, 2.6, 0), "hint_time": 10.0})
	insel([177.5, 16, 190, 9, 200, 8, 232, 8]); strom(187, 13, 14, 7, 9, 0, {"farbe": WIND}); coins(180, 15.4, 3); coins(185, 12.6, 3); coins(191, 10.2, 5); foe("schaf", 203, 8, 2.5); item("star", 209, 15.4, true); chest(211.5, 8, "coins:20,gem:2"); portal(218, 8)
	finish()
func wolken2():
	welt("wolken", "wolken2", "Der große Uhrturm", "wolken", "himmelabend", 250, -9.0, {"water_y": -7.0, "hills": false, "wolken": true}, {"fish": 0, "birds": 5, "butterflies": 0, "petal_a": Color("ffe0c0"), "petal_b": Color("ffffff")})
	arena(53.4, 13, 1.2, ["schaf,schaf", "uhrvogel,uhrvogel", "schaf,uhrvogel,schaf"])
	steig(80, 13, 20, 19, [["s", 4.6, 3.2], ["m", 9.4, 3.6, Vector3(0, 5.6, 0), 6.0], ["s", 14.4, 10.0], ["w", 8.6, 15.3], ["s", 15.0, 17.4]]); zone(81, 15, 8, "Das Treppenhaus im Uhrturm ist kaputt. Dann eben über Aufzug, Vorsprünge und Wolken!", {"hint_time": 7.0}); cp(1.5, 79.0, 13); waage(83.6, 13, 2.3, "schaf"); sortieren(105.2, 22, 3.3, "himmel", 8); sammeltor(199.4, 10, 4.3, ["wolke", "takt", "leiter"], {"foes": [["uhrvogel", 22.0, 2.4]]})
	insel([-14, 1.5, 0, 0, 22, 0]); portal(3.5, 0, false); npc("hamster", "Turbo Hamsterle", 12, 0, 1.3, "Da-da-da oben! Im großen Uhrturm wohnt Meister Tickotack!\nEr hat vergessen, welcher Tag ist. Und welche Uhrzeit. Und wo der Turm ist. Dabei WOHNT er darin!\nTheo|Dann nichts wie hoch!", {"flag": "intro", "voice": "talk_hamster", "auto_": true, "faces_left": true}); foe("uhrvogel", 18, 3.6, 2.0)
	rad(28.6, 3.6, {"tempo": -0.42}); mover("cloudplat", 35.4, 7.4, 3.2); rad(42.6, 10.6, {"tempo": -0.42}); zone(22, 2, 5, "Riesige Zahnräder! Springt auf eine Gondel und oben wieder ab."); coins(34.4, 8.8, 3); insel([49.5, 13, 64, 13]); item("star", 35.4, 14.8)
	cp(1, 51.5, 13); foe("schaf", 57, 13, 2.5); for i in 4: takt(66.6 + i * 3.6, 13.2, i % 2, {"farbe": Color("6ad8ff")})
	coins(66.6, 14.4, 4, 0.0, 3.6); insel([80, 13, 98, 13]); cp(2, 82, 13); kurbel(88, 13, "fan", {"text": "Halten: Windmaschine"}); auf(94.6, 19, 5.0, 14, 12.0, {"on_flag": "fan,fan_auto"}); zone(87, 15, 9, "Eine Windmaschine! Theo kurbelt ({0:interact} halten), Ida saust hoch und weckt oben den Kristall.", {"until_flag": "fan_auto", "cam_dist": 21.0, "cam_pos": Vector3(4, 3.4, 0), "hint_time": 8.0})
	insel([98, 22, 132, 22, 158, 13, 170, 13], {"bottom": 7.0}); kristall(101, 22, "fan_auto", "Die Windmaschine läuft jetzt von allein!"); cp(3, 104, 22); quiz(112, 22, 2, ["Uhrzeit", "bild"], "Meister Tickotack", "quiz1"); gate(120.5, 22, ["quiz1"]); item("star", 106.5, 31.6)
	sturm(126, 22, 60, "roll", "zahnrad_gross", "Zahnräder rollen euch entgegen! Springt, haut drauf oder friert sie ein!"); zone(123, 24, 4, "Klonk … klonk … Was klappert denn da?"); coins(137, 21.6, 4); coins(147, 18.2, 4); insel([173.4, 13, 186, 10, 196, 10, 256, 10], {}, 0.5); coins(170.5, 15, 4, 1.0)
	cp(4, 191, 10); item("star", 194, 17.5, true); chest(196.5, 10, "coins:25,gem:3"); zone(198, 12, 4, "Tick, tack, tick … Da oben schwebt jemand!", {"until_flag": "boss"}); boss("uhrmacher", 214, 10, {"arena": 12.5}); prop("zifferblatt", 214, 17.5, -9.0, 2.6, {"turn": 0.0}); for x in [204.0, 209.0, 219.5, 224.0]: prop("zahnrad_kupfer", x, 12.4, -4.6, 1.5, {"turn": 0.0})
	portal(238, 10, true, {"need_flag": "boss", "color": STERN}); zone(233, 12, 6, "Der vierte Sternsplitter! Schnell ins Portal!")
	finish()

# ================================================================== Welt 5: Süßigkeitenland
func zucker1():
	welt("zucker", "zucker1", "Die klebrige Allee", "zucker", "zucker", 232, -5.0, {}, {"fish": 0, "birds": 4, "butterflies": 8, "petal_a": Color("ff9ac8"), "petal_b": Color("fff0a0"), "petal_tex": "p_star"})
	sammeltor(30.6, 3.7, 0.5, ["pilz", "fels", "treppe"], {"foes": [["gummi", 20.0, 0]]}); sortieren(78.2, 17.5, 2.3, "zahn", 8)
	steig(169.5, 3, 19, 15, [["s", 4.6, 3.2], ["p", 9.8, 4.2, 18.0], ["s", 14.4, 9.6], ["s", 8.8, 12.2], ["s", 15.4, 14.0]]); zone(167, 5, 4, "Eine Torte mit vielen Stockwerken! Der Wackelpudding hilft beim Klettern.", {"hint_time": 7.0}); stoppen(171.6, 3, 3.1, "kugel", "kugel", "Die Riesen-Kaugummikugel", "gummi"); zweiwege(171.9, 3, 3.3, "muffin", "gummi")
	parcours(201.2, 3, 3.7, 52, [["p", 9.8, 0.4, 17.0], ["s", 14.6, 5.2], ["m", 20.4, 5.4, Vector3(3.2, 0, 0), 5.0], ["s", 28.6, 7.0], ["p", 33.6, 4.6, 18.0], ["s", 38.4, 9.8], ["s", 43.4, 5.2, 3.6]], "Puddingsprünge über die Sahneschlucht! Schwung holen und hoch hinaus!")
	g([-16, 3, 0, 0.5, 27, 0]); portal(4, 0.3, false); prop("kuchenhaus", 9, 0.2, -5.0, 0.85, {"turn": 0.0}); npc("lebkuchen", "Meister Zimtbart", 13.5, 0, 1.8, "Herzlich willkommen im Süßigkeitenland! Aber bitte nichts anknabbern. Vor allem nicht mich.\nTheo|Alles ist aus Kuchen! Sogar der Boden!\nFrüher war es hier schöner. Aber Kaiserin Karies-Schreck hat Obst verboten. Und Zähneputzen! Jetzt haben alle Bauchweh.\nIda|Das müssen wir ihr ausreden!\nVorsicht: Das Karamell auf dem Weg klebt fürchterlich. Und der Pudding wackelt!", {"flag": "intro", "card": "lebkuchen", "voice": "talk_lebkuchen", "auto_": true, "faces_left": true, "lines_after": "Karamell mag kein Zauberlicht. Dann wird es hart wie Bonbon!"})
	karamell(23, 0, 8.0); zone(21, 2, 6, "Klebriges Karamell! Hier kommt keiner hoch. Idas Zauberlicht ({1:bumper}) macht es für kurze Zeit hart.", {"hint_time": 7.0}); g([27, 3.7, 46, 3.7]); foe("gummi", 33, 3.7, 2.5); foe("muffin", 41, 3.7, 3.0); item("karte:gummi", 30, 7.0); coins(35, 5, 5); item("star", 38, 11.3)
	pudding(48.6, 3.4, {"bounce": 18.0}); zone(45, 5, 4, "Wackelpudding federt!"); g([51.2, 8, 71, 8]); coins(48.6, 6, 3, 0.0, 0.0); cp(1, 53.5, 8); foe("muffin", 57, 8, 2.0); pudding(64, 8.5, {"width": 3.0, "farbe": Color("7ae8ff")}); g([71, 17.5, 104, 17.5, 134, 6, 146, 6]); mover("lift", 68.4, 8.3, 3.0, {"travel": Vector3(0, 9.3, 0), "period": 9.0, "need_flag": "aufzug"}); kristall(74, 17.5, "aufzug", "Der Aufzug fährt! Theo, steig ein."); zone(62, 10, 7, "Superhüpfer: Ida hüpft auf dem Pudding. Theo macht daneben einen Bodenschlag ({0:ability}). Schwupp!", {"until_flag": "aufzug", "cam_dist": 21.0, "cam_pos": Vector3(3, 3.4, 0), "hint_time": 9.0})
	cp(2, 77, 17.5); quiz(85.5, 17.5, 3, ["Essen und Zähne", "Essen und Zähne", "Essen und Zähne"], "Meister Zimtbart", "quiz1", 1); npc("lebkuchen", "Meister Zimtbart", 80, 17.5, 1.7, "Halt! Hier geht es nur für schlaue Leckermäuler weiter!", {"voice": "talk_lebkuchen", "faces_left": true}); gate(94, 17.5, ["quiz1"])
	sturm(100, 17.5, 62, "roll", "kugel", "Kaugummikugeln rollen euch entgegen! Springt, haut drauf oder friert sie ein!"); zone(97, 19, 4, "Roll … roll … roll … Riecht ihr das? Kaugummi!"); coins(108, 17.4, 4); coins(119, 13, 4); g([149.4, 6, 160, 3, 169.5, 3]); g([169.5, 3, 206, 3, 238, 3]); coins(146, 8, 4, 1.0); coins(153, 6.6, 3)
	cp(3, 167, 3); karamell(177, 3, 9.0); foe("muffin", 177, 3, 3.0); item("karte:muffin", 173, 5.4); item("star", 181, 13.6, true); mover("cloudplat", 181, 6.2, 3.0, {"hidden": true}); foe("gross", 190, 3, 4.0, {"bild": "gummi", "flag": "gummi_weg", "keep": true}); gate(199, 3, ["gummi_weg"]); zone(185, 5, 5, "Ein RIESEN-Gummibär! Ida friert ihn ein ({1:attack}), Theo haut drauf ({0:attack}).", {"until_flag": "gummi_weg", "hint_time": 8.0})
	mover("cloudplat", 204, 6.4, 3.0); mover("cloudplat", 209, 9.2, 3.0); item("star", 209, 16.6); coins(203, 7.8, 3); chest(212, 3, "coins:20,gem:2"); portal(220, 3); prop("eistuete", 227, 3, -4.0, 1.1)
	finish()
func zucker2():
	welt("zucker", "zucker2", "Das Tortenschloss", "zucker", "zuckerabend", 224, -5.0, {}, {"fish": 0, "birds": 0, "butterflies": 4, "petal_a": Color("ff9ac8"), "petal_b": Color("c8a0ff"), "petal_tex": "p_star", "fireflies": true})
	arena(50.6, 2, 1.3, ["gummi,muffin", "muffin,muffin,gummi", "gross,gummi"], "gummi"); sammeltor(85.8, 2, 2.3, ["leiter", "fahrt", "licht"], {"foes": [["muffin", 24.0, 0]]}); waage(127.0, 10.4, 3.2, "gummi")
	steig(150, 10.4, 20, 25, [["s", 4.6, 3.2], ["s", 9.8, 6.3], ["b", 4.8, 13.0, 4.2, 14.8], ["s", 9.6, 16.2], ["w", 5.6, 21.5], ["s", 13.5, 23.6]]); zone(147.5, 12, 5, "Das Tortenschloss! Viele Stockwerke bis zur Kaiserin. Nur zusammen kommt ihr hinauf!", {"hint_time": 8.0}); cp(3.5, 148.6, 10.4); zweiwege(158.4, 10.4, 4.3, "gummi", "gummi")
	g([-16, 3, 0, 0.5, 30, 0]); portal(4, 0.3, false); for x in [9.5, 22.0]: prop("kuchenhaus", x, 0.2, -5.0, 0.9, {"turn": 0.0})
	npc("lebkuchen", "Meister Zimtbart", 14, 0, 1.8, "Seht ihr das Schloss dort hinten? Zwölf Stockwerke Torte!\nDie Kaiserin sitzt ganz oben und tut so, als hätte sie kein Bauchweh.\nIda|Dann bringen wir ihr das Zähneputzen bei!", {"flag": "intro", "voice": "talk_lebkuchen", "auto_": true, "faces_left": true}); foe("gummi", 21, 0, 2.5); foe("muffin", 27, 0, 2.0)
	mover("cloudplat", 33, 0.6, 3.2, {"travel": Vector3(3.6, 0, 0), "period": 6.0}); mover("cloudplat", 43.5, 1.4, 3.2, {"travel": Vector3(-2.4, 0, 0), "period": 5.0}); coins(33, 2.2, 8, 0.6, 1.4); g([47, 2, 66, 2]); cp(1, 49, 2)
	add(TeamCannon.new(), "Teamkanone", Vector3(57, 2, 0), {"targets": PackedVector2Array([Vector2(12, 5), Vector2(17, 7), Vector2(23, 2.6)]), "flag": "kanone"}); zone(56, 4, 12, "Die Kirschkanone! Ida lädt ({1:ability} halten), Theo zielt ({0:interact} halten) und feuert ({0:attack}).", {"until_flag": "kanone", "hint_time": 9.0}); add(Drawbridge.new(), "Zugbruecke", Vector3(66, 2, 0), {"length": 8.0, "flag": "kanone"}); add(Drawbridge.new(), "Zugbruecke", Vector3(82, 2, 0), {"length": 8.0, "flag": "kanone", "dir": -1.0}); coins(68, 3.1, 10, 0.0, 1.3); item("star", 74, 9.6)
	g([82, 2, 104, 2]); cp(2, 84, 2); foe("gummi", 91, 2, 2.5); karamell(97, 2, 6.0); foe("muffin", 97, 2, 2.5); pudding(107, 2.2, {"bounce": 18.0}); pudding(113.4, 5.4, {"bounce": 18.0, "farbe": Color("ffd84a")}); pudding(119.6, 8.0, {"bounce": 16.0, "farbe": Color("8af06a")}); coins(107, 5, 2, 0.0, 0.0); coins(113.4, 9, 2, 0.0, 0.0); item("star", 113.4, 13.9)
	g([123, 10.4, 150, 10.4]); cp(3, 125, 10.4); quiz(134, 10.4, 2, ["Essen und Zähne", "bild"], "Meister Zimtbart", "quiz1"); gate(142.5, 10.4, ["quiz1"]); chest(145.5, 10.4, "coins:25,gem:3")
	g([150, 10.4, 230, 10.4]); item("star", 153.5, 17.9, true); cp(4, 157, 10.4); bogen(161, 10.4); prop("kuchenhaus", 154, 10.6, -5.2, 1.0, {"turn": 0.0}); zone(159, 12, 5, "Hinter diesem Bogen thront die Kaiserin. Geht gemeinsam hinein!", {"until_flag": "boss"})
	boss("kaiserin", 177, 10.4, {"arena": 12.5}); prop("kuchenhaus", 171, 10.6, -7.0, 1.7, {"turn": 0.0}); prop("kuchenhaus", 183, 10.6, -7.0, 1.7, {"turn": 0.0}); portal(204, 10.4, true, {"need_flag": "boss", "color": STERN}); zone(199, 12, 6, "Der fünfte Sternsplitter! Nur noch einer fehlt!")
	finish()

# ================================================================== Welt 6: Weltraumstation
const KOPF := {"rotation": Vector3(PI, 0, 0)}
func all_deko(x0: float, x1: float, y := 0.0):
	var x := x0 + 1.5
	while x < x1: prop(["konsole", "lampe", "crystal_blue", "kuppel", "schuessel", "crystal_pink", "lampe"][r.randi() % 7], x, y - 0.4, r.randf_range(-5.2, -3.8), r.randf_range(0.8, 1.1), {"turn": r.randf_range(-20, 20)}); x += r.randf_range(3.5, 6.0)
const SPACE_BD := {"water_y": -14.0, "planeten": true}
const SPACE_LF := {"fish": 0, "birds": 0, "butterflies": 0, "petals": false, "shafts": 0, "fireflies": true, "water_y": -14.0}
func weltall1():
	welt("weltall", "weltall1", "Oben ist unten", "weltall", "weltall", 222, -10.0, SPACE_BD.duplicate(), SPACE_LF.duplicate(), {"grav": 0.72, "max_y": 24.0})
	sortieren(20.8, 0, 0.5, "himmel"); sammeltor(66.0, 0, 1.3, ["fahrt", "leiter", "takt"], {"foes": [["drohne", 24.0, 2.4]]}); arena(97.5, 0, 2.3, ["drohne,drohne", "drohne,drohne,drohne"])
	steig(119, 0, 18, 17, [["s", 4.6, 4.6], ["m", 9.4, 9.0, Vector3(1.6, 0, 0), 5.0], ["w", 4.6, 15.0], ["s", 11.8, 16.2]]); cp(2.5, 117.8, 0); zone(117.2, 2, 3, "Der Schacht nach draußen! Mit wenig Schwerkraft springt ihr riesig hoch.", {"hint_time": 7.0}); zweiwege(197.5, 0, 3.5, "drohne", "drohne")
	g([-16, 2, 0, 0, 33, 0]); portal(4, 0, false); npc("alien", "Blubb", 12, 0, 1.8, "Blubb!\nTheo|Äh … hallo?\nBlubb blubb. BLUBB!\nIda|Ich glaube, das heißt: Schön, euch zu sehen!\nBlubb.", {"flag": "intro", "card": "alien", "voice": "talk_alien", "auto_": true, "faces_left": true, "lines_after": "Blubb! (Er winkt mit allen drei Armen.)"})
	npc("mondmaus", "Astromaus Selene", 19, 0, 1.6, "Er sagt: Vorsicht, in der Station spinnt die Schwerkraft! Tretet auf ein Pfeilfeld, und OBEN ist UNTEN.\nTheo|Wir laufen an der Decke? Wie cool ist das denn!\nUnd ganz hinten putzt ein Roboter. Der ist so allein, dass er mit seinem Eimer redet.", {"card": "mondmaus", "voice": "talk_maus", "faces_left": true, "flag": "maus"}); coins(23, 1.2, 5, 1.4); foe("drohne", 28, 2.4, 2.5); zone(23, 2, 5, "Hier seid ihr federleicht! Eure Sprünge gehen viel höher.")
	# Flip-Einführung
	deck(33, 44, 0); deck(34, 66, 8); deck(53, 78, 0); all_deko(34, 43); all_deko(54, 66); feld(41.5, 0); feld(57, 7, true); zone(39, 2, 5, "Ein Schwerkraftfeld! Stellt euch darauf, und ihr fallt nach OBEN."); coins(44, 6.2, 8, 0.0, 1.3); item("star", 48.5, 2.6); foe("drohne", 62, 2.2, 2.0); item("karte:drohne", 61, 4.4)
	# Rätsel: Platte an der Decke
	cp(1, 64.5, 0); deck(66, 96, 8); deck(74, 77, 5.2, 5.2); feld(70, 0); platte(75.5, 7, "platte1", KOPF.duplicate()); feld(80.5, 7, true); deck(78, 100, 0); laser(85, 0, 7, {"periode": 0.0, "off_flag": "platte1,tor1"}); kristall(89.5, 0, "tor1", "Der Laser ist aus! Theo, komm rüber!"); zone(72, 4, 10, "Theo drückt oben die schwere Platte, dann geht der Laser aus. Ida läuft weiter und weckt den Kristall ({1:ability}).", {"until_flag": "tor1", "cam_dist": 20.0, "cam_pos": Vector3(6, 0, 0), "hint_time": 10.0}); all_deko(79, 96)
	cp(2, 95, 0); deck(100, 119, 0); deck(119, 121, 0, 17.0); all_deko(98, 118); quiz(105.5, 0, 3, ["Weltraum", "Planeten", "Weltraum"], "Astromaus Selene", "quiz1", 2); gate(114.5, 0, ["quiz1"])
	# Außenhaut
	zone(120, 2, 3, "Ein Weltraumspaziergang! Schön weit springen."); mover("deck", 124, 1.2, 3.4, {"travel": Vector3(3, 0, 0), "period": 5.5}); mover("deck", 133.5, 3.0, 3.4, {"travel": Vector3(0, 2.4, 0), "period": 5.0}); mover("deck", 140.5, 2.4, 3.4); coins(123, 3.4, 5, 1.0, 1.4); foe("drohne", 136, 8.4, 2.0); item("star", 140.5, 11.8)
	deck(145, 164, 0); deck(147, 176, 8); cp(3, 146.5, 0); laser(151, 0, 7, {"periode": 3.0}); laser(155, 0, 7, {"periode": 3.0, "phase": 0.5}); zone(148, 2, 3, "Laser! Wartet, bis das Licht ausgeht."); feld(161.5, 0); feld(173.5, 7, true); deck(171, 184, 0); deck(180, 196, 8); feld(181.5, 0); feld(193.5, 7, true); deck(190, 228, 0); coins(163, 6.2, 6, 0.0, 1.4); coins(183, 6.2, 6, 0.0, 1.4); item("star", 187, 2.8, true); all_deko(172, 183); all_deko(194, 212); foe("drohne", 178, 2.4, 2.0)
	chest(204, 0, "coins:20,gem:2"); portal(212, 0); prop("rakete", 220, -0.2, -4.6, 1.2, {"turn": 0.0})
	finish()
func weltall2():
	welt("weltall", "weltall2", "Der einsame Putzroboter", "weltall", "nebel", 206, -10.0, SPACE_BD.duplicate(), SPACE_LF.duplicate(), {"grav": 0.72, "max_y": 24.0})
	zweiwege(40.8, 0, 1.3, "drohne", "drohne")
	steig(69.4, 0, 18, 18, [["s", 4.6, 4.6], ["s", 10.0, 9.4], ["w", 4.6, 16.4], ["s", 11.2, 17.0]]); zone(68.5, 2, 2, "Hoch hinauf ins Wartungsdeck!", {"hint_time": 5.0}); sammeltor(75.2, 0, 2.3, ["wolke", "licht", "treppe"], {"foes": [["drohne", 20.0, 2.4]]}); arena(126.0, 0, 3.3, ["drohne,drohne", "drohne,drohne", "drohne,drohne,drohne"])
	parcours(136.8, 0, 3.7, 52, [["m", 10.0, 1.4, Vector3(3.4, 0, 0), 5.0], ["s", 18.4, 4.0], ["t", 24.0, 6.4, 0], ["t", 29.4, 6.4, 1], ["s", 35.0, 9.6], ["m", 41.0, 5.6, Vector3(3.0, 0, 0), 5.0]], "Ein letzter Spaziergang im All. Weite Sprünge, und kurz warten, wenn Platten blinken!")
	deck(-14, 42, 0); portal(4, 0, false); all_deko(7, 40); npc("mondmaus", "Astromaus Selene", 12, 0, 1.6, "Psst! Hört ihr das Wischen? Wisch, wisch, wisch. Tag und Nacht.\nDas ist Wischbert 3000. Alle sind weggeflogen, und niemand hat ihm Bescheid gesagt.\nIda|Das ist aber traurig.\nEr hat den letzten Sternsplitter. Seid nett zu ihm, ja?", {"flag": "intro", "voice": "talk_maus", "auto_": true, "faces_left": true}); foe("drohne", 18, 2.4, 2.5)
	deck(20, 42, 8); kurbel(23.5, 0, "strom", {"text": "Halten: Strom abdrehen"}); for x in [28.0, 31.0]: laser(x, 0, 7, {"periode": 0.0, "off_flag": "strom,strom_aus"})
	kristall(36, 0, "strom_aus", "Die Laser sind aus. Weiter geht's!"); zone(24, 2, 8, "Theo dreht den Strom ab ({0:interact} halten). Ida läuft durch und weckt den Kristall ({1:ability}).", {"until_flag": "strom_aus", "hint_time": 8.0})
	cp(1, 39.5, 0); zone(40.5, 2, 3, "Blinkende Platten im Takt der Station!"); for i in 6: takt(45.2 + i * 4.3, 0.6 + 0.4 * (i % 3), i % 2, {"width": 3.5, "takt": 4.0, "farbe": Color("6ad8ff")})
	coins(45.2, 2.6, 6, 0.0, 4.3); item("star", 53.8, 10.6); deck(69.4, 71.4, 0, 18.0); deck(71.4, 104, 0); all_deko(72, 92); cp(2, 73.5, 0); quiz(82, 0, 2, ["Weltraum", "bild"], "Astromaus Selene", "quiz1"); gate(90, 0, ["quiz1"])
	# Zwei Wege
	deck(92, 126, 8); deck(100, 103, 5.4, 5.4); platte(94.5, 0, "platte2"); feld(97.5, 0, false, "platte2,feld_an"); kristall(107.5, 7, "feld_an", "Das Schwerkraftfeld bleibt an! Theo, jetzt du.", KOPF.duplicate()); feld(111, 7, true); zone(95, 2, 7, "Das Feld braucht Strom! Theo bleibt auf der Platte stehen, Ida läuft an die Decke und weckt den Kristall.", {"until_flag": "feld_an", "cam_dist": 19.0, "cam_pos": Vector3(5, 1.4, 0), "hint_time": 9.0}); deck(104, 190, 0)
	laser(115, 0, 7, {"periode": 3.0}); laser(119, 0, 7, {"periode": 3.0, "phase": 0.5}); item("star", 101.5, 6.2, true); foe("drohne", 112, 2.4, 2.0)
	cp(3, 124, 0); all_deko(122, 136); npc("alien", "Blubb", 130, 0, 1.8, "Blubb. (Er zeigt nach rechts und macht ein trauriges Gesicht.)\nIda|Keine Angst. Niemand muss allein bleiben.", {"voice": "talk_alien", "faces_left": true}); chest(134, 0, "coins:30,gem:5"); item("star", 130.5, 9.4, true); zone(137, 2, 3, "Wisch, wisch, wisch … Da ist er.", {"until_flag": "boss"})
	deck(140, 170, 9); boss("putzbot", 154, 0, {"arena": 12.5, "decke": 8.0}); feld(144.5, 0); feld(163.5, 0); feld(148.5, 8, true); feld(159.5, 8, true); feld(168.2, 8, true); all_deko(143, 166)
	portal(181, 0, true, {"need_flag": "boss", "color": STERN}); zone(176, 2, 6, "ALLE sechs Sternsplitter! Das große Weltenportal öffnet sich!"); prop("rakete", 188, -0.2, -4.8, 1.2, {"turn": 0.0})
	finish()
