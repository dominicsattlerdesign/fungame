class_name MirrorHandle extends Entity
## Drehgriff eines Spiegels (nur Mika).
var pz: BeamPuzzle
var i := 0
var snd := 0.0
func start(): add_to_group("interact"); radius = 1.5
func can_use(p, _g) -> bool: return p.hero == 0 and not lvl.flag(pz.flag)
func refuse(p): if p.hero == 1 and not lvl.flag(pz.flag): lvl.hud.hint("Der Spiegel ist schwer. Mika kann ihn drehen!", 2.0)
func prompt(_g) -> String: return "Halten + links/rechts: Spiegel drehen"
func begin(_p): pass
func hold(p, d) -> bool:
	var a := Inp.axis(p.idx); var x := -a.x if absf(a.x) > absf(a.y) else a.y; snd -= d
	if x != 0: pz.ang[i] += x * d * 26.0; pz.discs[i].rotation.z = deg_to_rad(pz.ang[i]); if snd < 0: snd = 0.25; Snd.sfx("wheel", -14)
	if pz.on_t <= 0: lvl.hud.hint("Ohne Licht kein Strahl. Luma, weck den Lichtkristall!", 1.0)
	return not lvl.flag(pz.flag)
func end(_p): pass
func anim(_p) -> String: return "crank"
