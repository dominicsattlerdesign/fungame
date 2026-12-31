@tool
class_name Checkpoint extends Entity
@export var index := 1
@export var visible_flag := true
var fl: MeshInstance3D
var on := false
func build():
	if not visible_flag: return
	Mat.inst("checkpoint", self, Vector3(0, 0, -1.3)); fl = Mat.inst("flag", self, Vector3(0.04, 1.75, -1.3)); fl.set_instance_shader_parameter("icol", Color(0.55, 0.55, 0.62))
func start(): add_to_group("checkpoint"); if lvl.cp >= index or Game.data.checkpoint >= index: _on(false)
func _on(fx := true):
	on = true
	if fl: fl.set_instance_shader_parameter("icol", Color("ffb52e"))
	if fx and visible_flag: Snd.sfx("checkpoint"); Fx.confetti(self, global_position + Vector3(0, 2.2, -1.2)); for p in lvl.players: p.hearts = 3; lvl.hud.refresh()
func _physics_process(_d):
	if ed() or on: return
	for p in lvl.players: if p.alive() and absf(p.global_position.x - global_position.x) < 1.2 and absf(p.global_position.y - global_position.y) < 3.0: _on(); lvl.set_cp(index); return
