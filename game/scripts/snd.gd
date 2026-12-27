extends Node
## One-shots, 3D emitters, loops and crossfaded music.
var cache := {}; var mus: AudioStreamPlayer; var mus_name := ""; var loops := {}; var pool: Array[AudioStreamPlayer3D] = []; var pi := 0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
func stream(n: String, lp := false) -> AudioStream:
	if cache.has(n): return cache[n]
	var p := "res://audio/%s.ogg" % n
	if not ResourceLoader.exists(p):
		var a := []
		for i in 4:
			if ResourceLoader.exists("res://audio/%s_%d.ogg" % [n, i]): a.append("%s_%d" % [n, i])
		if a.is_empty(): push_warning("no sound " + n); return null
		return stream(a.pick_random())
	var s: AudioStreamOggVorbis = load(p); s.loop = lp or n.ends_with("_loop") or n.begins_with("music/"); cache[n] = s; return s
func play(n: String, db := 0.0, pitch := 1.0) -> void:
	if G.quick: stream("sfx/" + n); return
	var p := AudioStreamPlayer.new(); p.stream = stream("sfx/" + n); p.volume_db = db; p.pitch_scale = pitch; p.bus = "Sfx"; add_child(p); p.play(); p.finished.connect(p.queue_free)
func at(n: String, pos: Vector3, db := 0.0, pitch := 1.0, dist := 22.0) -> void:
	if G.quick or not is_instance_valid(G.level): return
	if pool.is_empty() or not is_instance_valid(pool[0]):
		pool.clear()
		for i in 12: var q := AudioStreamPlayer3D.new(); q.bus = "Sfx"; q.unit_size = 4.0; q.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE; G.level.add_child(q); pool.append(q)
	var p := pool[pi]; pi = (pi + 1) % pool.size(); p.stream = stream("sfx/" + n); p.global_position = pos; p.volume_db = db; p.pitch_scale = pitch; p.max_distance = dist; p.play()
func loop3d(n: String, pos: Vector3, db := 0.0, dist := 14.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new(); p.stream = stream("sfx/" + n + "_loop"); p.volume_db = db; p.max_distance = dist; p.unit_size = 2.5; p.bus = "Sfx"; G.level.add_child(p); p.global_position = pos
	if not G.quick: p.play()
	return p
func amb(n: String, db := -8.0, fade := 2.0) -> void:
	if loops.has(n): create_tween().tween_property(loops[n], "volume_db", db, fade); return
	var p := AudioStreamPlayer.new(); p.stream = stream("sfx/" + n + "_loop"); p.volume_db = -50; p.bus = "Sfx"; add_child(p); loops[n] = p
	if not G.quick: p.play()
	create_tween().tween_property(p, "volume_db", db, fade)
func amb_stop(n := "", fade := 1.5) -> void:
	for k in loops.keys():
		if n == "" or n == k:
			var p: AudioStreamPlayer = loops[k]; loops.erase(k); var t := create_tween(); t.tween_property(p, "volume_db", -60.0, fade); t.tween_callback(p.queue_free)
func music(n: String, db := -10.0, fade := 3.0) -> void:
	if n == mus_name: return
	mus_name = n
	if mus: var o := mus; var t := create_tween(); t.tween_property(o, "volume_db", -60.0, fade); t.tween_callback(o.queue_free); mus = null
	if n == "": return
	mus = AudioStreamPlayer.new(); mus.stream = stream("music/" + n); mus.bus = "Music"; mus.volume_db = -45; add_child(mus)
	if not G.quick: mus.play()
	create_tween().tween_property(mus, "volume_db", db, fade).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
