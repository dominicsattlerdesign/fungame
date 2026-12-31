@tool
class_name Gate extends Entity
## Steintor, öffnet, solange eines der Flags gesetzt ist. Unsichtbare Mauer darüber verhindert Überspringen.
@export var open_flags: PackedStringArray = ["tor"]
@export var need_all := false
var m: Node3D
var b: PhysicsBody3D
var on := false
func build(): m = Mat.inst("gate", self); m.set_instance_shader_parameter("icol", Color("ff6a7a")); if not ed(): b = body(Vector3(1.0, 20, 3), Vector3(0, 10, 0))
func start(): _apply(_want(), true)
func _want() -> bool: return Array(open_flags).all(func(x): return lvl.flag(x)) if need_all else Array(open_flags).any(func(x): return lvl.flag(x))
func _physics_process(_d): if not ed() and _want() != on: _apply(_want())
func _apply(v: bool, quick := false):
	on = v; b.process_mode = Node.PROCESS_MODE_DISABLED if v else Node.PROCESS_MODE_INHERIT; b.collision_layer = 0 if v else 1; m.set_instance_shader_parameter("icol", Color("7aff9a") if v else Color("ff6a7a"))
	if quick: m.position.y = -4.3 if v else 0.0; return
	Snd.sfx("gate", -4); lvl.cam.shake(0.15); var tw := create_tween(); tw.tween_property(m, "position:y", -4.3 if v else 0.0, 0.9 if v else 0.35).set_trans(Tween.TRANS_SINE); Fx.dust(self, global_position + Vector3(0, 0.2, 0.8), 14)
	if not v: for p in lvl.players: if absf(p.global_position.x - global_position.x) < 0.95: p.global_position.x = global_position.x + (1.1 if p.global_position.x > global_position.x else -1.1)
