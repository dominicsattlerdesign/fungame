@tool
class_name Waage extends Entity
## Seilwaage: Springt Theo auf die hohe linke Platte, zieht sein Gewicht die rechte mit Ida nach oben.
## Ist "flag" gesetzt (Kristall oben), fährt die rechte Platte von allein.
@export var flag := "waage"
@export var abstand := 5.6
@export var links := 5.2      ## Ausgangshöhe der linken Platte
@export var rechts := 7.4     ## Zielhöhe der rechten Platte
var k := 0.0
var t := 0.0
var a: AnimatableBody3D
var b: AnimatableBody3D
var seile: Array = []
var rad_: Array = []
func _platte(x: float) -> AnimatableBody3D:
	var p: AnimatableBody3D = body(Vector3(3.0, 0.3, 2.4), Vector3(x, 0, 0), 4, "anim"); p.sync_to_physics = false; p.get_child(0).position.y = -0.15; p.add_to_group("oneway"); p.set_meta("fest", [3.0, 0.3]); p.set_meta("top", func(): return p.global_position.y); Mat.inst("lift", p)
	var s := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.06; c.bottom_radius = 0.06; c.height = 1.0; s.mesh = c; s.material_override = Mat.get_mat("wood"); s.position = Vector3(x, 0, -1.25); add_child(s); seile.append(s); return p
func build():
	a = _platte(-abstand / 2); b = _platte(abstand / 2); var h := rechts + 4.2
	for x in [-abstand / 2, abstand / 2]: var z := Mat.inst("zahnrad_kupfer", self, Vector3(x, h, -1.3), 0.55); rad_.append(z)
	var q := MeshInstance3D.new(); var bx := BoxMesh.new(); bx.size = Vector3(abstand + 2.4, 0.45, 0.45); q.mesh = bx; q.material_override = Mat.get_mat("wood"); q.position = Vector3(0, h, -1.7); add_child(q)
	for x in [-abstand / 2 - 2.2, abstand / 2 + 2.2]: var pf := MeshInstance3D.new(); var bb := BoxMesh.new(); bb.size = Vector3(0.45, h + 1.0, 0.45); pf.mesh = bb; pf.material_override = Mat.get_mat("wood"); pf.position = Vector3(x, h / 2 - 0.5, -2.2); add_child(pf)
	_stell()
func _stell():
	a.position.y = links * (1.0 - k); b.position.y = 0.05 + rechts * k; var h := rechts + 4.2
	for i in 2: var y: float = [a, b][i].position.y; seile[i].scale.y = maxf(0.1, h - y); seile[i].position.y = (h + y) / 2; rad_[i].rotation.z = k * 9.0
func _auf(q: AnimatableBody3D, p: Player) -> bool: return p.alive() and absf(p.global_position.x - q.global_position.x) < 1.8 and absf(p.global_position.y - q.global_position.y) < 0.35 and p.velocity.y <= 0.6
func _physics_process(d):
	if ed(): return
	if lvl.flag(flag): t += d; k = move_toward(k, clampf(0.5 - 0.75 * cos(t / 8.0 * TAU), 0.0, 1.0), d * 0.5)
	else:
		var g := 0.0
		for p in lvl.players: g += (2.0 if p.hero == 0 else 1.0) * (1.0 if _auf(a, p) else (-1.0 if _auf(b, p) else 0.0))
		var alt := k; k = clampf(k + d * (0.32 if g >= 1.0 else (-0.5 if g < 0 else -0.16)), 0.0, 1.0); if absf(k - alt) > 0.0001 and fmod(k, 0.12) < d * 0.4: Snd.sfx("wheel", -10)
		if g == 1.0 and _auf(a, lvl.players[Game.player_of(1)]): k = alt; if fmod(k, 1.0) >= 0: lvl.hud.hint("Ida ist zu leicht für dieses Gegengewicht. Theo ist schwer genug!", 1.0)
	_stell()
