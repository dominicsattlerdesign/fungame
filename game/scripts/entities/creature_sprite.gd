class_name CreatureSprite extends Node3D
## 2D-Kreatur in der 3D-Welt: Atmen, Hüpfen, Quetschen, Blickrichtung. Bild schaut nach rechts.
var q: MeshInstance3D
var facing := 1.0
var squash := 0.0
var t := randf() * 9
var breathe := 1.0
var lean := 0.0
var height := 1.0
func setup(n: String, h: float):
	height = h; var tex: Texture2D = load("res://art/sprites/%s.png" % n); var a := float(tex.get_width()) / tex.get_height(); q = MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(h * a, h); m.center_offset = Vector3(0, h / 2, 0); q.mesh = m; q.material_override = Mat.make("sprite", {"tex": tex}); add_child(q)
func flash(c: Color): q.set_instance_shader_parameter("flash", Color(c, 0.7)); create_tween().tween_callback(func(): q.set_instance_shader_parameter("flash", Color(1, 1, 1, 0))).set_delay(0.12)
func hit(s := 0.35): squash = s
func _process(d):
	t += d; squash = lerpf(squash, 0, 1 - exp(-d * 9)); var b := sin(t * 3.2) * 0.025 * breathe - squash; var fx := move_toward(scale.x, facing, d * 9); if absf(fx) < 0.08: fx = 0.08 * signf(facing)
	scale.x = fx; q.scale = Vector3(1 - b * 0.8, 1 + b, 1); q.rotation.z = lerpf(q.rotation.z, lean, 1 - exp(-d * 8))
