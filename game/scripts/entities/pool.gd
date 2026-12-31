@tool
class_name Pool extends Entity
## Flaches Wasserbecken (nur Wasseroberfläche, man kann darin waten).
@export var width := 12.0
@export var depth := 7.0
func build(): var m := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(width, depth); p.subdivide_width = int(width); p.subdivide_depth = int(depth); m.mesh = p; m.position.z = 2.5 - depth / 2.0; m.material_override = Backdrop.water_mat(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
