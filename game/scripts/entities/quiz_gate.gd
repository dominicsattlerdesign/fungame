@tool
class_name QuizGate extends Entity
## Wissensfragen in der Spielwelt: drei Zaubertüren (style "tueren") oder Seerosen-Plattformen ("teich").
## Beide Spieler stellen sich gemeinsam vor/auf eine Antwort. Falsch = lustige Erklärung, neuer Versuch.
@export var count := 3
@export var difficulty := 1
@export var filters: PackedStringArray = ["", "bild", ""]
@export_enum("tueren", "teich") var style := "tueren"
@export var flag := "quiz1"
@export var spacing := 3.4
@export var asker := "Professor Eulalius"
var doors: Array = []
var labels: Array = []
var pads: Array = []
var q := {}
var n := 0
var active := false
var busy := false
var sel := -1
var sel_t := 0.0
var dead := [false, false, false]
var tries := 0
var first := 0
const COL := [Color("ff6a5a"), Color("ffc83a"), Color("5ac8ff")]
func off(i: int) -> Vector3: return Vector3((i - 1) * spacing, 0, 0)
func build():
	for i in 3:
		if style == "tueren": var d := Mat.inst("door", self, off(i) + Vector3(0, 0, -1.5), 1.15); d.set_instance_shader_parameter("icol", COL[i]); doors.append(d); labels.append(label("", 52, off(i) + Vector3(0, 3.75, -1.3))); 
		else: var d := Mat.inst("cloudplat", self, off(i), 1.0); doors.append(d); labels.append(label("", 52, off(i) + Vector3(0, 2.6, -1.2))); var b := body(Vector3(2.8, 0.3, 2), off(i) + Vector3(0, -0.15, 0), 4, "anim"); b.add_to_group("oneway"); b.set_meta("top", func(): return b.global_position.y + 0.15); pads.append(b)
		var g := Mat.inst("plate", self, off(i) + Vector3(0, -0.12 if style == "tueren" else -0.05, 0), 1.0); g.set_instance_shader_parameter("icol", COL[i]); g.visible = style == "tueren"; labels[i].modulate = COL[i].lightened(0.6)
func start(): if lvl.flag(flag): n = count; for d in doors: d.set_instance_shader_parameter("amt", 0.0)
func done() -> bool: return n >= count
func _process(_d): if not ed() and (active or lvl.hud.sign_of == self): lvl.hud.sign_of = self if active else null; lvl.hud.quiz_signs(self)
func _physics_process(d):
	if ed() or done() or busy or lvl.cut: return
	if not active:
		if lvl.players.all(func(p): return p.alive() and absf(p.global_position.x - global_position.x) < spacing + 5.5 and absf(p.global_position.y - global_position.y) < 5.5): active = true; ask()
		return
	var at := []
	for p in lvl.players:
		var w := -1; for i in 3: if p.alive() and (p.is_on_floor() or p.swim) and absf(p.global_position.x - (global_position.x + off(i).x)) < 1.25 and absf(p.global_position.y - global_position.y) < (1.0 if not p.swim else 2.6): w = i
		at.append(w)
	var s: int = at[0] if at[0] == at[1] and at[0] >= 0 and not dead[at[0]] else -1
	if s != sel: sel = s; sel_t = 0
	if sel >= 0:
		sel_t += d; if sel_t >= 1.5: answer(sel)
	lvl.hud.quiz_progress(sel, sel_t / 1.5, at)
	for i in 3: doors[i].set_instance_shader_parameter("energy", 1.0 + (sel_t * 0.5 if i == sel else 0.0)); labels[i].scale = Vector3.ONE * (1.0 + (0.18 if i == sel else 0.0))
	if lvl.players.all(func(p): return absf(p.global_position.x - global_position.x) > spacing + 9): active = false; lvl.hud.quiz_hide(); lvl.cam.zone = {}
func ask():
	tries = 0; dead = [false, false, false]; q = Quiz.next(difficulty, filters[n % filters.size()] if filters.size() > 0 else ""); lvl.cam.zone = {"pos": global_position + Vector3(0, 1.6, 0), "dist": 15.5, "w": 0.75}; lvl.hud.quiz_show(q, asker, n + 1, count); Game.speak(q.frage); Snd.sfx("talk_owl", -4)
	if q.has("ton"): Snd.sfx(q.ton)
	for i in 3: labels[i].text = _wrap(q.antworten[i]); labels[i].modulate = COL[i].lightened(0.6); doors[i].visible = true; doors[i].scale = Vector3.ONE * (1.15 if style == "tueren" else 1.0); if style == "tueren": doors[i].set_instance_shader_parameter("amt", 1.0)
func _wrap(t: String) -> String:
	if t.length() < 15 or not t.contains(" "): return t
	var a := ""; var b := ""
	for x in t.split(" "):
		if a.length() + x.length() <= t.length() / 2 + 2 and b == "": a += x + " "
		else: b += x + " "
	return a.strip_edges() + "\n" + b.strip_edges()
func answer(i: int):
	busy = true; sel = -1; sel_t = 0; tries += 1
	if i == int(q.richtig):
		Snd.sfx("success"); Fx.confetti(self, global_position + off(i) + Vector3(0, 2, 0)); for p in lvl.players: p.pup.play("cheer", 1.3)
		if tries == 1: first += 1; Game.data.quiz_first += 1; lvl.stats.quiz += 1; Game.add_coin(5); if Game.data.quiz_first >= 5: Game.erfolg("quiz")
		lvl.hud.quiz_result(true, q.erklaerung); Game.speak("Richtig! " + q.erklaerung); await lvl.wait(3.2); n += 1
		if done():
			lvl.hud.quiz_hide(); lvl.cam.zone = {}; lvl.set_flag(flag, true, true); Snd.sfx("star"); for l in labels: l.text = ""
			if style == "tueren": for d in doors: d.set_instance_shader_parameter("amt", 0.0)
		else: ask()
	else:
		Snd.sfx("wrong"); dead[i] = true; labels[i].modulate = Color(0.6, 0.6, 0.65); 
		if style == "tueren": doors[i].set_instance_shader_parameter("amt", 0.15); Fx.poof(self, global_position + off(i) + Vector3(0, 1.5, -1))
		else: Fx.splash(self, global_position + off(i))
		for p in lvl.players: p.velocity = Vector3(0, 10, 0); p.pup.play(["laugh", "shock"][randi() % 2], 1.2)
		var joke: String = ["Hoppla! Das war die Kitzeltür!", "Pffft! Da saß nur ein Pups-Pilz drin.", "Knapp daneben! Die Tür kichert.", "Huch! Falsch, aber mutig!"].pick_random(); lvl.hud.quiz_result(false, joke + " " + q.get("tipp", "Überlegt noch mal zusammen!")); Game.speak(joke); await lvl.wait(2.6); lvl.hud.quiz_show(q, asker, n + 1, count)
	busy = false
