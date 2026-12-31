@tool
class_name Riesenmuschel extends Entity
## Schläfrige Riesenmuschel: Luma singt (Taste halten), die Muschel öffnet sich, Mika schnappt sich die Perle.
@export var flag := "perle"
var m: MeshInstance3D
var perle: MeshInstance3D
var k := 0.0
var an := false
var g: Node3D
var snd := 0.0
class Griff extends Entity:
	var mu: Riesenmuschel
	func start(): add_to_group("interact"); radius = 1.7
	func can_use(p, _g) -> bool: return p.hero == 0 and not lvl.flag(mu.flag) and mu.k > 0.6
	func refuse(p): if not lvl.flag(mu.flag): lvl.hud.hint("Die Muschel ist fest zu. Luma singt sie mit %s auf (halten)!" % Inp.glyph(Game.player_of(1), "ability"), 3.0) if p.hero == 0 else null
	func prompt(_g) -> String: return "Perle schnappen"
	func use(p): mu.nimm(p)
func build():
	Mat.inst("muschel", self, Vector3(0, 0.62, -1.7), 1.75); m = Mat.inst("muschel_oben", self, Vector3(0, 0.66, -1.7), 1.75); perle = Mat.inst("orb", self, Vector3(0, 0.35, -0.3), 1.5); perle.set_instance_shader_parameter("icol", Color("ffe8f8")); light(Color("ffc0f0"), 1.5, 5.0, Vector3(0, 1.4, 1)); g = Griff.new(); g.mu = self; g.name = "Griff"; add_child(g)
func start(): add_to_group("magic"); radius = 3.4; if lvl.flag(flag): perle.visible = false; k = 1.0
func can_use(p, _g) -> bool: return p.hero == 1 and not lvl.flag(flag)
func prompt(_g) -> String: return "Singen (halten)"
func begin(_p): an = true
func hold(_p, d) -> bool:
	snd -= d; if snd < 0: snd = 0.9; Snd.sfx("bell%d" % randi_range(1, 4), -6); Fx.burst(self, global_position + Vector3(0, 1.6, 0.6), "p_star", Color("ffd0f8"), 6, 1.0, {"size": 0.35, "v0": 0.6, "v1": 2.0, "grav": Vector3.ZERO})
	return not lvl.flag(flag)
func end(_p): an = false
func anim(_p) -> String: return "channel"
func nimm(p): lvl.set_flag(flag, true, true); perle.visible = false; Snd.sfx("star"); Fx.confetti(self, global_position + Vector3(0, 1.5, 0)); p.pup.play("cheer", 1.0); Game.data.gems += 3; Game.changed.emit(); lvl.hud.hint("Eine Riesenperle! Super gesungen, super geschnappt!", 3.0)
func _physics_process(d): if not ed(): k = move_toward(k, 1.0 if an or lvl.flag(flag) else 0.0, d * 0.9); m.rotation.x = -0.12 - 1.0 * k; perle.scale = Vector3.ONE * 1.5 * (0.35 + 0.65 * k); perle.set_instance_shader_parameter("energy", 0.4 + 2.0 * k)
