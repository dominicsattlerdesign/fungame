@tool
class_name CrankLift extends Entity
## Kurbelaufzug: Mika kurbelt am Rad (Entity-Position), Luma fährt mit. Sobald "auto_flag" gesetzt ist, pendelt der Lift von allein.
@export var lift_offset := Vector3(5, 0, 0)
@export var rise := 8.0
@export var auto_flag := "lift_auto"
var w: MeshInstance3D
var b: AnimatableBody3D
var k := 0.0
var turning := false
var auto_t := 0.0
var snd := 0.0
func build():
	Mat.inst("wheel_stand", self, Vector3(0, 0, -0.9)); w = Mat.inst("wheel", self, Vector3(0, 1.0, -0.65)); b = AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; b.collision_mask = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(3.0, 0.3, 2.4); c.shape = s; c.position.y = -0.15; b.add_child(c); Mat.inst("lift", b); b.position = lift_offset; add_child(b)
	for x in [-1.75, 1.75]: var p := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.07; cy.bottom_radius = 0.07; cy.height = rise + 3.0; p.mesh = cy; p.material_override = Mat.get_mat("wood"); p.position = lift_offset + Vector3(x, (rise + 3.0) / 2 - 0.5, -1.3); add_child(p)
func start(): add_to_group("interact"); if lvl.flag(auto_flag): k = 0.0
func can_use(p, _g) -> bool: return p.hero == 0 and not lvl.flag(auto_flag)
func refuse(p): if p.hero == 1 and not lvl.flag(auto_flag): lvl.hud.hint("Mika kurbelt, Luma fährt mit dem Aufzug!", 2.5)
func prompt(_g) -> String: return "Halten: Kurbeln"
func begin(_p): turning = true
func hold(_p, _d) -> bool: return not lvl.flag(auto_flag)
func end(_p): turning = false
func anim(_p) -> String: return "crank"
func _physics_process(d):
	if ed(): return
	if lvl.flag(auto_flag): auto_t += d; k = move_toward(k, 0.5 - 0.5 * cos(clampf(fmod(auto_t, 9.0) - 1.2, 0, 3.0) / 3.0 * PI) if fmod(auto_t, 9.0) < 5.4 else 0.5 + 0.5 * cos(clampf(fmod(auto_t, 9.0) - 5.4, 0, 3.0) / 3.0 * PI), d * 0.8)
	else: k = move_toward(k, 1.0 if turning else 0.0, d * (0.27 if turning else 0.12))
	b.position.y = lift_offset.y + rise * smoothstep(0, 1, k); w.rotation.z = -k * 26; snd -= d
	if turning and k < 1 and snd < 0: snd = 0.3; Snd.sfx("wheel", -8)
