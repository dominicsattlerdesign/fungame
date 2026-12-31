@tool
class_name PortalGate extends Entity
## Weltenportal. exit = Levelende (beide Spieler nötig).
@export var exit := true
@export var color := Color("6ad8ff")
@export var need_flag := ""
var d: MeshInstance3D
var on := false
func build():
	Mat.inst("portal_ring", self, Vector3(0, 2.1, -1.2)); d = Mat.quad(Mat.get_mat("portal_disc"), Vector2(3.9, 3.9), self, Vector3(0, 2.1, -1.2)); d.set_instance_shader_parameter("icol", color); light(color, 2.5, 9.0, Vector3(0, 2.1, 1)); Fx.emitter(self, Vector3(0, 2.1, -0.8), "p_spark", color.lightened(0.4), 26, 2.0, {"size": 0.35, "v0": 0.2, "v1": 1.2, "ball": 1.8, "grav": Vector3(0, 0.3, 0), "fade": true})
	Mat.inst("rock_a", self, Vector3(-2.2, 0, -1.6), 0.8); Mat.inst("rock_a", self, Vector3(2.2, 0, -1.4), 0.7, 2.0)
func _physics_process(_x):
	if ed() or on: return
	var ok := need_flag == "" or lvl.flag(need_flag); d.set_instance_shader_parameter("amt", 1.0 if ok else 0.15)
	if not exit or not ok: return
	var c: int = lvl.players.filter(func(p): return p.alive() and absf(p.global_position.x - global_position.x) < 1.8 and absf(p.global_position.y - global_position.y) < 2.5).size()
	if c == 1: lvl.hud.hint("Wartet auf euren Partner! Ihr springt nur gemeinsam.", 0.6)
	elif c == 2: on = true; Snd.sfx("magic"); lvl.finish()
