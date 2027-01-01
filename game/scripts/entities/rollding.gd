@tool
class_name Rollding extends Entity
## Rollt auf die Spieler zu. Klein: drüberspringen oder zerhauen. Groß: Ida friert es ein, dann zerschlägt Theo es (oder Doppelsprung).
@export var model := "kugel"
@export var gross := false
@export var tempo := 6.0
@export var richtung := -1.0
@export var ende := -999.0        ## dort zerplatzt es
var m: Node3D
var eis: MeshInstance3D
var r := 0.8
var vy := 0.0
var halt := 0.0
var lastg := 0.0
var hit_r := 1.1
var mid := 0.8
var weg := false
func build(): r = 1.55 if gross else 0.8; hit_r = r + 0.3; mid = r; m = Mat.inst(model, self, Vector3(0, r, 0), r / 1.52); eis = Mat.inst("orb", self, Vector3(0, r, 0), r * 2.5); eis.set_instance_shader_parameter("icol", Color("9ae8ff")); eis.visible = false
func start(): add_to_group("hittable"); add_to_group("smash"); lastg = global_position.y
func on_respawn(): queue_free()
func _physics_process(d):
	if ed() or weg or lvl.cut: return
	halt -= d; eis.visible = halt > 0
	if halt <= 0:
		global_position.x += richtung * tempo * d; m.rotation.z -= richtung * tempo * d / r; vy -= 28.0 * d; var g: float = lvl.ground_y(global_position.x); global_position.y += vy * d
		if g > -900: lastg = g
		if g > -900 and global_position.y < g: global_position.y = g; vy = 0.0 if vy > -5.0 else -vy * 0.3
		elif g < -900 and global_position.y < lastg - 0.1: vy = 10.0   # hüpft über Lücken
		for p in lvl.players:
			if p.alive() and (p.global_position + Vector3(0, 0.8, 0)).distance_to(global_position + Vector3(0, r, 0)) < r + 0.42: p.hurt(global_position); if not gross: _platz(false); return
	if (global_position.x - ende) * richtung > 0: _platz(false)
func smash(_p):
	if gross and halt <= 0: Snd.sfx("bubble"); lvl.hud.hint("Zu schnell! Ida muss das große Ding erst einfrieren.", 2.0); return
	_platz(true)
func spark(_p): halt = 3.0 if gross else 2.0; Snd.sfx("crystal", -4); Fx.sparkle(lvl, global_position + Vector3(0, r, 0), Color("9ae8ff"))
func _platz(lohn: bool):
	if weg: return
	weg = true; Snd.sfx("crack", -5); Fx.poof(lvl, global_position + Vector3(0, r, 0.3)); if lohn: var n := 3 if gross else 1; Game.add_coin(n); lvl.stats.coins += n; Snd.sfx("coin", -8)
	queue_free()
