class_name CamRig extends Node3D
## Koop-Kamera: folgt beiden, zoomt bei Abstand heraus, hält beide im Bild, Zonen und Kamerafahrten.
const FOV := 38.0
const MIN_D := 18.5
const MAX_D := 38.0
const WEIT := 1.28        ## Zonen, Rätsel und Bosse: Abstand gegenüber den Angaben im Level
var cam := Camera3D.new()
var lvl: Level
var center := Vector3.ZERO
var dist := 19.0
var zone := {}
var film := {}
var trauma := 0.0
var look := 0.0
var hub := 2.6            ## so weit liegt die Bildmitte über den Füßen: mehr Himmel und Weg nach oben, weniger Erdreich
var _n := 0.0
func _ready():
	cam.fov = FOV; cam.near = 0.3; cam.far = 420; cam.rotation_degrees.x = -7.5; add_child(cam); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; cam.make_current(); process_priority = 50
func half_w(d := dist) -> float: return d * tan(deg_to_rad(FOV / 2)) * 16.0 / 9.0
func want() -> Array:
	if not film.is_empty(): return [film.pos, film.dist * 1.15]
	var P: Array = lvl.players; var a: Vector3 = P[0].global_position; var b: Vector3 = P[1].global_position
	# Blasen zählen kaum, damit die Kamera beim aktiven Kind bleibt
	if not P[0].alive() and P[1].alive(): a = b + (a - b).limit_length(4.0)
	elif not P[1].alive() and P[0].alive(): b = a + (b - a).limit_length(4.0)
	var c := (a + b) * 0.5; var w := absf(a.x - b.x) + 10.0; var h := absf(a.y - b.y) + 9.0; look = lerpf(look, clampf((P[0].velocity.x + P[1].velocity.x) * 0.16, -2.4, 2.4), 0.03)
	var d := clampf(maxf(w / (2.0 * tan(deg_to_rad(FOV / 2)) * 16.0 / 9.0), h / (2.0 * tan(deg_to_rad(FOV / 2)))), MIN_D, MAX_D); c.x += look
	if lvl_dialog(): c.y -= 1.7
	if not zone.is_empty(): c = c.lerp(zone.pos, zone.get("w", 0.6)); d = maxf(d, zone.dist * WEIT)
	# Rätsel: alle Antworten und beide Kinder bleiben im Bild
	if zone.get("alle", false): for p in P: if p.alive(): d = clampf(maxf(d, (absf(p.global_position.x - c.x) + 1.5) / (tan(deg_to_rad(FOV / 2)) * 16.0 / 9.0)), MIN_D, MAX_D)
	return [c, d]
## Die Figuren stehen im unteren Bilddrittel; bei großem Höhenabstand, in Gesprächen und Zonen rückt die Mitte zurück
func want_hub() -> float:
	if not film.is_empty() or lvl_dialog(): return 0.9
	var H := dist * tan(deg_to_rad(FOV / 2)); var dy := absf(lvl.players[0].global_position.y - lvl.players[1].global_position.y) if lvl.players.all(func(p): return p.alive()) else 0.0
	var l := clampf(minf(H * 0.45, H - dy * 0.5 - 2.4), 0.9, 4.5); if lvl.players[0].swim or lvl.players[0].gdir < 0: l = 0.9
	return l if zone.is_empty() else lerpf(l, 1.1, clampf(zone.get("w", 0.6) * 1.2, 0.0, 1.0))
func snap(): var w := want(); center = w[0]; dist = w[1]; hub = want_hub(); _place()
func _process(d):
	if not lvl or lvl.players.size() < 2: return
	var w := want(); var kx := 1.0 - exp(-d * (2.6 if film.is_empty() else film.get("speed", 1.8))); center.x = lerpf(center.x, w[0].x, 1 - exp(-d * 4.5) if film.is_empty() else kx); center.y = lerpf(center.y, w[0].y, kx); dist = lerpf(dist, w[1], 1 - exp(-d * (3.0 if w[1] > dist else 1.4)))
	trauma = maxf(0, trauma - d * 1.4); _n += d * 38; hub = lerpf(hub, want_hub(), 1.0 - exp(-d * 1.8)); _place()
func _place():
	var hw := half_w(); var x := clampf(center.x, lvl.min_x + hw * 0.55, lvl.max_x - hw * 0.55); var s := trauma * trauma * 0.9; cam.position = Vector3(x + sin(_n) * s, maxf(center.y, lvl.water_y + 2.2) + hub + dist * 0.135 + cos(_n * 1.3) * s, dist)
	if lvl.mood: lvl.mood.linse.dof_blur_far_distance = dist + 19.0
func shake(a: float): trauma = minf(1.0, trauma + a)
## Verhindert, dass jemand weiter weglaeuft, als die Kamera zeigen kann
func clamp_vx(p: Player, vx: float) -> float:
	var x := p.global_position.x
	if x < lvl.min_x + 0.5 and vx < 0 or x > lvl.max_x - 0.5 and vx > 0: return 0.0
	var o := p.partner(); if not o.alive(): return vx
	var gap := x - o.global_position.x; var mx := half_w(MAX_D) * 2.0 - 6.0
	if absf(gap) > mx and signf(vx) == signf(gap):
		# Der Nachzügler wird zur Blase und fliegt hinterher – niemand muss warten. Arbeitet er gerade an etwas, stoppt der Vordere.
		if o.mode in ["normal", "climb"] and not lvl.cut: o.to_bubble()
		else: return 0.0
	return vx
func film_to(pos: Vector3, d: float, t: float, sp := 1.8): film = {"pos": pos, "dist": d, "speed": sp}; await lvl.wait(t)
func film_end(): film = {}

func lvl_dialog() -> bool: return Level.me != null and Level.me.dialog != null and Level.me.dialog.active
