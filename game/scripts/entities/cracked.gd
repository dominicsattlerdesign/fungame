@tool
class_name Cracked extends Entity
## Rissiger Fels: Theo zerschlägt ihn (Angriff oder Bodenschlag). flag wird gesetzt.
@export var flag := ""
@export var height := 3.0
@export var wall := false     ## unsichtbar nach oben verlängern
var hit_r := 0.9
var hp := 2
var b: Node
var parts: Array = []
func build():
	for i in int(ceil(height / 1.3)): var m := Mat.inst(["rock_a", "rock_b"][i % 2], self, Vector3(0.12 * (i % 2), 0.6 + i * 1.2, 0), 1.05, i * 1.3); parts.append(m)
	for i in 5: var k := Mat.quad(_crack(), Vector2(0.9, 0.9), self, Vector3(sin(i * 2.4) * 0.35, 0.6 + i * height / 6.0, 1.02)); k.rotation.z = i * 1.7
	if wall: schleier(height * 0.9, 9.0, Color("ffb45a"))
	if not ed(): b = body(Vector3(1.7, height if not wall else 22.0, 2.5), Vector3(0, (height if not wall else 22.0) / 2, 0))
static func _crack() -> Material: var m := Fx.mat("p_spark", false).duplicate() as StandardMaterial3D; m.albedo_color = Color(1.0, 0.65, 0.2, 0.9); m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED; m.vertex_color_use_as_albedo = false; return m
func start(): add_to_group("smash"); add_to_group("interact"); if Game.taken(uid()): queue_free()
func can_use(_p, _g) -> bool: return false
func refuse(p): lvl.hud.hint("Der Fels hat Risse! Theo kann ihn mit %s zerschlagen." % Inp.glyph(Game.player_of(0), "attack"), 3.0)
func spark(p): refuse(p)
func smash(_p):
	hp -= 1; Snd.sfx("crack"); lvl.cam.shake(0.25); Fx.burst(self, global_position + Vector3(0, height / 2, 0.8), "p_smoke", Color(0.85, 0.82, 0.8), 14, 0.6, {"add": false, "size": 0.8, "v0": 1.0, "v1": 4.0, "damp": 2.0})
	if hp > 0:
		for m in parts: var tw := create_tween(); var x: float = m.position.x; tw.tween_property(m, "position:x", x + 0.12, 0.05); tw.tween_property(m, "position:x", x, 0.08)
		return
	remove_from_group("smash"); remove_from_group("interact"); b.queue_free(); Game.take(uid()); lvl.set_flag(flag, true, true)
	for m in parts: var tw := create_tween().set_parallel(); tw.tween_property(m, "position", m.position + Vector3(randf_range(-2, 2), randf_range(0.5, 2.0), randf_range(0.5, 3)), 0.5).set_ease(Tween.EASE_OUT); tw.tween_property(m, "rotation", Vector3(randf(), randf(), randf()) * 5, 0.5); tw.tween_property(m, "scale", Vector3.ONE * 0.01, 0.5).set_ease(Tween.EASE_IN)
	await lvl.wait(0.6); queue_free()
