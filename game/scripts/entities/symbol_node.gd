@tool
class_name SymbolNode extends Entity
var pz: SymbolPuzzle
var i := 0
var kind := 0
var lit := false
var m: MeshInstance3D
var o: MeshInstance3D
var ic: Sprite3D
var hit_r := 0.7
var cd := 0.0
func build():
	if kind == 0: m = Mat.inst("totem_drum", self, Vector3(0, 0, -0.7), 1.15)
	else: m = Mat.inst("crystal_pink", self, Vector3(0, 0, -0.7), 1.05)
	o = Mat.inst("orb", self, Vector3(0, 2.05, -0.75), 1.75); ic = SymbolPuzzle.icon(pz.symbols[i], 0.95, self, Vector3(0, 2.05, -0.1)); o.set_instance_shader_parameter("icol", SymbolPuzzle.COL[pz.symbols[i]].darkened(0.35))
func start(): add_to_group("smash" if kind == 0 else "magic"); add_to_group("interact")
func can_use(p, g) -> bool: return kind == 1 and g == "magic" and p.hero == 1 and not lvl.flag(pz.flag)
func refuse(p):
	if lvl.flag(pz.flag): return
	elif kind == 0: lvl.hud.hint("Eine Trommel! Mika kann sie schlagen (%s)." % Inp.glyph(Game.player_of(0), "attack"), 3.0)
	elif p.hero == 0: lvl.hud.hint("Diese Kristallglocke klingt nur bei Luma.", 3.0)
func prompt(_g) -> String: return "Glocke klingen lassen"
func magic(_p): _go()
func smash(_p): if kind == 0: _go()
func _go():
	if cd > 0 or lit: return
	cd = 0.35; Snd.sfx("punch" if kind == 0 else "star", -4); m.scale.y = 0.75 * m.scale.x; create_tween().tween_property(m, "scale:y", m.scale.x, 0.5).set_trans(Tween.TRANS_ELASTIC); Fx.sparkle(self, global_position + Vector3(0, 1.3, 0.2), SymbolPuzzle.COL[pz.symbols[i]]); pz.played(i)
func _process(d): cd -= d; if not ed(): o.set_instance_shader_parameter("energy", 2.6 if lit or lvl.flag(pz.flag) else 0.8)
