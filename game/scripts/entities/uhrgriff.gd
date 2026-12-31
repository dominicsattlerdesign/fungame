class_name Uhrgriff extends Entity
## Griff der Uhr: Mika stellt den kurzen Zeiger (Stunden), Luma den langen (Minuten).
var uhr: Uhrraetsel
var hero := 0
func build():
	Mat.inst("wheel_stand" if hero == 0 else "emitter", self, Vector3(0, 0, -0.6), 1.0 if hero == 0 else 0.6)
	if hero == 0: Mat.inst("wheel", self, Vector3(0, 1.0, -0.35), 1.0)
	else: var o := Mat.inst("orb", self, Vector3(0, 1.1, -0.6), 0.9); o.set_instance_shader_parameter("icol", Color("b07aff"))
func start():
	add_to_group("interact")
	if hero == 1: add_to_group("magic")
func can_use(p, g) -> bool: return p.hero == hero and not lvl.flag(uhr.flag) and g == ("interact" if hero == 0 else "magic")
func refuse(p): if p.hero != hero and not lvl.flag(uhr.flag): lvl.hud.hint("Diesen Griff bedient %s." % Game.HEROES[hero], 2.0)
func prompt(_g) -> String: return "Halten + links/rechts: " + ("kurzer Zeiger" if hero == 0 else "langer Zeiger")
func begin(_p): cd = 0.0
var cd := 0.0
func hold(p, d) -> bool:
	cd -= d; var x: float = p.ax().x
	if absf(x) > 0.4 and cd <= 0: cd = 0.34; uhr.dreh(hero, int(signf(x)))
	return not lvl.flag(uhr.flag)
func end(_p): pass
func anim(_p) -> String: return "crank" if hero == 0 else "channel"
