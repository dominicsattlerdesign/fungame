@tool
class_name Uhrraetsel extends Entity
## Turmuhr stellen: drei Uhrzeiten nacheinander. Kurzer Zeiger = Mika, langer Zeiger = Luma.
@export var flag := "uhr"
@export var zeiten: PackedStringArray = ["3:00", "7:30", "10:15"]
const TEXT := {0: "%d Uhr", 30: "halb %d", 15: "Viertel nach %d", 45: "Viertel vor %d"}
var h := 12
var mi := 0          ## in Fünfer-Schritten 0..11
var n := 0
var ok := 0.0
var zh: MeshInstance3D
var zm: MeshInstance3D
var tafel: Label3D
var griffe: Array = []
func build():
	Mat.inst("zifferblatt", self, Vector3(0, 5.0, -2.4), 1.15); Mat.inst("zahnrad_kupfer", self, Vector3(-3.6, 3.6, -2.8), 1.0); Mat.inst("zahnrad_klein", self, Vector3(3.5, 6.4, -2.8), 1.1); zh = Mat.inst("zeiger_kurz", self, Vector3(0, 5.0, -2.0), 1.1); zm = Mat.inst("zeiger_lang", self, Vector3(0, 5.0, -1.9), 1.05); light(Color("ffe0a0"), 2.0, 9.0, Vector3(0, 5, 1))
	for i in 12: var a := TAU * (i + 1) / 12.0; var l := label(str(i + 1), 74, Vector3(sin(a) * 1.55 * 1.15, 5.0 + cos(a) * 1.55 * 1.15, -2.05), Color("3a2a5a")); l.outline_size = 0
	tafel = label("", 96, Vector3(0, 8.6, -2.0), Color("fff0b0"))
	for i in 2: var g := Uhrgriff.new(); g.uhr = self; g.hero = i; g.name = "Griff%d" % i; g.position = Vector3(-3.4 + 6.8 * i, 0, 0); add_child(g); griffe.append(g)
func start(): _neu(); if lvl.flag(flag): n = zeiten.size(); tafel.text = "Danke!"
func ziel() -> Array: var z := zeiten[mini(n, zeiten.size() - 1)]; return [int(z.get_slice(":", 0)), int(z.get_slice(":", 1))]
func satz() -> String: var z := ziel(); return TEXT[z[1]] % (z[0] if z[1] in [0, 15] else (z[0] % 12 + 1))
func _neu(): tafel.text = "Stellt die Uhr auf: %s" % satz()
func dreh(wer: int, r: int):
	if wer == 0: h = posmod(h - 1 + r, 12) + 1
	else: mi = posmod(mi + r, 12)
	Snd.sfx("tick", -4)
func _process(d):
	var ah := TAU * ((h % 12) + mi / 12.0) / 12.0; zh.rotation.z = lerp_angle(zh.rotation.z, -ah, 1 - exp(-d * 12)); zm.rotation.z = lerp_angle(zm.rotation.z, -TAU * mi / 12.0, 1 - exp(-d * 12))
	if ed() or n >= zeiten.size(): return
	var z := ziel(); ok = ok + d if z[0] == h and z[1] == mi * 5 else 0.0
	if ok > 0.8:
		ok = 0; n += 1; Snd.sfx("success"); Snd.sfx("glocke"); Fx.sparkle(self, global_position + Vector3(0, 5, 0), Color("ffe07a"))
		if n >= zeiten.size(): lvl.set_flag(flag, true, true); tafel.text = "Ding dong! Geschafft!"; Fx.confetti(self, global_position + Vector3(0, 6, 0)); for g in griffe: Fx.sparkle(self, g.global_position)
		else: _neu()
	elif z[1] == 30 and lvl.players.any(func(p): return p.op in griffe) and h == z[0] % 12 + 1 and mi == 6: lvl.hud.hint("Fast! Halb %d heißt: Der kurze Zeiger ist erst auf dem Weg zur %d." % [z[0] % 12 + 1, z[0] % 12 + 1], 2.0)
