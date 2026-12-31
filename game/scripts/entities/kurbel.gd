@tool
class_name Kurbel extends Entity
## Schweres Rad: Mika hält die Taste. Solange es gedreht wird (und kurz danach), ist "flag" gesetzt. dauer > 0: bleibt nach so vielen Sekunden für immer an.
@export var flag := "ventil"
@export var dauer := 0.0
@export var nach := 1.2
@export var text := "Halten: Rad drehen"
var w: MeshInstance3D
var on := false
var k := 0.0
var rest := 0.0
var snd := 0.0
func build(): Mat.inst("wheel_stand", self, Vector3(0, 0, -0.9)); w = Mat.inst("wheel", self, Vector3(0, 1.0, -0.65), 1.1)
func start(): add_to_group("interact")
func fertig() -> bool: return dauer > 0 and lvl.flag(flag + "_fest")
func can_use(p, _g) -> bool: return p.hero == 0 and not fertig()
func refuse(p): if p.hero == 1 and not fertig(): lvl.hud.hint("Das Rad ist schwer. Mika kann es drehen!", 2.5)
func prompt(_g) -> String: return text
func begin(_p): on = true
func hold(_p, _d) -> bool: return not fertig()
func end(_p): on = false; rest = nach
func anim(_p) -> String: return "crank"
func _physics_process(d):
	if ed(): return
	rest -= d; snd -= d
	if on:
		k += d; w.rotation.z -= d * 5.0
		if snd < 0: snd = 0.3; Snd.sfx("wheel", -8)
	if dauer > 0 and k >= dauer and not fertig(): lvl.set_flag(flag + "_fest", true, true); Snd.sfx("success"); Fx.sparkle(self, global_position + Vector3(0, 1.4, 0))
	lvl.set_flag(flag, on and k > 0.25 or rest > 0 and k > 0.25 or fertig())
	if not on and rest <= 0: k = 0.0
