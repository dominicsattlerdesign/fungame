extends Node
## Spielstand, Einstellungen, Team-Inventar, Fortschritt.
signal changed
signal quality_changed
signal toast(text: String, icon: String)
const SAVE := "user://spielstand.json"
const SETTINGS := "user://einstellungen.json"
const LEVELS := [
 {"id": "wald1", "name": "Lichtung am Portal", "scene": "res://levels/wald1.tscn"},
 {"id": "wald2", "name": "Schlucht der Wasserfälle", "scene": "res://levels/wald2.tscn"},
 {"id": "wald3", "name": "Reich des Pilzkönigs", "scene": "res://levels/wald3.tscn"},
 {"id": "meer1", "name": "Das bunte Riff", "scene": "res://levels/meer1.tscn"},
 {"id": "meer2", "name": "Liebeslied der Tiefe", "scene": "res://levels/meer2.tscn"},
 {"id": "dino1", "name": "Ritt durchs Dino-Tal", "scene": "res://levels/dino1.tscn"},
 {"id": "dino2", "name": "Der Vulkan hat Rhythmus", "scene": "res://levels/dino2.tscn"},
 {"id": "wolken1", "name": "Straßen aus Wind", "scene": "res://levels/wolken1.tscn"},
 {"id": "wolken2", "name": "Der große Uhrturm", "scene": "res://levels/wolken2.tscn"},
 {"id": "zucker1", "name": "Die klebrige Allee", "scene": "res://levels/zucker1.tscn"},
 {"id": "zucker2", "name": "Das Tortenschloss", "scene": "res://levels/zucker2.tscn"},
 {"id": "weltall1", "name": "Oben ist unten", "scene": "res://levels/weltall1.tscn"},
 {"id": "weltall2", "name": "Der einsame Putzroboter", "scene": "res://levels/weltall2.tscn"}]
const WORLDS := [["wald", "Zauberwald", 0, 3], ["meer", "Unterwasserreich", 3, 2], ["dino", "Dino-Tal", 5, 2], ["wolken", "Wolkenstadt", 7, 2], ["zucker", "Süßigkeitenland", 9, 2], ["weltall", "Weltraumstation", 11, 2]]
const HEROES := ["Mika", "Luma"]
const COLORS := [Color("ff8a2a"), Color("9a6bff")]
## Kostüme: hue = Farbverschiebung, sat/val = Sättigung/Helligkeit, hut = Sprite-Name, spur = Partikelspur
const COSTUMES := {
 "m0": {"hero": 0, "name": "Abenteuerjacke", "hue": 0.0, "preis": 0},
 "m1": {"hero": 0, "name": "Waldläufer", "hue": 0.27, "sat": 0.9, "val": 0.85, "preis": 40},
 "m2": {"hero": 0, "name": "Meeresblau", "hue": 0.52, "sat": 0.95, "preis": 40},
 "m3": {"hero": 0, "name": "Himbeerheld", "hue": 0.87, "preis": 70, "hut": "blumen"},
 "m4": {"hero": 0, "name": "Pilzritter", "hue": 0.72, "preis": -1, "hut": "krone", "spur": "p_star"},
 "m5": {"hero": 0, "name": "Tiefseetaucher", "hue": 0.46, "preis": -1, "hut": "taucher", "spur": "p_bubble"},
 "m6": {"hero": 0, "name": "Dinoforscher", "hue": 0.22, "sat": 0.85, "preis": -1, "hut": "dino"},
 "m7": {"hero": 0, "name": "Erfinder", "hue": 0.94, "sat": 0.75, "val": 0.9, "preis": -1, "hut": "zylinder"},
 "m8": {"hero": 0, "name": "Zuckerbäcker", "hue": 0.82, "sat": 0.8, "val": 1.1, "preis": -1, "hut": "cupcake", "spur": "p_flake"},
 "m9": {"hero": 0, "name": "Raumpilot", "hue": 0.6, "sat": 0.75, "val": 1.1, "preis": -1, "hut": "astronaut", "spur": "p_star"},
 "l0": {"hero": 1, "name": "Sternenrobe", "hue": 0.0, "preis": 0},
 "l1": {"hero": 1, "name": "Smaragdzauber", "hue": 0.63, "sat": 0.9, "preis": 40},
 "l2": {"hero": 1, "name": "Feuerfunke", "hue": 0.27, "preis": 40},
 "l3": {"hero": 1, "name": "Eisblume", "hue": 0.78, "sat": 0.8, "val": 1.15, "preis": 70, "spur": "p_flake"},
 "l4": {"hero": 1, "name": "Pilzhoheit", "hue": 0.16, "preis": -1, "hut": "krone", "spur": "p_star"},
 "l5": {"hero": 1, "name": "Meerjungmagie", "hue": 0.72, "preis": -1, "hut": "taucher", "spur": "p_bubble"},
 "l6": {"hero": 1, "name": "Urzeitzauber", "hue": 0.5, "sat": 0.9, "preis": -1, "hut": "dino"},
 "l7": {"hero": 1, "name": "Uhrwerkmagierin", "hue": 0.36, "sat": 0.8, "preis": -1, "hut": "zylinder"},
 "l8": {"hero": 1, "name": "Tortenfee", "hue": 0.12, "sat": 0.8, "val": 1.1, "preis": -1, "hut": "cupcake", "spur": "p_flake"},
 "l9": {"hero": 1, "name": "Sternennebel", "hue": 0.92, "sat": 0.95, "preis": -1, "hut": "astronaut", "spur": "p_star"}}
const CARDS := {
 "pilz": {"name": "Frechpilz", "text": "Klaut gern Socken. Wer ihm auf den Hut hüpft, macht Puff!"}, "schleim": {"name": "Wabbelschleim", "text": "Schmeckt nach Waldmeister. Behauptet er zumindest."}, "eule": {"name": "Professor Eulalius", "text": "Weiß alles. Außer, wo seine Brille ist (auf dem Schnabel)."},
 "schnecke": {"name": "Schnarchschnecke", "text": "Hat 1987 mit Gähnen angefangen und ist noch nicht fertig."}, "eichhorn": {"name": "Händler Nussbaum", "text": "Tauscht Münzen gegen Mode. Nüsse gibt er nie her!"}, "flatter": {"name": "Flatterdrache", "text": "Zu klein zum Feuerspucken. Übt aber jeden Tag."},
 "fuchs": {"name": "Blaufuchs", "text": "Wechselt die Farbe je nach Laune. Heute: Blaubeere."}, "igel": {"name": "Igelina Blütenstich", "text": "Trägt ihren Garten immer bei sich."}, "frosch": {"name": "Quakmeister Willi", "text": "Kann drei Lieder. Alle heißen Quak."}, "koenig": {"name": "König Grummelpilz", "text": "Grummelt nur, weil ihm ein Sternsplitter auf die Krone fiel."},
 "seepferd": {"name": "Kapitänin Schaumkrönchen", "text": "Hat 14 Meere befahren. Rückwärts, weil sie sich verschwommen hat."}, "krabbe": {"name": "Klapperkrabbe", "text": "Läuft seitwärts, weil geradeaus jeder kann."}, "kugelfisch": {"name": "Pustebacke", "text": "Hält die Luft an, seit jemand Buh gesagt hat."}, "qualle": {"name": "Quirina Qualle", "text": "Leuchtet im Dunkeln und winkt gern jemandem zu."}, "krake": {"name": "Krakovius", "text": "Acht Arme, drei Herzen und ein Liebeslied."},
 "langhals": {"name": "Oma Brontina", "text": "Sieht jedes Unwetter drei Tage früher."}, "raptor": {"name": "Flitzeraptor", "text": "Rennt so schnell, dass er manchmal vor sich selbst ankommt."}, "ptero": {"name": "Segelsaurier", "text": "Seine Landungen übt er seit der Kreidezeit."}, "trike": {"name": "Trixi", "text": "Drei Hörner, ein Sattel und immer Hunger auf Farn."}, "trex": {"name": "Rexi Rumpelzahn", "text": "Gefährlichster Räuber der Urzeit. Hat Angst vorm Zahnarzt."},
 "hamster": {"name": "Turbo Hamsterle", "text": "Treibt die ganze Stadt an. Überstunden: 4 000."}, "schaf": {"name": "Wolkenschaf", "text": "Wer es zählt, schläft ein. Es selbst schläft beim Zählen ein."}, "uhrvogel": {"name": "Tickvogel", "text": "Kommt immer pünktlich. Leider zur falschen Uhrzeit."}, "uhrmacher": {"name": "Meister Tickotack", "text": "Hat an alles gedacht. Und dann alles vergessen."},
 "lebkuchen": {"name": "Meister Zimtbart", "text": "Backt Brötchen und hat Angst vor Tee."}, "gummi": {"name": "Gummibert", "text": "Fällt hin, federt hoch, freut sich."}, "muffin": {"name": "Muffelmuffin", "text": "Schlecht gelaunt, aber unten noch warm."}, "kaiserin": {"name": "Kaiserin Karies-Schreck", "text": "Neues Gesetz: Torte nur am Sonntag."},
 "alien": {"name": "Blubb vom Planeten Blubb", "text": "Sagt Blubb und meint: Schön, euch zu sehen!"}, "drohne": {"name": "Piepsdrohne", "text": "Bewacht den Mülleimer. Sehr, sehr ernsthaft."}, "mondmaus": {"name": "Astromaus Selene", "text": "Ist wegen des Käses gekommen. Und wegen der Aussicht geblieben."}, "putzbot": {"name": "Wischbert 3000", "text": "Sauberster Freund des Universums."}}
const PLANTS := {"glockenblume": "Mondglocke", "sonnenauge": "Sonnenauge", "funkelfarn": "Funkelfarn", "himbeere": "Lachbeere", "schirmpilz": "Regenschirmpilz"}
const FOSSILS := {"ammonit": "Schneckenstein", "urfisch": "Urzeit-Spirale", "farn": "Uralt-Ringel", "trilobit": "Panzerkäferstein", "dinozahn": "Riesenzahn", "bernstein": "Mücke im Bernstein"}
const ERFOLGE := {"erstes": "Weltenspringer!|Das erste Kapitel geschafft", "quiz": "Schlaue Köpfe|5 Fragen beim ersten Versuch richtig", "sammler": "Schatzsucher|100 Münzen gesammelt", "karten": "Kreaturenfreunde|Alle Kreaturenkarten gefunden", "koenig": "Königsfreunde|König Grummelpilz aufgemuntert", "krake": "Liebesboten|Krakovius glücklich gemacht", "trex": "Zahnärzte|Rexis Wackelzahn gezogen", "uhrmacher": "Pünktlich!|Meister Tickotack geholfen", "kaiserin": "Saubere Sache|Der Kaiserin Zähneputzen beigebracht", "putzbot": "Bester Freund|Wischbert ist nicht mehr allein", "alle": "Weltenretter|Alle sechs Sternsplitter gefunden", "blumen": "Grüner Daumen|Igelina geholfen", "team": "Superteam|5-mal per Räuberleiter gesprungen", "sterne": "Sternenfänger|Alle 39 Sterne gefunden"}
var settings := {"musik": 0.7, "effekte": 0.9, "quality": 2, "auto": true, "licht": 2, "fullscreen": true, "easy": false, "vorlesen": false, "rumble": true}
var data := {}
var state := "menu"

func fresh() -> Dictionary: return {"version": 1, "level": 0, "checkpoint": 0, "unlocked": 1, "done": [], "coins": 0, "coins_total": 0, "gems": 0, "stars": 0, "taken": {}, "flags": {}, "karten": [], "pflanzen": [], "fossilien": [], "costumes": ["m0", "l0"], "wear": ["m0", "l0"], "erfolge": [], "quiz_first": 0, "boosts": 0, "time": 0.0, "roles": [0, 1], "schluessel": 0, "artefakte": []}
var _warm: Array = []
## Alle Shader vor dem ersten Bild übersetzen. Sonst kann die Engine beim Nachladen im laufenden Bild selten stehen bleiben (Sperre zwischen Haupt- und Hilfsthreads).
func _shader_vorladen():
	if DisplayServer.get_name() == "headless": return
	for f in ResourceLoader.list_directory("res://shaders"): if f.ends_with(".gdshader"): var sh: Shader = load("res://shaders/" + f); sh.get_shader_uniform_list(); _warm.append(sh)
	for a in [true, false]: _warm.append(Fx.mat("p_glow", a))
func _ready():
	_shader_vorladen()
	process_mode = Node.PROCESS_MODE_ALWAYS; data = fresh()
	var s = _read(SETTINGS); if s: settings.merge(s, true); settings.quality = int(settings.quality)
	if s and not s.has("licht") and settings.auto: settings.quality = 2   # neue Beleuchtung: einmal die schönste Stufe versuchen
	load_game(); apply_settings()
func _read(p: String):
	if not FileAccess.file_exists(p): return null
	return JSON.parse_string(FileAccess.get_file_as_string(p))
func _write(p: String, d: Dictionary):
	# erst in eine temporäre Datei, dann umbenennen: kein defekter Spielstand bei Absturz
	var f := FileAccess.open(p + ".tmp", FileAccess.WRITE); if not f: push_error("Speichern fehlgeschlagen: " + p); return
	f.store_string(JSON.stringify(d, "\t")); f.close(); DirAccess.rename_absolute(p + ".tmp", p)
func has_save() -> bool: return FileAccess.file_exists(SAVE)
func load_game():
	var d = _read(SAVE)
	if d is Dictionary: data = fresh(); data.merge(d, true)
	for k in ["level", "checkpoint", "unlocked", "coins", "coins_total", "gems", "stars", "quiz_first", "boosts", "schluessel"]: data[k] = int(data[k])
	data.roles = data.roles.map(func(x): return int(x))
	# ältere Spielstände (nur Welt 1): nächstes Kapitel freischalten
	for i in LEVELS.size() - 1: if data.done.has(LEVELS[i].id) and data.unlocked < i + 2: data.unlocked = i + 2; data.level = i + 1; data.checkpoint = 0
func save(): _write(SAVE, data)
func save_settings(): _write(SETTINGS, settings)
func new_game():
	var w = data.wear; var r = data.roles; data = fresh(); data.roles = r; if w.all(func(c): return data.costumes.has(c)): data.wear = w
	save()
func apply_settings():
	Snd.set_vol("Musik", settings.musik); Snd.set_vol("Effekte", settings.effekte); Snd.set_vol("Umgebung", settings.effekte * 0.8)
	if DisplayServer.get_name() != "headless" and not OS.has_feature("editor") and not OS.get_cmdline_user_args().has("--fenster"): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	var vp := get_viewport(); vp.msaa_3d = [Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_4X][settings.quality]; vp.scaling_3d_scale = [0.77, 1.0, 1.0][settings.quality]; vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if settings.quality == 0 else Viewport.SCALING_3D_MODE_BILINEAR
	RenderingServer.directional_shadow_atlas_set_size([2048, 4096, 4096][settings.quality], true); quality_changed.emit()
# --- Inventar
func taken(id: String) -> bool: return data.taken.has(id)
func take(id: String): data.taken[id] = true
func add_coin(n := 1):
	data.coins += n; data.coins_total += n; if data.coins_total >= 100: erfolg("sammler")
	changed.emit()
func add_to(list: String, id: String, label: String, icon: String):
	if not data[list].has(id): data[list].append(id); toast.emit(label, icon)
	if data.karten.size() >= CARDS.size(): erfolg("karten")
	changed.emit()
func card(id: String): if not data.karten.has(id): add_to("karten", id, "Neue Kreaturenkarte: " + CARDS[id].name, "karte"); Snd.sfx("pickup")
func erfolg(id: String):
	if data.erfolge.has(id): return
	data.erfolge.append(id); toast.emit("Erfolg: " + ERFOLGE[id].get_slice("|", 0), "pokal"); Snd.sfx("star")
func unlock_costume(id: String): if not data.costumes.has(id): data.costumes.append(id); toast.emit("Neues Kostüm: " + COSTUMES[id].name, "kostuem"); changed.emit()
func hero_of(p: int) -> int: return data.roles[p]
func player_of(h: int) -> int: return data.roles.find(h)
func costume_of(h: int) -> Dictionary: return COSTUMES[data.wear[h]]
func speak(t: String):
	if not settings.vorlesen or not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH): return
	var v := DisplayServer.tts_get_voices_for_language("de"); if v.size() > 0: DisplayServer.tts_stop(); DisplayServer.tts_speak(t, v[0], 80, 1.0, 0.95)
func goto_level(i: int, cp := 0): data.level = i; data.checkpoint = cp; save(); change(LEVELS[i].scene)
func change(scene: String):
	get_tree().paused = false; await Fade.out(); get_tree().change_scene_to_file(scene); await get_tree().process_frame; Fade.in_()
func _notification(w): if w == NOTIFICATION_WM_CLOSE_REQUEST and data.size() > 0: save()
