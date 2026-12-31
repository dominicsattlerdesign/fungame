@tool
class_name BeamPuzzle extends Entity
## Lichtbrücke: Luma weckt den Strahler, Mika dreht die Spiegel, bis der Strahl den Kristall trifft -> Brücke aus Licht.
@export var mirrors := PackedVector2Array([Vector2(8, 0)])       ## relativ, Fusspunkt
@export var mirror_start := PackedFloat32Array([20.0])
@export var receiver := Vector2(8, 7)
@export var bridge_from := Vector2(10, 0)
@export var bridge_len := 12.0
@export var flag := "bruecke1"
@export var duration := 30.0
const Y := 1.45
var on_t := 0.0
var ang: Array = []
var discs: Array = []
var handles: Array = []
var beams: Array = []
var orb: MeshInstance3D
var rec: MeshInstance3D
var br: Node3D
var brb: PhysicsBody3D
var hit_t := 0.0
var reach := false
func build():
	Mat.inst("emitter", self); orb = Mat.inst("orb", self, Vector3(0, Y, 0), 1.0); orb.set_instance_shader_parameter("icol", Color("8a6aff"))
	rec = Mat.inst("crystal_gold", self, Vector3(receiver.x, receiver.y - 0.7, -0.2), 1.1); var hl := Fx.emitter(self, Vector3(receiver.x, receiver.y, 0.2), "p_ring", Color("ffe08a"), 2, 1.6, {"size": 2.2, "v0": 0.0, "v1": 0.0, "grav": Vector3.ZERO}); hl.name = "Ziel"
	for i in mirrors.size():
		var p := Vector3(mirrors[i].x, mirrors[i].y, 0); Mat.inst("mirror_stand", self, p); var pv := Node3D.new(); pv.position = p + Vector3(0, Y, 0); add_child(pv); var dm := Mat.inst("mirror_disc", pv); dm.rotation = Vector3(0, PI / 2, 0); discs.append(pv); ang.append(mirror_start[i]); pv.rotation.z = deg_to_rad(ang[i])
	for i in mirrors.size() + 1: var m := Mat.quad(Mat.get_mat("beam"), Vector2(1, 0.8), self); m.visible = false; m.set_instance_shader_parameter("icol", Color("6affe8")); beams.append(m)
	br = Node3D.new(); br.position = Vector3(bridge_from.x, bridge_from.y, 0); add_child(br)
	for i in int(bridge_len): var t := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.94, 0.14, 2.2); t.mesh = bm; t.material_override = Mat.make("glow", {"tint": Color.from_hsv(0.5 + 0.3 * i / bridge_len, 0.55, 1.0)}); t.position = Vector3(i + 0.5, -0.07, 0); br.add_child(t)
	br.visible = ed()
func start():
	add_to_group("magic"); add_to_group("interact")
	for i in mirrors.size(): var h := MirrorHandle.new(); h.pz = self; h.i = i; h.position = Vector3(mirrors[i].x, mirrors[i].y, 0); add_child(h); handles.append(h)
	if lvl.flag(flag): _bridge(false)
func can_use(p, g) -> bool: return g == "magic" and p.hero == 1 and not lvl.flag(flag) and on_t < duration - 3
func refuse(p): if p.hero == 0 and on_t <= 0 and not lvl.flag(flag): lvl.hud.hint("Luma kann den Lichtkristall wecken. Dann drehst du die Spiegel!", 3.0)
func prompt(_g) -> String: return "Lichtstrahl wecken"
func magic(_p): on_t = duration; Snd.sfx("laser"); lvl.hud.hint("Der Strahl leuchtet! Mika, dreh jetzt den Spiegel zum goldenen Kristall!", 4.0)
func _physics_process(d):
	if ed(): return
	var solved: bool = lvl.flag(flag); on_t -= d; var on := on_t > 0 or solved; orb.set_instance_shader_parameter("icol", Color("6affe8") if on else Color("8a6aff")); orb.set_instance_shader_parameter("energy", 2.5 if on else 1.0)
	for b in beams: b.visible = false
	if not on: hit_t = 0; return
	var p := Vector2(global_position.x, global_position.y + Y); var dir := Vector2.RIGHT; reach = false; var used := []; var R := Vector2(global_position.x, global_position.y) + receiver
	for s in beams.size():
		var L := 30.0; var mi := -1; var sp := get_world_3d().direct_space_state; var hit := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, p.y, 0), Vector3(p.x + dir.x * L, p.y + dir.y * L, 0), 1)); if hit: L = p.distance_to(Vector2(hit.position.x, hit.position.y))
		for i in mirrors.size():
			if used.has(i): continue
			var c := Vector2(global_position.x + mirrors[i].x, global_position.y + mirrors[i].y + Y); var q := (c - p).dot(dir); if q > 0.2 and q < L and (p + dir * q).distance_to(c) < 0.62: L = q; mi = i
		var rq := (R - p).dot(dir); var got := rq > 0.2 and rq < L + 0.6 and (p + dir * rq).distance_to(R) < 0.95
		if got: L = rq; reach = true
		var b: MeshInstance3D = beams[s]; b.visible = true; (b.mesh as QuadMesh).size = Vector2(L, 0.8); var mid := p + dir * L / 2; b.global_position = Vector3(mid.x, mid.y, 0.15); b.rotation.z = dir.angle()
		if got or mi < 0: break
		used.append(mi); p = p + dir * L; var nrm := Vector2.from_angle(deg_to_rad(ang[mi])); dir = dir.bounce(nrm)
	if solved: return
	hit_t = hit_t + d if reach else 0.0; rec.set_instance_shader_parameter("energy", 1 + hit_t * 2)
	if hit_t > 0.55: lvl.set_flag(flag, true, true); _bridge(true)
func _bridge(fx: bool):
	brb = body(Vector3(bridge_len, 0.4, 3), Vector3(bridge_from.x + bridge_len / 2, bridge_from.y - 0.2, 0)); br.visible = true; get_node("Ziel").visible = false
	if fx:
		Snd.sfx("star"); _show()
		for i in br.get_child_count(): var c := br.get_child(i); c.scale = Vector3.ONE * 0.01; var tw := create_tween(); tw.tween_interval(0.5 + i * 0.09); tw.tween_property(c, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK)
func _show(): await lvl.cam.film_to(global_position + Vector3(bridge_from.x + bridge_len / 2, bridge_from.y + 1.5, 0), 17, 2.6, 2.5); lvl.cam.film_end()
