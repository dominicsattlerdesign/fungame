@tool
class_name Prop extends Entity
## Dekoration aus der Modellbibliothek, optional mit Kollision, Licht, Schweben.
@export var model := "tree_oak_a"
@export var size := 1.0
@export var turn := 0.0
@export var tilt := 0.0
@export var solid := Vector3.ZERO      ## Kollisionsbox (0 = keine)
@export var oneway := false
@export var glow_color := Color(0, 0, 0)
@export var glow_range := 6.0
@export var float_amp := 0.0
@export var tint := Color.WHITE
var m: MeshInstance3D
var _t := randf() * 6
func build():
	m = Mat.inst(model, self, Vector3.ZERO, size, deg_to_rad(turn)); m.rotation.x = deg_to_rad(tilt)
	if tint != Color.WHITE: m.set_instance_shader_parameter("icol", tint)
	if glow_color != Color(0, 0, 0): light(glow_color, 1.6, glow_range, Vector3(0, 1.2 * size, 0.8))
	if solid != Vector3.ZERO and not ed():
		var b := body(solid, Vector3(0, solid.y / 2, 0), 4 if oneway else 1)
		if oneway: b.add_to_group("oneway"); b.set_meta("fest", [solid.x, solid.y]); b.set_meta("top", func(): return b.global_position.y + solid.y / 2)
	set_process(float_amp > 0)
func _process(d): _t += d; m.position.y = sin(_t * 1.2) * float_amp; m.rotation.y += d * 0.15
