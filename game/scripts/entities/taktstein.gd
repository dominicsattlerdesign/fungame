@tool
class_name Taktstein extends Entity
## Plattformen im Rhythmus: Gruppe 0 und Gruppe 1 sind abwechselnd fest. Kurz vorher blinken sie.
@export var gruppe := 0
@export var width := 2.6
@export var takt := 3.0
@export var farbe := Color("ff9a4a")
static var _snd := 0
var b: StaticBody3D
var m: MeshInstance3D
var r: MeshInstance3D
var on := true
func build():
	b = StaticBody3D.new(); b.collision_layer = 4; b.collision_mask = 0; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(width, 0.3, 2.4); c.shape = s; c.position.y = -0.15; b.add_child(c); add_child(b); b.add_to_group("oneway"); b.set_meta("fest", [width, 0.3]); b.set_meta("top", func(): return global_position.y)
	m = Mat.inst("lift" if Welt.cur != "weltall" else "deck", b); m.scale = Vector3(width / 3.0, 1, 1) if Welt.cur != "weltall" else Vector3(width / 2.0, 0.4, 0.85); if Welt.cur == "weltall": m.position.y = -0.2
	r = MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(width + 0.15, 0.08, 2.5); r.mesh = bm; r.material_override = Mat.make("glow", {"tint": farbe}); r.position.y = -0.1; add_child(r)
func _physics_process(_d):
	if ed(): return
	var t := Engine.get_physics_frames() / 60.0; var k := fmod(t / takt + gruppe * 0.5, 1.0); var n := k < 0.72   # kurze Überlappung, damit man in Ruhe wechseln kann
	if n != on:
		on = n; b.collision_layer = 4 if n else 0; b.visible = n; if n: m.scale.y = 0.2; create_tween().tween_property(m, "scale:y", 1.0 if Welt.cur != "weltall" else 0.4, 0.25).set_trans(Tween.TRANS_BACK)
		if n and _snd != Engine.get_physics_frames() and lvl.players.any(func(p): return p.global_position.distance_to(global_position) < 12): _snd = Engine.get_physics_frames(); Snd.sfx("drum%d" % (gruppe + 1), -8)
	r.visible = true if not n else k < 0.56 or fmod(t, 0.16) < 0.08; r.scale = Vector3.ONE * (1.0 if n else 0.85)
