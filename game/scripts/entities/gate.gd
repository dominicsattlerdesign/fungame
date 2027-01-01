@tool
class_name Gate extends Entity
## Steintor, öffnet, solange eines der Flags gesetzt ist. Unsichtbare Mauer darüber verhindert Überspringen.
@export var open_flags: PackedStringArray = ["tor"]
@export var need_all := false
@export var saeule := 0.0     ## Unterwasser: Felsen über dem Tor bis zu dieser Höhe, damit die ganze Wassersäule versperrt ist
@export var hoehe := 26.0     ## kleiner: Tor in einem Gang mit Decke
var sl: MeshInstance3D
var m: Node3D
var b: PhysicsBody3D
var on := false
func build():
	m = Mat.inst("gate", self); m.set_instance_shader_parameter("icol", Color("ff6a7a"))
	if not ed(): b = body(Vector3(1.0, hoehe, 3), Vector3(0, hoehe / 2, 0))
	if saeule > 0:
		var g := Ground.new(); g.solid = false; g.path = false; g.front = 1.9; g.back = 5.0; g.bottom = 4.15; g.seed_ = int(global_position.x) + 5; g.points = PackedVector2Array([Vector2(0, saeule - 0.5), Vector2(2.2, saeule), Vector2(4.4, saeule - 0.7)]); g.position.x = -2.2; add_child(g)
		if not ed(): body(Vector3(3.9, saeule - 4.5, 3), Vector3(0, 4.3 + (saeule - 4.5) / 2, 0))
	elif hoehe > 20: sl = schleier(4.1, 11.0, Color("ff7a8a"))
func start(): _apply(_want(), true)
func _want() -> bool: return Array(open_flags).all(func(x): return lvl.flag(x)) if need_all else Array(open_flags).any(func(x): return lvl.flag(x))
func _physics_process(_d): if not ed() and _want() != on: _apply(_want())
func _apply(v: bool, quick := false):
	on = v; b.process_mode = Node.PROCESS_MODE_DISABLED if v else Node.PROCESS_MODE_INHERIT; b.collision_layer = 0 if v else 1; if sl: sl.visible = not v
	m.set_instance_shader_parameter("icol", Color("7aff9a") if v else Color("ff6a7a"))
	if quick: m.position.y = -4.3 if v else 0.0; return
	Snd.sfx("gate", -4); lvl.cam.shake(0.15); var tw := create_tween(); tw.tween_property(m, "position:y", -4.3 if v else 0.0, 0.9 if v else 0.35).set_trans(Tween.TRANS_SINE); Fx.dust(self, global_position + Vector3(0, 0.2, 0.8), 14)
	if not v: for p in lvl.players: if absf(p.global_position.x - global_position.x) < 0.95: p.global_position.x = global_position.x + (1.1 if p.global_position.x > global_position.x else -1.1)
