@tool
class_name Ranke extends Entity
## Fest gewachsene Kletterranke: beide können mit "nach oben" daran hochklettern.
@export var height := 6.0
func build(): for i in int(ceil(height)): var m := Mat.inst("vine", self, Vector3(0, i, -0.35), 1.0, i * 1.1); m.scale = Vector3(1.2, 1, 1.2); m.set_surface_override_material(0, Mat.get_mat("ranke"))
func start(): add_to_group("vine")
func top_y() -> float: return global_position.y + height
func can_climb(p) -> bool: return absf(p.global_position.x - global_position.x) < 0.75 and p.global_position.y > global_position.y - 0.3 and p.global_position.y < top_y()
