@tool
class_name SymbolPuzzle extends Entity
## Teamrätsel: Steintrommeln (nur Mika) und Kristallglocken (nur Luma) in der richtigen Reihenfolge.
## Das Wandbild zeigt die Reihenfolge nur kurz, wenn Luma ihr Zauberlicht benutzt.
@export var order := PackedInt32Array([0, 3, 1, 2])
@export var kinds := PackedInt32Array([0, 1, 0, 1])   ## 0 = Trommel, 1 = Glocke
@export var symbols: PackedStringArray = ["sonne", "mond", "blatt", "stern"]
@export var spacing := 3.6
@export var flag := "symbole"
var nodes: Array = []
var icons: Array = []
var step := 0
var show_t := 0.0
const COL := {"sonne": Color("ffb52e"), "mond": Color("8ab4ff"), "blatt": Color("7ae85a"), "stern": Color("ff8ae0")}
static func icon(n: String, size: float, parent: Node, pos: Vector3) -> Sprite3D: var s := Sprite3D.new(); s.texture = load("res://art/sprites/sym_%s.png" % n); s.pixel_size = size / 256.0; s.shaded = false; s.position = pos; s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED; parent.add_child(s); return s
func build():
	for i in kinds.size():
		var nd := SymbolNode.new(); nd.pz = self; nd.i = i; nd.kind = kinds[i]; nd.position = Vector3((i - (kinds.size() - 1) / 2.0) * spacing, 0, 0); nodes.append(nd); add_child(nd)
	var wall := Node3D.new(); wall.position = Vector3(0, 0, -3.4); add_child(wall)
	for x in [-1, 0, 1]: var w := Mat.inst("gate", wall, Vector3(x * 2.55, -0.2, 0)); w.rotation.y = PI / 2; w.scale = Vector3(0.7, 1.25, 1.0); w.set_instance_shader_parameter("icol", Color(0.3, 0.3, 0.4))
	for k in order.size(): icons.append(icon(symbols[order[k]], 1.5, wall, Vector3((k - (order.size() - 1) / 2.0) * 1.85, 3.2, 0.62))); icons[k].modulate.a = 1.0 if ed() else 0.0
func start(): add_to_group("reveal"); if lvl.flag(flag): step = order.size(); show_t = 1e9
func reveal(): if step < order.size(): show_t = 7.0; Snd.sfx("success", -8); lvl.hud.hint("Merkt euch die Reihenfolge – von links nach rechts!", 4.0)
func _process(d): if not ed(): show_t -= d; for k in icons.size(): icons[k].modulate.a = move_toward(icons[k].modulate.a, (0.55 + 0.45 * sin(Time.get_ticks_msec() * 0.003 - k) * 0.4 + 0.2) if show_t > 0 else 0.0, d * 1.6)
func played(i: int):
	if step >= order.size(): return
	if order[step] == i:
		step += 1; Snd.sfx("crystal", 0, 0.0); nodes[i].lit = true
		if step >= order.size(): show_t = 1e9; lvl.set_flag(flag, true, true); Snd.sfx("star"); Fx.confetti(self, global_position + Vector3(0, 3, 0)); for p in lvl.players: p.pup.play("cheer", 1.4)
	else:
		step = 0; Snd.sfx("wrong"); for n in nodes: n.lit = false
		lvl.hud.hint("Ups, andere Reihenfolge! Lumas Zauberlicht (%s) zeigt das Wandbild." % Inp.glyph(Game.player_of(1), "bumper"), 4.0); for p in lvl.players: p.pup.play("shock", 0.7)
