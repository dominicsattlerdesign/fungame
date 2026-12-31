@tool
class_name Lever extends Entity
## Schwerer Hebel: nur Mika. any = beide.
@export var flag := "hebel"
@export var any := false
var arm: Node3D
var on := false
func build(): Mat.inst("lever_base", self, Vector3(0, 0, -0.6)); arm = Mat.inst("lever_arm", self, Vector3(0, 0.45, -0.6)); arm.rotation.z = 0.75
func start(): add_to_group("interact"); if lvl.flag(flag): on = true; arm.rotation.z = -0.75
func can_use(p, _g) -> bool: return not on and (any or p.hero == 0)
func refuse(p): if not on and p.hero == 1: p.pup.play("sad", 0.8); lvl.hud.hint("Der Hebel klemmt. Mika hat genug Kraft!", 2.5)
func prompt(_g) -> String: return "Hebel ziehen"
func use(_p): on = true; Snd.sfx("lever"); create_tween().tween_property(arm, "rotation:z", -0.75, 0.35).set_trans(Tween.TRANS_BACK); Fx.sparkle(self, global_position + Vector3(0, 1.2, 0)); lvl.set_flag(flag, true, true)
