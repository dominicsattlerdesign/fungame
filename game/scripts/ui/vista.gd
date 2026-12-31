class_name Vista extends Node3D
## Stimmungsvolle Szene am Portal für Hauptmenü und Abspann.
var cam := Camera3D.new()
var pups: Array[Puppet] = []
var t := 0.0
@export var preset := "morgen"
var base := Vector3(15.5, 4.4, 14.5)
func _ready():
	var m := Mood.new(); m.preset = preset; add_child(m); var b := Backdrop.new(); b.length = 60; b.water_y = -3.5; add_child(b)
	var g := Ground.new(); g.points = PackedVector2Array([Vector2(0, 1.0), Vector2(5, 0.6), Vector2(12, 0), Vector2(26, 0), Vector2(31, 0.5)]); g.position = Vector3(2, 0, 0); add_child(g)
	var g2 := Ground.new(); g2.points = PackedVector2Array([Vector2(0, 5.5), Vector2(16, 6.5)]); g2.position = Vector3(-16, 0, -4.5); g2.solid = false; g2.path = false; add_child(g2)
	var wf := Waterfall.new(); wf.position = Vector3(1.6, 5.9, -5.8); wf.height = 9.4; wf.width = 3.6; add_child(wf)
	var g3 := Ground.new(); g3.points = PackedVector2Array([Vector2(0, 6.4), Vector2(12, 7.2)]); g3.position = Vector3(3.4, 0, -10.0); g3.solid = false; g3.path = false; add_child(g3)
	var pg := PortalGate.new(); pg.exit = false; pg.position = Vector3(22.5, 0, -0.6); pg.scale = Vector3.ONE * 1.25; add_child(pg); pg.set_physics_process(false)
	for a in [["tree_giant", 28.5, 0.3, -5.2, 0.8], ["tree_blossom", 7.5, 0.5, -4.2, 1.0], ["tree_oak_a", 14.8, 0.2, -5.4, 1.0], ["mush_big", 18.0, 0, -4.4, 0.75], ["mush_red", 11.0, 0.1, -2.6, 1.6], ["mush_glow", 26.6, 0, -1.8, 1.5], ["bush_a", 4.6, 0.6, -2.4, 1.0], ["rock_a", 29.0, 0, 0.4, 0.9], ["crystal_blue", 26.0, 0, -3.0, 1.0], ["bush_c", 16.8, 0, 2.0, 0.6], ["lantern", 13.2, 0, -1.6, 1.0]]: Mat.inst(a[0], self, Vector3(a[1], a[2], a[3]), a[4], a[1])
	var l := Life.new(); l.length = 34; l.water_y = -3.5; l.butterflies = 9; l.birds = 5; l.fish = 6; l.shafts = 6; add_child(l)
	for h in 2: var p := Puppet.new(); add_child(p); p.setup(h); p.scale = Vector3.ONE; p.position = Vector3(17.6 + h * 1.9, 0.0, 0.5); p.facing = 1.0 if h == 0 else -1.0; pups.append(p)
	cam.fov = 40; add_child(cam); cam.make_current(); _cam()
func _cam(): cam.position = base + Vector3(sin(t * 0.13) * 0.9, sin(t * 0.21) * 0.25, 0); cam.look_at(Vector3(15.2 + sin(t * 0.13) * 0.4, 2.9, -2))
func _process(d):
	t += d; _cam()
	if randf() < d * 0.35: pups.pick_random().play(["laugh", "cheer", "ability", "talk"].pick_random(), 1.3)
