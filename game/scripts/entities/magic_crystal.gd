@tool
class_name MagicCrystal extends Entity
## Zauberkristall: nur Luma kann ihn aktivieren.
@export var flag := "kristall"
@export var done_text := ""
var m: Node3D
var o: MeshInstance3D
var on := false
func build(): Mat.inst("emitter", self, Vector3.ZERO, 0.75); o = Mat.inst("orb", self, Vector3(0, 1.35, 0), 1.0); o.set_instance_shader_parameter("icol", Color("8a6aff"))
func start(): add_to_group("magic"); add_to_group("interact"); light(Color("9a7aff"), 1.0, 4.0, Vector3(0, 1.4, 0.8)); if lvl.flag(flag): _on(false)
func can_use(p, g) -> bool: return not on and g == "magic" and p.hero == 1
func refuse(p): if not on and p.hero == 0: p.pup.play("sad", 0.8); lvl.hud.hint("Das ist ein Zauberkristall. Luma kann ihn wecken!", 2.5)
func prompt(_g) -> String: return "Zaubern"
func magic(_p): _on(true); lvl.set_flag(flag, true, true)
func _on(fx: bool):
	on = true; o.set_instance_shader_parameter("icol", Color("5affc8")); o.set_instance_shader_parameter("energy", 2.2)
	if fx: Snd.sfx("success"); Fx.sparkle(self, global_position + Vector3(0, 1.4, 0.3), Color("7affd0")); if done_text != "": lvl.hud.hint(done_text, 4.0)
func _process(d): o.position.y = 1.35 + sin(Time.get_ticks_msec() * 0.002) * 0.06; o.rotation.y += d
