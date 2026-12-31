@tool
class_name Npc extends Entity
## Freundliche Figur. lines: "Name|Text" je Zeile. action: shop | igel | "" ; flag wird nach dem Gespräch gesetzt.
@export var sprite := "eule"
@export var height := 1.8
@export var who := "Professor Eulalius"
@export_multiline var lines := ""
@export_multiline var lines_after := ""
@export var voice := "talk_owl"
@export var action := ""
@export var flag := ""
@export var card := ""
@export var faces_left := false
@export var auto_ := false
var s: CreatureSprite
var bub: Label3D
var talking := false
func build(): s = CreatureSprite.new(); add_child(s); s.setup(sprite, height); s.facing = -1.0 if faces_left else 1.0; s.scale.x = s.facing; bub = label("!", 150, Vector3(0, height + 0.45, 0), Color("ffe27a"))
func start(): add_to_group("interact"); radius = 2.0; if action == "" and flag != "" and lvl.flag(flag): bub.visible = false
func can_use(_p, _g) -> bool: return not talking
func prompt(_g) -> String: return "Einkaufen" if action == "shop" else "Reden"
func _process(_d): bub.position.y = height + 0.45 + sin(Time.get_ticks_msec() * 0.004) * 0.08
func _physics_process(_d):
	if ed() or not auto_ or lvl.cut or lvl.flag(flag) or talking: return
	for p in lvl.players: if p.alive() and (p.is_on_floor() or p.swim) and near(p, 3.2): use(p); return
func parse(t: String) -> Array:
	var o := []
	for l in t.split("\n"):
		if l.strip_edges() == "": continue
		var n := l.get_slice("|", 0) if l.contains("|") else who; var tx := l.get_slice("|", 1) if l.contains("|") else l
		o.append([sprite if n == who else ("hero0" if n == "Mika" else "hero1"), n, tx, voice if n == who else "talk_hero"])
	return o
func use(p):
	talking = true; s.facing = signf(p.global_position.x - global_position.x) if p.global_position.x != global_position.x else 1.0; bub.visible = false; s.hit(-0.15)
	var after := flag != "" and lvl.flag(flag) and lines_after != ""
	if action == "igel": await _igel()
	else: await lvl.say(parse(lines_after if after else lines))
	if card != "": Game.card(card)
	if action == "shop": await lvl.hud.shop()
	if flag != "": lvl.set_flag(flag, true, true)
	await lvl.wait(0.3); talking = false
func _igel():
	var need := ["glockenblume", "sonnenauge", "funkelfarn"]; var have := need.filter(func(n): return Game.data.pflanzen.has(n)).size()
	if lvl.flag("igel_fertig"): await lvl.say(parse("Danke noch mal! Mein Stachelgarten blüht wie nie zuvor!"))
	elif have < 3: await lvl.say(parse("Hallo ihr zwei! Ich bin Igelina. Auf meinem Rücken wächst ein Garten.\nMir fehlen noch drei Pflanzen: Mondglocke, Sonnenauge und Funkelfarn. Sie wachsen hier im Dorf.\n%s" % ("Eine versteckt sich gern. Lumas Zauberlicht findet sie bestimmt!" if have == 0 else "Ihr habt schon %d von 3. Toll!" % have)))
	else: await lvl.say(parse("Oh! Alle drei! Ihr seid die Allerbesten!\nHier, nehmt dieses Kostüm. Das habe ich selbst bestickt. Mit meinen eigenen Stacheln!")); lvl.set_flag("igel_fertig", true, true); Game.unlock_costume("m3"); Game.unlock_costume("l3"); Game.erfolg("blumen"); Game.add_coin(20); Fx.confetti(self, global_position + Vector3(0, 1.5, 0))
