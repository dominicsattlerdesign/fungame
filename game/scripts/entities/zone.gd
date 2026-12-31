@tool
class_name Zone extends Entity
## Unsichtbare Auslöser-Zone: Hinweistext, Musik, Stimmung, Kamera. {0:jump} im Text = Taste von Mika, {1:ability} = Taste von Luma.
@export var width := 6.0
@export var height := 12.0
@export_multiline var hint := ""
@export var music := ""
@export var mood := ""
@export var cam_pos := Vector3.ZERO
@export var cam_dist := 0.0
@export var until_flag := ""
@export var hint_time := 6.0
var inside := false
func _physics_process(_d):
	if ed() or lvl.cut: return
	var n := false
	for p in lvl.players: if p.alive() and absf(p.global_position.x - global_position.x) < width / 2 and absf(p.global_position.y - global_position.y) < height / 2: n = true
	if n == inside: return
	inside = n; var done := until_flag != "" and lvl.flag(until_flag)
	if n:
		if hint != "" and not done: lvl.hud.hint(fill(hint), hint_time)
		if music != "": Snd.music(music)
		if mood != "": lvl.mood.blend_to(mood)
		if cam_dist > 0: lvl.cam.zone = {"pos": global_position + cam_pos, "dist": cam_dist, "w": 0.55}
	elif cam_dist > 0: lvl.cam.zone = {}
static func fill(t: String) -> String:
	for h in 2: for a in Inp.ACTIONS: t = t.replace("{%d:%s}" % [h, a], "[%s]" % Inp.glyph(Game.player_of(h), a))
	for h in 2: t = t.replace("{%d:move}" % h, Inp.move_name(Game.player_of(h)))
	return t
