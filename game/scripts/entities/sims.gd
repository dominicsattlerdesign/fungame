@tool
class_name Sims extends Entity
## Felsvorsprung an einer Kletterwand: von unten durchspringbar, oben fest. Aussehen kommt aus der Welt (Gras, Sand, Torte, Pflaster …).
## Position = Mitte der Oberkante.
@export var width := 4.6
@export var dicke := 1.1
@export var tief := 4.6        ## reicht nach hinten bis in die Wand
@export var saat := 1
func build():
	var g := Ground.new(); g.solid = false; g.path = false; g.front = 1.45; g.back = tief; g.back_rise = 0.25; g.bottom = -dicke; g.seed_ = saat; g.grass = 0.7; g.flowers = 0.8
	g.points = PackedVector2Array([Vector2(0, 0), Vector2(width * 0.5, 0), Vector2(width, 0)]); g.position = Vector3(-width / 2, 0, 0); add_child(g)
	if not ed(): var b := body(Vector3(width, 0.6, 2.4), Vector3(0, -0.3, 0), 4); b.add_to_group("oneway"); b.set_meta("fest", [width, 0.6]); b.set_meta("top", func(): return global_position.y)
