@tool
class_name Sprout extends Entity
## Zauberpflanze: wächst, solange Luma sie verzaubert (Fähigkeit halten). Mika klettert an der Ranke. Mit flag bleibt sie für immer.
@export var height := 7.0
@export var flag := ""
var k := 0.0
var segs: Array = []
var holder: Player
var sp: MeshInstance3D
var snd := 0.0
func build():
	sp = Mat.inst("sprout", self); for i in int(ceil(height)): var m := Mat.inst("vine", self, Vector3(0, i, -0.35), 1.0, i * 1.1); m.scale = Vector3.ONE * 0.01; m.visible = false; segs.append(m)
func start(): add_to_group("magic"); add_to_group("vine"); add_to_group("interact"); light(Color("9aff6a"), 1.2, 5.0, Vector3(0, 0.8, 0.8)); radius = 2.6
func fixed() -> bool: return flag != "" and lvl.flag(flag)
func can_use(p, g) -> bool: return g == "magic" and p.hero == 1 and not fixed()
func refuse(p): if p.hero == 0 and k < 0.2: lvl.hud.hint("Eine Zauberpflanze! Luma kann sie wachsen lassen.", 2.5)
func prompt(_g) -> String: return "Halten: Pflanze wachsen lassen"
func begin(p): holder = p
func hold(p, _d) -> bool:
	if lvl.partner_of(p).mode != "climb": lvl.hud.hint("Weiter halten! Mika kann jetzt an der Ranke hochklettern (nach oben drücken).", 1.0)
	return not fixed()
func end(_p): holder = null
func anim(_p) -> String: return "channel"
func magic(_p): pass
func top_y() -> float: return global_position.y + height * k
func can_climb(p) -> bool: return k > 0.6 and absf(p.global_position.x - global_position.x) < 0.75 and p.global_position.y > global_position.y - 0.3 and p.global_position.y < top_y()
func _process(d):
	if ed(): return
	var climbing: bool = lvl.players.any(func(p): return p.mode == "climb" and p.vine == self)
	var up := fixed() or holder != null; k = move_toward(k, 1.0 if up else 0.0, d * (0.75 if up else (0.10 if climbing else 0.16))); snd -= d
	if holder and k < 1 and snd < 0: snd = 1.1; Snd.sfx("grow")
	if holder and randf() < d * 14: Fx.burst(self, global_position + Vector3(randf_range(-0.6, 0.6), randf() * height * k, 0.3), "p_leaf", Color("a8ff7a"), 3, 0.8, {"add": false, "size": 0.3})
	sp.scale = Vector3.ONE * (1.0 + k * 0.5)
	for i in segs.size(): var q := clampf(k * segs.size() - i, 0, 1); segs[i].visible = q > 0.02; segs[i].scale = Vector3(1.25 * q + 0.01, q + 0.01, 1.25 * q + 0.01)
