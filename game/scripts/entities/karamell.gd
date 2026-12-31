@tool
class_name Karamell extends Entity
## Klebriger Karamellboden: bremst und verhindert hohe Sprünge. Lumas Zauberlicht macht ihn für einige Sekunden hart.
@export var width := 6.0
@export var zeit := 9.0
var m: MeshInstance3D
var t := 0.0
func build(): m = Mat.inst("karamell", self, Vector3(0, 0.0, 0)); m.scale = Vector3(width, 1.4, 1.0)
func start(): add_to_group("reveal")
func reveal(): t = zeit * (1.5 if Game.settings.easy else 1.0); Snd.sfx("crystal", -4); Fx.burst(self, global_position + Vector3(0, 0.3, 0.8), "p_flake", Color("d8f4ff"), 24, 1.0, {"add": false, "size": 0.4, "v0": 1.0, "v1": 3.0, "box": Vector3(width / 2, 0.1, 0.8)})
func _physics_process(d):
	if ed(): return
	t -= d; m.set_instance_shader_parameter("icol", Color(0.75, 1.15, 1.6) if t > 1.5 or (t > 0 and fmod(t, 0.3) < 0.15) else Color.WHITE)
	if t > 0: return
	for p in lvl.players:
		if p.alive() and p.is_on_floor() and absf(p.global_position.x - global_position.x) < width / 2 + 0.2 and absf(p.global_position.y - global_position.y) < 0.4:
			if p.slow <= 0: Snd.sfx("schmatz", -8); lvl.hud.hint("Iiih, klebrig! Lumas Zauberlicht (%s) macht das Karamell hart." % Inp.glyph(Game.player_of(1), "bumper"), 3.0)
			p.slow = 0.12
