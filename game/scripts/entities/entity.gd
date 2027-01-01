@tool
class_name Entity extends Node3D
## Basisklasse aller Spielobjekte. Verknüpfungen laufen über benannte Flags im Level (z. B. Platte setzt "tor1", Tor wartet auf "tor1").
var lvl: Level
var radius := 1.6
func ed() -> bool: return Engine.is_editor_hint()
func _ready():
	build()
	if ed(): return
	lvl = Level.me; add_to_group("entity"); start()
func build(): pass
func start(): pass
func uid() -> String: return lvl.level_id + "/" + str(name)
func f(n: String) -> bool: return n != "" and lvl.flag(n)
func near(p: Player, r := radius) -> bool: return absf(p.global_position.x - global_position.x) < r and absf(p.global_position.y + 0.8 - (global_position.y + 0.8)) < r + 0.8
func body(size: Vector3, pos: Vector3, layer := 1, kind := "static", parent: Node = self) -> PhysicsBody3D:
	var b: PhysicsBody3D = AnimatableBody3D.new() if kind == "anim" else StaticBody3D.new()
	b.collision_layer = layer; b.collision_mask = 0; b.position = pos; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = size; c.shape = s; b.add_child(c); parent.add_child(b); return b
func light(c: Color, e := 1.5, r := 6.0, pos := Vector3.ZERO) -> OmniLight3D: var l := OmniLight3D.new(); l.light_color = c; l.light_energy = e; l.omni_range = r; l.position = pos; l.shadow_enabled = false; l.distance_fade_enabled = true; l.distance_fade_begin = 45; add_child(l); return l
## Leuchtender Vorhang über Toren und Wänden, die nicht übersprungen werden können
func schleier(y0: float, h: float, c: Color, b := 1.3) -> MeshInstance3D: var m := Mat.quad(Mat.get_mat("schleier"), Vector2(b, h), self, Vector3(0, y0 + h / 2, 0.2)); m.set_instance_shader_parameter("icol", c); return m
func label(t: String, size := 64, pos := Vector3.ZERO, col := Color.WHITE) -> Label3D:
	var l := Label3D.new(); l.text = t; l.font = load("res://art/fonts/Fredoka-Bold.ttf"); l.font_size = size; l.pixel_size = 0.006; l.outline_size = 18; l.outline_modulate = Color("2a1f4a"); l.modulate = col; l.position = pos; l.no_depth_test = false; l.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS; add_child(l); return l
