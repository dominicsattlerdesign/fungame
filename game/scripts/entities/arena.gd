@tool
class_name Arena extends Entity
## Kreaturen-Arena: Sind beide drin, schließen sich die Tore ("zu"-Flag), dann kommen mehrere Wellen. Danach bleibt alles offen ("flag").
@export var breite := 11.0                       ## halbe Breite
@export var wellen := PackedStringArray(["pilz,pilz", "schleim,flatter"])
@export var flag := "arena"
@export var riese := ""                          ## Bild für "gross"
var an := false
var w := 0
var da: Array = []
var pause_ := 0.0
func offen() -> String: return flag + "_offen"
func start(): if not lvl.flag(flag): lvl.set_flag(offen(), true)
func on_respawn():
	for e in da: if is_instance_valid(e): e.queue_free()
	da = []; an = false; w = 0; if not lvl.flag(flag): lvl.set_flag(offen(), true)
func _physics_process(d):
	if ed() or lvl.cut or lvl.flag(flag): return
	if not an:
		if lvl.players.all(func(p): return p.alive() and absf(p.global_position.x - global_position.x) < breite - 1.5 and absf(p.global_position.y - global_position.y) < 14.0): an = true; w = 0; pause_ = 1.2; lvl.set_flag(offen(), false); lvl.hud.hint("Die Tore sind zu! Haltet zusammen!", 3.0); Snd.sfx("gate"); lvl.cam.zone = {"pos": global_position + Vector3(0, 2.6, 0), "dist": 18.0, "w": 0.6}
		return
	da = da.filter(func(e): return is_instance_valid(e) and not e.dead); pause_ -= d
	if not da.is_empty() or pause_ > 0: return
	if w >= wellen.size():
		lvl.cam.zone = {}; lvl.set_flag(flag, true, true); Snd.sfx("cheer"); Game.add_coin(15); lvl.stats.coins += 15; Game.toast.emit("Arena geschafft! +15 Münzen", "muenze"); Fx.confetti(self, global_position + Vector3(0, 3, 0)); for p in lvl.players: p.hearts = 3; p.pup.play("cheer", 1.4)
		lvl.hud.refresh(); return
	w += 1; lvl.hud.hint("Welle %d von %d!" % [w, wellen.size()], 2.0); var l := wellen[w - 1].split(","); Snd.sfx("charge", -6)
	for i in l.size():
		var e := Enemy.new(); e.kind = l[i]; e.range_ = breite - 4.5; if l[i] == "gross": e.bild = riese
		var mitte := (lvl.players[0].global_position.x + lvl.players[1].global_position.x) / 2.0 - global_position.x; var s := -1.0 if (i % 2 == 0) == (mitte > 0) else 1.0
		e.position = global_position + Vector3(s * (breite - 3.0 - (i / 2) * 2.2), {"flieg": 2.4 + 0.8 * (i % 2), "schweb": 3.0}.get(Enemy.ART[l[i]][0], 0.0), 0); e.dir = -s; lvl.add_child(e); da.append(e); Fx.poof(lvl, e.global_position + Vector3(0, 0.8, 0.3)); e.scale = Vector3.ONE * 0.1; e.create_tween().tween_property(e, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK)
	pause_ = 0.8
