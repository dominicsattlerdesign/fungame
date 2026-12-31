class_name Laubdach extends Node3D
## Unsichtbares Blätterdach bzw. Wolken über dem Weg: wirft nur Schatten. So entstehen Lichtflecken am Boden und Strahlen im Dunst.
static func bauen(l: Level):
	var art: String = Welt.v("dach"); if art == "": return
	var d := Laubdach.new(); l.add_child(d); var r := RandomNumberGenerator.new(); r.seed = 77; var dir := -l.mood.sun.global_basis.z; var T := {}; var x := l.min_x - 14.0; var y := 0.0
	var dicht: float = Welt.v("dach_d")
	while x < l.max_x + 14.0:
		var g := l.ground_y(x); if g > -900: y = g
		# Punkt am Boden, der beschattet werden soll, entlang des Sonnenstrahls nach oben verschoben
		var z := r.randf_range(-6.5, 3.0); var h := r.randf_range(11.0, 14.0) if art == "laubdach" else 22.0
		var p := Vector3(x, y, z) - dir * (h / maxf(0.2, -dir.y)); var s := r.randf_range(0.7, 1.35) if art == "laubdach" else r.randf_range(0.9, 1.8)
		var k := int(floor(x / 20.0)); if not T.has(k): T[k] = []
		T[k].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * s), p)); x += r.randf_range(0.5, 1.5) * dicht
	for k in T:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Mat.mesh(art); mm.instance_count = T[k].size()
		for i in T[k].size(): mm.set_instance_transform(i, T[k][i])
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; d.add_child(mi)
