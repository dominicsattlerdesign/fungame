@tool
class_name Lavaplatte extends Entity
## Glühender Stein in der Lava: Lumas Funke kühlt ihn ab, dann kann man einige Sekunden darauf stehen.
@export var width := 2.8
@export var zeit := 9.0
var hit_r := 1.2
var mid := 0.1
var b: StaticBody3D
var m: MeshInstance3D
var g: MeshInstance3D
var t := 0.0
func build():
	b = StaticBody3D.new(); b.collision_layer = 4; b.collision_mask = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(width, 0.4, 2.4); c.shape = s; c.position.y = -0.2; b.add_child(c); add_child(b); m = Mat.inst("rock_a", self, Vector3(0, -0.75, 0), 1.0, 0.4); m.scale = Vector3(width / 2.1, 0.8, 1.2)
	g = MeshInstance3D.new(); var cm := SphereMesh.new(); cm.radius = width * 0.52; cm.height = 1.5; g.mesh = cm; g.position.y = -0.75; g.scale.z = 0.8; g.material_override = Mat.make("glow", {"tint": Color("ff6a1a")}); add_child(g); light(Color("ff8a3a"), 1.4, 5.0, Vector3(0, 0.8, 1.2))
func start(): add_to_group("hittable")
func spark(_p):
	if t <= 0: Snd.sfx("crystal"); Snd.sfx("splash", -8); Fx.burst(self, global_position + Vector3(0, 0.3, 0.6), "p_smoke", Color(0.9, 0.95, 1, 0.9), 22, 1.0, {"add": false, "size": 1.0, "v0": 1.0, "v1": 3.0, "dir": Vector3.UP})
	t = zeit * (1.6 if Game.settings.easy else 1.0)
func _physics_process(d):
	if ed(): return
	t -= d; var k := t > 0; b.collision_layer = 4 if k else 0; g.visible = not k or (t < 2.0 and fmod(t, 0.3) < 0.15); m.set_instance_shader_parameter("icol", Color(0.7, 0.9, 1.15) if k else Color(1.4, 0.6, 0.4))
	if not k: for p in lvl.players: if p.alive() and not p.ride and absf(p.global_position.x - global_position.x) < width / 2 and absf(p.global_position.y - global_position.y) < 0.35: p.hurt(global_position); p.velocity.y = 11.0; lvl.hud.hint("Heiß! Luma, kühl den Stein mit einem Funken (%s) ab!" % Inp.glyph(Game.player_of(1), "attack"), 3.0)
