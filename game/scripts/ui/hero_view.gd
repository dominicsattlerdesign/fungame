class_name HeroView extends SubViewportContainer
## Zeigt einen Helden animiert in der Oberflaeche.
var pup := Puppet.new()
func setup(h: int, size_ := Vector2(360, 420), pose := "idle", cos_ := ""):
	stretch = true; custom_minimum_size = size_; mouse_filter = Control.MOUSE_FILTER_IGNORE; var sv := SubViewport.new(); sv.own_world_3d = true; sv.transparent_bg = true; sv.msaa_3d = Viewport.MSAA_4X; add_child(sv); var root := Node3D.new(); sv.add_child(root); root.add_child(pup); pup.setup(h); pup.state = pose; if cos_ != "": pup.dress(cos_)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 2.5; c.position = Vector3(0, 1.08, 5); root.add_child(c); var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35, 20, 0); l.light_energy = 1.1; root.add_child(l); var e := WorldEnvironment.new(); var en := Environment.new(); en.background_mode = Environment.BG_COLOR; en.background_color = Color(0, 0, 0, 0); en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; en.ambient_light_color = Color.WHITE; en.ambient_light_energy = 0.6; e.environment = en; root.add_child(e)
