@tool
class_name Laser extends Entity
## Senkrechte Lichtschranke, im Takt oder bis off_flag gesetzt ist.
@export var hoehe := 6.0
@export var periode := 2.6
@export var phase := 0.0
@export var off_flag := ""
var m: MeshInstance3D
var t := 0.0
func build():
	m = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.13; c.bottom_radius = 0.13; c.height = hoehe; m.mesh = c; m.position.y = hoehe / 2; m.material_override = Mat.make("glow", {"tint": Color("ff4a7a")}); add_child(m)
	for y in [0.1, hoehe - 0.1]: var q := Mat.inst("orb", self, Vector3(0, y, 0), 0.8); q.set_instance_shader_parameter("icol", Color("ff4a7a"))
	light(Color("ff5a8a"), 1.2, 5.0, Vector3(0, hoehe / 2, 1))
func _physics_process(d):
	if ed(): return
	t += d; var k := fmod(t / periode + phase, 1.0) if periode > 0 else 0.0; var aus := off_flag != "" and Array(off_flag.split(",")).any(func(n): return lvl.flag(n)); var on := k < 0.5 and not aus; m.visible = on or (k > 0.86 and fmod(t, 0.12) < 0.05 and not aus); m.scale = Vector3(1, 1, 1) if on else Vector3(0.3, 1, 0.3)
	if on: for p in lvl.players: if p.alive() and absf(p.global_position.x - global_position.x) < 0.5 and p.global_position.y > global_position.y - 1.0 and p.global_position.y < global_position.y + hoehe + 0.5: p.hurt(global_position + Vector3(p.facing * 0.2, 0, 0))
