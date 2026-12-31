class_name ChargeCrystal extends Entity
var cn: TeamCannon
var o: MeshInstance3D
var bar: Label3D
var snd := 0.0
func build(): Mat.inst("emitter", self, Vector3(0, 0, -0.5), 0.85); o = Mat.inst("orb", self, Vector3(0, 1.5, -0.5), 1.2); bar = label("", 60, Vector3(0, 2.5, 0), Color("7affea"))
func start(): add_to_group("magic"); add_to_group("interact"); light(Color("7affea"), 1.0, 4.0, Vector3(0, 1.5, 0.8))
func can_use(p, g) -> bool: return g == "magic" and p.hero == 1 and not cn.done()
func refuse(p): if p.hero == 0 and not cn.done(): lvl.hud.hint("Hier lädt Luma die Energie. Mika zielt an der Kanone!", 3.0)
func prompt(_g) -> String: return "Halten: Energie laden"
func magic(_p): pass
func begin(_p): snd = 0
func hold(_p, d) -> bool:
	if cn.ball == null: cn.charge = minf(1.0, cn.charge + d / 2.2)
	snd -= d; if snd < 0 and cn.charge < 1: snd = 1.4; Snd.sfx("charge", -6)
	if randf() < d * 20 and cn.charge < 1: Fx.burst(self, global_position + Vector3(0, 1.5, 0), "p_spark", Color("7affea"), 3, 0.5, {"size": 0.3})
	return not cn.done()
func end(_p): pass
func anim(_p) -> String: return "channel"
func _process(_d): o.set_instance_shader_parameter("icol", Color("8a6aff").lerp(Color("6affe8"), cn.charge)); o.set_instance_shader_parameter("energy", 1 + cn.charge * 2); bar.text = "" if cn.done() else ("Geladen!" if cn.charge >= 1 else ("%d %%" % int(cn.charge * 100) if cn.charge > 0 else ""))
