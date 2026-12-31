class_name Fade extends CanvasLayer
## Sternförmige Überblendung zwischen Szenen.
static var me: Fade
var r := ColorRect.new()
static func _inst() -> Fade:
	if me == null or not is_instance_valid(me): me = Fade.new(); Game.add_child(me)
	return me
func _init():
	layer = 100; process_mode = Node.PROCESS_MODE_ALWAYS; r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.visible = false; add_child(r); var m := ShaderMaterial.new(); m.shader = load("res://shaders/fade.gdshader"); m.set_shader_parameter("k", 0.0); r.material = m
static func out(t := 0.55): var f := _inst(); f.r.visible = true; var tw := f.create_tween(); tw.tween_property(f.r.material, "shader_parameter/k", 1.0, t).set_trans(Tween.TRANS_SINE); await tw.finished
static func in_(t := 0.7): var f := _inst(); f.r.visible = true; f.r.material.set_shader_parameter("k", 1.0); var tw := f.create_tween(); tw.tween_interval(0.25); tw.tween_property(f.r.material, "shader_parameter/k", 0.0, t).set_trans(Tween.TRANS_SINE); await tw.finished; f.r.visible = false
