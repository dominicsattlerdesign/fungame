@tool
class_name Deck extends Entity
## Raumstations-Block: Position = Mitte der Oberkante. Dient als Boden, Wand und Decke.
@export var size := Vector2(10, 1)
func build():
	var n := int(ceil(size.x / 2.0)); var k := int(maxf(1, round(size.y))); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Mat.mesh("deck"); mm.instance_count = n * k
	for i in n: for j in k: mm.set_instance_transform(i + j * n, Transform3D(Basis().scaled(Vector3(size.x / n / 2.0, size.y / k, 1)), Vector3(-size.x / 2 + (i + 0.5) * size.x / n, -(j + 0.5) * size.y / k, 0)))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; add_child(mi); if not ed(): body(Vector3(size.x, size.y, 3), Vector3(0, -size.y / 2, 0))
