@tool
class_name Current extends Entity
## Strömung (Wasser) oder Wind (Luft): schiebt Figuren im Rechteck. off_flag schaltet ab, on_flag schaltet erst ein, boe = Windstöße im Takt.
## Mika ist schwer und spürt seitlichen Schub weniger. Im Windschatten (direkt hinter Mika) ist Luma geschützt.
@export var size := Vector2(8, 4)
@export var schub := Vector2(8, 0)
@export var off_flag := ""
@export var on_flag := ""
@export var boe := 0.0          ## Periode der Windstöße, 0 = dauerhaft
@export var schatten := false
@export var farbe := Color(0.65, 0.95, 1.0)
var m: MeshInstance3D
var p: GPUParticles3D
var k := 0.0
var t := 0.0
var snd := 0.0
func build():
	var l := absf(size.x * cos(schub.angle())) + absf(size.y * sin(schub.angle())); var w := absf(size.x * sin(schub.angle())) + absf(size.y * cos(schub.angle()))
	for z in [0.9, -1.4]: m = Mat.quad(Mat.get_mat("stroemung"), Vector2(l, w), self, Vector3(0, 0, z)); m.rotation.z = schub.angle(); m.set_instance_shader_parameter("icol", farbe); m.set_instance_shader_parameter("dim", Vector2(l, w)); m.set_instance_shader_parameter("tempo", schub.length() / 8.0); m.add_to_group("strm")
	var wet := farbe.r < 0.8; p = Fx.emitter(self, Vector3.ZERO, "p_bubble" if wet else "p_leaf", Color(farbe, 0.8), int(clampf(size.x * size.y * 0.5, 8, 60)), l / maxf(schub.length(), 1.0) * 1.1, {"add": false, "size": 0.2, "v0": schub.length() * 0.7, "v1": schub.length(), "dir": Vector3(schub.x, schub.y, 0).normalized(), "spread": 4.0, "grav": Vector3.ZERO, "box": Vector3(size.x / 2, size.y / 2, 1.0)}); p.visibility_aabb = AABB(Vector3(-size.x, -size.y, -3), Vector3(size.x * 2, size.y * 2, 6))
func start(): add_to_group("current"); k = 1.0 if _want() else 0.0
func _want() -> bool: return not eins(off_flag) and (on_flag == "" or eins(on_flag)) and (boe <= 0 or fmod(t, boe) > boe * 0.42)
func _physics_process(d):
	if ed(): return
	t += d; var w := _want(); k = move_toward(k, 1.0 if w else 0.0, d * 3.0); snd -= d; p.emitting = w
	for c in get_children(): if c is MeshInstance3D: c.set_instance_shader_parameter("amt", k); c.visible = k > 0.02
	if w and snd < 0 and lvl.players.any(func(q): return absf(q.global_position.x - global_position.x) < size.x / 2 + 5 and absf(q.global_position.y - global_position.y) < size.y / 2 + 4): snd = 1.5; Snd.sfx("stroemung" if farbe.r < 0.8 else "wind", -13)
## mehrere Flags mit Komma: eines genügt
func eins(s: String) -> bool: return s != "" and Array(s.split(",")).any(func(n): return lvl.flag(n))
func inside(q: Player) -> bool: return absf(q.global_position.x - global_position.x) < size.x / 2 and absf(q.global_position.y + 0.7 - global_position.y) < size.y / 2
func push_for(q: Player) -> Vector3:
	if k < 0.3 or q.mode != "normal" or not inside(q): return Vector3.ZERO
	var v := Vector3(schub.x, schub.y, 0) * k
	if schub.x != 0 and q.hero == 0 and not q.swim: v.x *= 0.3
	if schatten and q.hero == 1:
		var o := q.partner(); var dx := (o.global_position.x - q.global_position.x) * -signf(schub.x)
		if o.alive() and dx > -0.2 and dx < 2.6 and absf(o.global_position.y - q.global_position.y) < 2.0: v.x *= 0.12
	return v
