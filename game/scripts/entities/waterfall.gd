@tool
class_name Waterfall extends Entity
## Wasserfall mit Gischt, Nebel und Geräusch. Position = Oberkante Mitte.
@export var width := 4.0
@export var height := 10.0
@export var basin := true
func build():
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 14
	for i in n + 1:
		var v := float(i) / n; var y := -height * v; var z := 0.9 * sqrt(v) * minf(1.0, v * 6.0) + (-1.6 * (1 - minf(1, v * 12)))
		for j in 7: var u := j / 6.0; st.set_uv(Vector2(u, v)); st.set_normal(Vector3(0, 0.1, 1)); st.add_vertex(Vector3((u - 0.5) * width * (1 + v * 0.15), y if v > 0 else 0.0, z - absf(u - 0.5) * 0.5))
	for i in n: for j in 6: var q := i * 7 + j; for k in [q, q + 1, q + 8, q, q + 8, q + 7]: st.add_index(k)
	var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = Mat.make("waterfall", {"noise_t": Mat.tex("noise"), "caus": Mat.tex("caustics"), "len": height, "wid": width}); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	Fx.emitter(self, Vector3(0, -height + 0.3, 1.1), "p_smoke", Color(1, 1, 1, 0.32), int(width * 7), 2.0, {"add": false, "size": 1.9, "v0": 0.5, "v1": 1.8, "spread": 70.0, "grav": Vector3(0, 0.3, 0), "box": Vector3(width / 2, 0.1, 0.4), "fade": true})
	Fx.emitter(self, Vector3(0, -height + 0.2, 1.2), "p_glow", Color(0.9, 1, 1, 0.9), int(width * 9), 0.8, {"add": false, "size": 0.2, "v0": 2.0, "v1": 4.5, "spread": 40.0, "grav": Vector3(0, -10, 0), "box": Vector3(width / 2, 0.1, 0.3)})
	if not ed(): Snd.ambient(self, "amb_water", Vector3(0, -height * 0.6, 2), 16, -2)
