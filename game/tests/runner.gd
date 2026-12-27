extends Node
## Headless/visual checks. args after "--":  --test story <ending> | --test shots <list> | --test chapter <n>
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); await get_tree().process_frame; await call(a[1], a.slice(2)); get_tree().quit(0 if Chapter.fails.is_empty() else 1)
func story(a: Array) -> void:
	var M := get_parent(); G.bot = true; G.bot_ending = int(a[0]); Engine.max_fps = 0; Engine.time_scale = 5.0; var from := int(a[1]) if a.size() > 1 else 1; var one := a.size() > 2; Engine.physics_ticks_per_second = 300; Engine.max_physics_steps_per_frame = 40; G.new_game(); G.save.ev = []; var t0 := Time.get_ticks_msec()
	if from == 6: G.save.ev = range(1, 15)
	M.start(from, 0); var last := ""; var t1 := t0
	while not G.has_meta("ended"):
		await get_tree().create_timer(.05).timeout; var s := "ch%d s%d %s" % [G.save.chapter, G.save.step, G.save.flags.keys()]
		if s != last: print("[%6.1fs] %s  ev=%d %s" % [(Time.get_ticks_msec() - t0) / 1000.0, s, G.save.ev.size(), ""]); last = s; t1 = Time.get_ticks_msec()
		if one and not s.begins_with("ch1 s0") and G.save.step == 0 and G.save.chapter == from + 1: print("CHAPTER %d OK in %.1fs ev=%s" % [from, (Time.get_ticks_msec() - t0) / 1000.0, G.save.ev]); return
		if Time.get_ticks_msec() - t1 > 14000: print("STUCK at ", s, " cats ", get_tree().get_root().find_children("*", "Cat", true, false).map(func(c): return [c.global_position, c.pi, c.pts.size(), c.speed]), " path ", [G.player.bot_i, G.player.bot_path.slice(G.player.bot_i, G.player.bot_i + 3), G.player.velocity],  " obj=", UI.obj_key, " pos=", G.player.global_position if G.player else null); Chapter.fails.append("stuck " + s); break
	print("RESULT ending=%s expected=%d evidence=%d fails=%d %s" % [G.get_meta("ended", -1), G.bot_ending, G.save.ev.size(), Chapter.fails.size(), Chapter.fails]); if G.get_meta("ended", -1) != G.bot_ending: Chapter.fails.append("ending")
func paths(_a: Array) -> void:
	## every mark the player must stand at has to be reachable from the start mark on the nav grid
	for n in ["hara_day", "house", "dream", "hub", "school", "cafe", "souk", "forge", "square"]:
		var L: Level = get_parent().set_level(n); var s := "start" if L.B.marks.has("start") else "wake"; var bad := []; var o := L.pos(s)
		for m in L.B.marks:
			var q := L.path(o, L.pos(m)); var e := Vector3(1e3, 0, 0) if q.is_empty() else q[-1]; var d := Vector2(e.x - L.pos(m).x, e.z - L.pos(m).z).length()
			if d > 1.6: bad.append("%s(%.1f)" % [m, d])
		print(n, " cells=", L.B.nav.count(1), " step=", L.B.nav_step, " size=", L.B.nav_w, "x", L.B.nav_h, " from ", o, " unreachable: ", bad)
func navmap(a: Array) -> void:
	var L: Level = get_parent().set_level(a[0])
	var g := []
	for z in L.B.nav_h: g.append("".join(range(L.B.nav_w).map(func(x): return "." if L.B.nav[z * L.B.nav_w + x] else ("+" if L.B.probes[z * L.B.nav_w + x].a > 0 else " "))))
	var used := {}
	for m in L.B.marks: var i := L.near_nav(L.pos(m)); var z := i / L.B.nav_w; g[z][i % L.B.nav_w] = m[0].to_upper()
	print("\n".join(g))
