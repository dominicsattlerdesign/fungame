@tool
class_name Luftquelle extends Entity
## Blasenquelle am Meeresgrund: hier können beide Luft holen.
func build(): Mat.inst("quelle", self, Vector3(0, 0, -0.5)); Fx.emitter(self, Vector3(0, 0.6, -0.3), "p_bubble", Color(0.85, 0.98, 1.0), 26, 2.6, {"add": false, "size": 0.42, "v0": 1.2, "v1": 2.4, "dir": Vector3.UP, "spread": 9.0, "grav": Vector3(0, 0.4, 0), "ball": 0.25}); light(Color("8af0ff"), 1.2, 4.0, Vector3(0, 1.2, 0.8))
func start(): add_to_group("luft"); set_meta("r", 2.6)
