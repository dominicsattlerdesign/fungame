@tool
class_name Riesenrad extends Entity
## Riesiges Zahnrad mit Gondel-Plattformen. need_flag: dreht sich nur, solange das Flag gesetzt ist.
@export var radius_ := 4.2
@export var anzahl := 5
@export var tempo := 0.45       ## Bogenmaß je Sekunde, negativ = andersherum
@export var width := 2.6
@export var need_flag := ""
var w := 0.0
var z: MeshInstance3D
var ps: Array = []
var k := 0.0
func build():
	z = Mat.inst("zahnrad_gross", self, Vector3(0, 0, -1.7), radius_ / 2.15); Mat.inst("zahnrad_kupfer", self, Vector3(0, 0, -1.2), radius_ / 4.0)
	for i in anzahl:
		var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 4; b.collision_mask = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(width, 0.3, 2.4); c.shape = s; c.position.y = -0.15; b.add_child(c); add_child(b); b.add_to_group("oneway"); b.set_meta("fest", [width, 0.3]); b.set_meta("top", func(): return b.global_position.y); var m := Mat.inst("lift", b); m.scale = Vector3(width / 3.0, 1, 1); ps.append(b)
	_stell()
func _stell(): for i in anzahl: var a := w + TAU * i / anzahl; ps[i].position = Vector3(cos(a) * radius_, sin(a) * radius_, 0)
func _physics_process(d):
	if ed(): return
	k = move_toward(k, 1.0 if need_flag == "" or Array(need_flag.split(",")).any(func(n): return lvl.flag(n)) else 0.0, d * 2); w += tempo * k * d; _stell(); z.rotation.z = w; get_child(1).rotation.z = -w * 2.2
