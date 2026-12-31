@tool
class_name PushStone extends Entity
## Schwerer Steinblock: Mika schiebt (dagegenlaufen) oder zieht (Interagieren halten).
var b: CharacterBody3D
var v := 0.0
var home := Vector3.ZERO
var snd_t := 0.0
func build(): Mat.inst("pushstone", self); 
func start():
	add_to_group("pushstone"); home = global_position; b = CharacterBody3D.new(); b.collision_layer = 1; b.collision_mask = 1; var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(1.6, 1.58, 1.6); c.shape = s; c.position.y = 0.8; b.add_child(c); add_child(b); b.top_level = true; b.global_position = global_position
func move(x: float): v = x
func too_heavy(p): if p.emote_t <= 0: p.emote_t = 1.5; lvl.hud.hint("Uff, viel zu schwer für Luma! Mika kann schieben.", 2.0)
func on_respawn(): if b: b.global_position = home; global_position = home
func _physics_process(d):
	if ed(): return
	b.velocity = Vector3(v, b.velocity.y - 30 * d if not b.is_on_floor() else -0.5, 0); snd_t -= d
	if absf(v) > 0.1 and snd_t < 0: snd_t = 0.7; Snd.sfx("stone", -8); Fx.dust(self, global_position + Vector3(-signf(v) * 0.7, 0.1, 0.8), 4)
	b.move_and_slide(); b.global_position.z = 0; global_position = b.global_position; v = 0
	if global_position.y < lvl.water_y - 1.5: Fx.splash(self, global_position); on_respawn(); b.velocity = Vector3.ZERO
