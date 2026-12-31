extends Node
## Musik mit Überblendung und Soundeffekt-Pool.
var pool: Array[AudioStreamPlayer] = []
var mus: Array[AudioStreamPlayer] = []
var cur := 0
var track := ""
var _last := {}
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Musik", "Effekte", "Umgebung"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	var lim := AudioEffectHardLimiter.new(); lim.ceiling_db = -1.0; AudioServer.add_bus_effect(0, lim)
	for i in 20: var a := AudioStreamPlayer.new(); a.bus = "Effekte"; add_child(a); pool.append(a)
	for i in 2: var a := AudioStreamPlayer.new(); a.bus = "Musik"; add_child(a); mus.append(a)
func stream(n: String) -> AudioStream: return load("res://audio/sfx/%s.ogg" % n)
func sfx(n: String, vol := 0.0, pitch := 0.06):
	var t := Time.get_ticks_msec()
	if t - _last.get(n, -999) < 40: return
	_last[n] = t; var a: AudioStreamPlayer = null
	for q in pool: if not q.playing: a = q; break
	if a == null: a = pool[0]; pool.push_back(pool.pop_front())
	a.stream = stream(n); a.volume_db = vol; a.pitch_scale = randf_range(1.0 - pitch, 1.0 + pitch); a.play()
func music(n: String, fade := 1.2):
	if n == track: return
	track = n; var o := mus[cur]; cur = 1 - cur; var a := mus[cur]; 
	if o.playing: var tw := create_tween().set_parallel(); tw.tween_property(o, "volume_db", -50.0, fade); tw.chain().tween_callback(o.stop)
	if n == "": return
	var s: AudioStreamOggVorbis = load("res://audio/music/%s.ogg" % n); s.loop = n != "victory_once"; a.stream = s; a.volume_db = -30.0; a.play(); create_tween().tween_property(a, "volume_db", -4.0, fade)
func ambient(parent: Node3D, n: String, pos: Vector3, dist := 18.0, vol := 0.0) -> AudioStreamPlayer3D:
	var a := AudioStreamPlayer3D.new(); var s: AudioStreamOggVorbis = stream(n); s.loop = true; a.stream = s; a.bus = "Umgebung"; a.max_distance = dist * 2.0; a.unit_size = dist * 0.45; a.volume_db = vol; a.position = pos; a.autoplay = true; a.panning_strength = 0.5; parent.add_child(a); return a
func set_vol(bus: String, v: float): var i := AudioServer.get_bus_index(bus); AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001))); AudioServer.set_bus_mute(i, v < 0.01)
