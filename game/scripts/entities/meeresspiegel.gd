@tool
class_name Meeresspiegel extends Entity
## Wasseroberfläche von oben (Wellen) und von unten (glitzernder Himmel), dazu eine zarte Schnittkante vorn.
@export var x0 := 0.0
@export var x1 := 200.0
func build():
	for unten in [false, true]:
		var m := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(x1 - x0, 91.2); p.subdivide_width = int((x1 - x0) / 2); p.subdivide_depth = 45; m.mesh = p; m.position = Vector3((x0 + x1) / 2, 0, 1.2 - 45.6); if unten: m.rotation.x = PI
		m.material_override = Mat.get_mat("unterseite") if unten else Backdrop.water_mat(Color(0.12, 0.75, 0.85), Color(0.02, 0.28, 0.55)); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	var f := Mat.quad(Mat.get_mat("schnitt"), Vector2(x1 - x0, 40), self, Vector3((x0 + x1) / 2, -20, 1.25)); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
