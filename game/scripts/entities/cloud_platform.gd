class_name CloudPlatform extends Node3D
## Lumas Zauberwolke: trägt beide Spieler einige Sekunden.
const LIFE := 7.0
var t := 0.0
var m: MeshInstance3D
var b: AnimatableBody3D
var gone := false
func _ready():
	m = Mat.inst("cloudplat", self, Vector3(0, 0.02, 0)); m.scale = Vector3.ONE * 0.05; create_tween().tween_property(m, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK)
	b = AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 4; b.collision_mask = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(2.7, 0.3, 2); c.shape = s; b.add_child(c); b.position.y = -0.15; add_child(b); b.add_to_group("oneway"); b.set_meta("top", func(): return global_position.y)
	Fx.burst(self, global_position, "p_smoke", Color(1, 1, 1, 0.8), 14, 0.6, {"add": false, "size": 0.9, "v0": 1.0, "v1": 3.0, "damp": 3.0}); var g := Fx.emitter(self, Vector3(0, -0.4, 0), "p_spark", Color("c8b8ff"), 8, 1.0, {"size": 0.22, "v0": 0.2, "v1": 0.8, "box": Vector3(1.2, 0.1, 0.6), "grav": Vector3(0, -0.6, 0)}); g.local_coords = false
func _process(d):
	t += d; m.position.y = 0.02 + sin(t * 3) * 0.03
	if t > LIFE - 1.5: m.visible = fmod(t, 0.2) > 0.07
	if t > LIFE and not gone: vanish()
func vanish():
	if gone: return
	gone = true; b.queue_free(); Fx.poof(get_parent(), global_position); queue_free()
