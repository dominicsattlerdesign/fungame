@tool
class_name Drawbridge extends Entity
## Holzbrücke, die herunterklappt, sobald flag gesetzt ist. Drehpunkt = Position (links oder rechts über dir).
@export var length := 8.0
@export var flag := "bruecke"
@export var dir := 1.0
var pv: Node3D
var on := false
func build(): pv = Node3D.new(); add_child(pv); for i in int(length / 2): Mat.inst("plank_bridge", pv, Vector3(dir * (1 + i * 2), 0, 0)); if not ed(): pv.rotation.z = dir * 1.45
func start(): if lvl.flag(flag): _open(true)
func _physics_process(_d): if not ed() and not on and lvl.flag(flag): _open(false)
func _open(quick: bool):
	on = true; if quick: pv.rotation.z = 0
	else: Snd.sfx("wheel"); create_tween().tween_property(pv, "rotation:z", 0.0, 1.1).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); await lvl.wait(0.4); Snd.sfx("land", 4); lvl.cam.shake(0.3)
	body(Vector3(length, 0.3, 2.4), Vector3(dir * length / 2, -0.15, 0))
