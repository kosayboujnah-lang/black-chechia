extends Node
## Headless/visual checks. args after "--":  --test story <ending> | --test shots <list> | --test chapter <n>
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); await get_tree().process_frame; await call(a[1], a.slice(2)); get_tree().quit(0 if Chapter.fails.is_empty() else 1)
var at := Vector3.ZERO
func story(a: Array) -> void:
	var M := get_parent(); G.bot = true; G.quick = true; G.bot_ending = int(a[0]); Engine.max_fps = 0; Engine.time_scale = 5.0; var from := int(a[1]) if a.size() > 1 else 1; var one := a.size() > 2; Engine.physics_ticks_per_second = 300; Engine.max_physics_steps_per_frame = 40; G.new_game(); G.save.ev = []; var t0 := Time.get_ticks_msec()
	if from == 6: G.save.ev = range(1, 15)
	M.start(from, 0); var last := ""; var t1 := t0
	while not G.has_meta("ended"):
		await get_tree().create_timer(.05).timeout; var s := "ch%d s%d %s" % [G.save.chapter, G.save.step, G.save.flags.keys()]
		if s != last: print("[%6.1fs] %s  ev=%d %s" % [(Time.get_ticks_msec() - t0) / 1000.0, s, G.save.ev.size(), ""]); last = s; t1 = Time.get_ticks_msec()
		if one and not s.begins_with("ch1 s0") and G.save.step == 0 and G.save.chapter == from + 1: print("CHAPTER %d OK in %.1fs ev=%s" % [from, (Time.get_ticks_msec() - t0) / 1000.0, G.save.ev]); return
		if G.player and G.player.global_position.distance_to(at) > 3.0: at = G.player.global_position; t1 = Time.get_ticks_msec() # still travelling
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
## film <chapter> <step> <seconds between stills> [ending]: plays with the interface, saves numbered stills to docs/film
func film(a: Array) -> void:
	var M := get_parent(); G.bot = true; G.film = true; G.set.quality = 1; G.bot_ending = int(a[3]) if a.size() > 3 else 3; G.new_game(); if a[0] == "6": G.save.ev = range(1, 15)
	G.save.chapter = int(a[0]); if a.size() > 4: G.set_meta("skip_escape", true)
	G.flag("ending", G.bot_ending) if a[0] + a[1] == "64" else null; G.apply(); Engine.max_fps = 0; M.start(int(a[0]), int(a[1])); var n := 0; var t0 := Time.get_ticks_msec(); var dir := ProjectSettings.globalize_path("res://").path_join("../docs/film/")
	while Time.get_ticks_msec() - t0 < 55000 and G.save.chapter == int(a[0]) and not G.has_meta("ended"):
		await get_tree().create_timer(float(a[2]), true, false, true).timeout; get_viewport().get_texture().get_image().save_jpg(dir + "%s%s_%03d.jpg" % [a[0], a[1], n], .8); print("%03d s%d %s" % [n, G.save.step, UI.l_sub.text if UI.sub_box.visible else ""]); n += 1
## renders stills: each entry is "level mood mark[:yaw°:pitch°[:back]] [actors kind@mark,...]"
func shots(a: Array) -> void:
	G.set.quality = 1; G.apply(); UI.fader.color.a = 0; var M := get_parent(); var n := 0
	for line in FileAccess.get_file_as_string("res://tests/shots.txt").split("\n"):
		var f := line.strip_edges().split(" ", false); if f.size() < 4 or f[0] == "#" or (a.size() and not f[0] in a and not f[1] in a): continue
		var L: Level = M.set_level(f[1]); L.mood(Moods.M[f[2]]); var p := f[3].split(":"); var x := L.at(p[0]); var pl := Player.new(); M.add_child(pl); pl.place(x); pl.active = false; pl.cam.current = true
		await get_tree().physics_frame; await get_tree().physics_frame
		if p.size() > 1 and p[1].begins_with("auto"): # look down the longest free line
			var bl := 0.0; var by := 0.0; var used := []
			for rank in (2 if p[1] == "auto2" else 1):
				bl = 0
				for i in 48:
					var y := TAU * i / 48; if used.any(func(u): return absf(angle_difference(u, y)) < 1.2): continue
					var o := pl.global_position + Vector3.UP * 1.5; var hit := pl.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + Vector3(-sin(y), 0, -cos(y)) * 40, 1)); var l: float = 40.0 if hit.is_empty() else o.distance_to(hit.position)
					if l > bl: bl = l; by = y
				used.append(by)
			pl.yaw = by
		elif p.size() > 1: pl.yaw += deg_to_rad(float(p[1]))
		if p.size() > 2: pl.pitch = deg_to_rad(float(p[2]))
		if p.size() > 3: pl.global_position -= pl.facing() * float(p[3])
		for k in range(4, f.size()):
			var q := f[k].split("@"); var w := q[1].split("+"); var at := L.at(w[0]) if w[0] != "front" else Transform3D(Basis(Vector3.UP, pl.yaw), pl.global_position + pl.facing() * float(w[1])); if w[0] == "front" and w.size() > 2: at.origin += at.basis.x * float(w[2])
			if q[0] == "cat": Cat.make(L, at)
			else: var h := Human.make(L, q[0], at); h.watch = pl.cam; h.smile = .4; if w.size() > 3: h.pose = w[3]
		pl.set_physics_process(false); pl._cam(0); UI.hud.visible = false
		for i in 14: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://").path_join("../docs/shots/%s.jpg" % f[0]), .85); var R := RenderingServer; print("%s draws=%d prims=%d" % [f[0], R.get_rendering_info(R.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), R.get_rendering_info(R.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)]); pl.free()
## renders the app icon from the game's own hat model
func icon(_a: Array) -> void:
	var M := get_parent(); var L: Level = M.set_level("hub"); for c in L.get_children(): if c is MeshInstance3D or c is Label3D: c.visible = false
	UI.vig.visible = false; UI.fader.color.a = 0; L.env.fog_enabled = false; L.env.background_color = Color(.09, .045, .035); var cam := Camera3D.new(); M.add_child(cam); cam.fov = 30; cam.position = Vector3(5, 101.17, 5.95); cam.current = true; cam.look_at(Vector3(5, 101.07, 5))
	var h := L.prop(func(P): P.chechia(Color(.05, .045, .055), 1.55), Transform3D(Basis.from_euler(Vector3(.05, .4, .06)), Vector3(5, 101, 5))); h.material_override.set_shader_parameter("boost", 1.6); h.material_override.set_shader_parameter("probe", Vector3(.8, .62, .5))
	var s := Sprite3D.new(); s.texture = load("res://assets/soft.png"); s.modulate = Color(1, .5, .18, .8); s.pixel_size = .62 / s.texture.get_width() * 1.2; s.position = Vector3(5, 101.08, 4.6); s.shaded = false; M.add_child(s)
	for i in 12: await get_tree().process_frame
	var im := get_viewport().get_texture().get_image(); var d := ProjectSettings.globalize_path("res://assets/"); im.resize(512, 512, Image.INTERPOLATE_LANCZOS); im.save_png(d + "icon.png")
## character sheet: faces and full bodies under neutral light -> docs/shots/cast_*.jpg
func cast(a: Array) -> void:
	var M := get_parent(); var L: Level = M.set_level("hub"); for c in L.get_children(): if c is MeshInstance3D or c is Label3D or c is Door: c.visible = false
	G.set.quality = 2; G.apply(); UI.vig.visible = false; UI.fader.color.a = 0; UI.hud.visible = false; L.env.fog_enabled = false; L.env.background_color = Color(.2, .19, .2); var cam := Camera3D.new(); M.add_child(cam); cam.current = true; var K := ["man", "hadi", "faraj", "zohra", "roua", "boy", "p1", "p2", "p3", "p4"]
	var hs := []
	for i in K.size():
		var h := Human.make(L, K[i], Transform3D(Basis.IDENTITY, Vector3(i * 1.0, 100, 0))); h._uni("probe", Vector3(.62, .56, .5)); h.probe_t = 1e9; h.t = 3.0; hs.append(h)
	var out := ProjectSettings.globalize_path("res://").path_join("../docs/shots/")
	cam.fov = 24; cam.position = Vector3(4.5, 101.0, 13.2); cam.look_at(Vector3(4.5, 100.9, 0))
	for i in 8: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_jpg(out + "cast_body.jpg", .92)
	var near := OS.get_environment("NEAR") != ""
	for h in hs: h.rotation.y = .3 if near else .45
	for i in 4: await get_tree().process_frame
	for i in K.size():
		if a.size() and not K[i] in a: continue
		for h in hs: h.visible = h == hs[i]
		cam.fov = 11.5 if near else 22.0; var y: float = hs[i].head.global_position.y; cam.position = Vector3(i, y + .02, 1.45); cam.look_at(Vector3(i, y - (.008 if near else .06), 0))
		for f in 3: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_jpg(out + "cast_%s.jpg" % K[i], .92)
## the same people walking (3 phases), sitting, crouching, talking -> docs/shots/anim.jpg
func anim(_a: Array) -> void:
	var M := get_parent(); var L: Level = M.set_level("hub"); for c in L.get_children(): if c is MeshInstance3D or c is Label3D or c is Door: c.visible = false
	G.set.quality = 2; G.apply(); UI.vig.visible = false; UI.fader.color.a = 0; UI.hud.visible = false; L.env.fog_enabled = false; L.env.background_color = Color(.2, .19, .2); var cam := Camera3D.new(); M.add_child(cam); cam.current = true; var hs := []
	var K := [["p2", "w", 0.0], ["p2", "w", 1.6], ["zohra", "w", 1.6], ["p1", "w", 1.6], ["man", "w", 1.6], ["hadi", "sit", 0], ["p1", "sit", 0], ["boy", "crouch", 0], ["faraj", "talk", 0]]
	for i in K.size():
		var h := Human.make(L, K[i][0], Transform3D(Basis(Vector3.UP, .9), Vector3(i * 1.1, 100, 0))); h._uni("probe", Vector3(.62, .56, .5)); h.set_process(false); hs.append(h)
		if K[i][1] == "w": h.speed = 1.3; h.phase = K[i][2]
		elif K[i][1] == "talk": h.talking = 1.0; h.t = 3.3
		else: h.pose = K[i][1]
		h._pose(0)
	cam.fov = 20; cam.position = Vector3(4.4, 101.2, 15.5); cam.look_at(Vector3(4.4, 100.9, 0))
	for i in 8: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://").path_join("../docs/shots/anim.jpg"), .92)
## frame time while turning on the spot in busy places, per quality preset
func perf(a: Array) -> void:
	var M := get_parent(); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); UI.fader.color.a = 0
	for q in ([int(a[0])] if a.size() else [0, 1, 2]):
		G.set.quality = q; G.apply(); Engine.max_fps = 0
		for s in [["hara_day", "dusk", "w4"], ["hara_day", "dusk", "w5"], ["house", "home", "hall"], ["souk", "memory", "man"], ["square", "square", "man"]]:
			var t9 := Time.get_ticks_msec(); var L: Level = M.set_level(s[0]); L.mood(Moods.M[s[1]]); var t8 := Time.get_ticks_msec() - t9; var cam := Camera3D.new(); L.add_child(cam); cam.current = true; cam.fov = 70; var o: Vector3 = (L.at(s[2]) if s[2] != "" else L.at(L.B.marks.keys()[0])).origin; cam.position = o + Vector3(0, 1.62, 0)
			if s[0] == "hara_day": for i in 6: var h := Human.make(L, ["faraj", "zohra", "hadi", "p1", "p2", "p3"][i], Transform3D(Basis.IDENTITY, o + Vector3(cos(i) * 1.2, 0, sin(i) * 1.2)))
			var t7 := Time.get_ticks_msec() - t9; for i in 20: await get_tree().process_frame
			print("LOAD %s level %d ms, people %d ms, first frames %d ms" % [s[0], t8, t7 - t8, Time.get_ticks_msec() - t9 - t7])
			var t0 := Time.get_ticks_usec(); var worst := 0; var prev := t0; var n := 0; var dc := 0; var pr := 0
			while Time.get_ticks_usec() - t0 < 1500000: cam.rotation.y += .03; await get_tree().process_frame; var u := Time.get_ticks_usec(); worst = maxi(worst, u - prev); prev = u; n += 1; dc = maxi(dc, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); pr = maxi(pr, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			print("PERF q%d %-9s %-4s %5.0f fps  worst %4.1f ms  draws %d  prims %d" % [q, s[0], s[2], n / 1.5, worst / 1000.0, dc, pr])
## interface pages -> docs/shots/ui_<suffix>_*.jpg   args: suffix [touch]
func ui(a: Array) -> void:
	var M := get_parent(); G.touch = a.size() > 1; UI._refresh(); var out := ProjectSettings.globalize_path("res://").path_join("../docs/shots/ui_%s_" % a[0])
	M.menu(true); await get_tree().create_timer(4.2).timeout; await _snap(out + "menu")
	await get_tree().create_timer(4.6).timeout; await _snap(out + "menu2"); UI.modal_node.visible = false; UI.vig.visible = false; await _snap(out + "art"); UI.modal_node.visible = true; UI.vig.visible = true; if a.size() > 2: G.set.lang = int(a[2]); UI._refresh(); M.menu(true); await get_tree().create_timer(4.2).timeout; await _snap(out + "menu3"); return
	for n in [1, 2, 3, 4, 5, 6]: UI.card(n); await get_tree().create_timer(1.6).timeout; await _snap(out + "card%d" % n); await get_tree().create_timer(2.4).timeout
	UI.look_page(G.t("lk_go"), func(): pass); await _snap(out + "look"); UI.close_modal(); var keep = G.set.look; G.set.look = {skin = 3, hair = 3, hairc = 1, beard = 3, head = 3, outfit = 1, top = 3, pants = 1}; UI.look_page("x", func(): pass); await _snap(out + "look2"); UI.close_modal(); G.set.look = keep
	UI.chapters(M); await _snap(out + "chapters"); UI.close_modal(); UI.settings(func(): pass); await _snap(out + "settings"); UI.close_modal()
	M.start(1, 0); await get_tree().create_timer(9.0).timeout; await _snap(out + "play"); G.player.place(G.level.at("w4")); G.player.pitch = -1.25; await _snap(out + "body"); G.player.pitch = 0; UI.pause(M); await _snap(out + "pause")
func _snap(p: String) -> void: await get_tree().create_timer(.7, true, false, true).timeout; get_viewport().get_texture().get_image().save_jpg(p + ".jpg", .9)
## the family photographs, posed with the real cast -> docs/photos/raw_N.png (tools/photos.sh ages them)
func photos(_a: Array) -> void:
	var M := get_parent(); var L: Level = M.set_level("hub"); for c in L.get_children(): if c is MeshInstance3D or c is Label3D or c is Door: c.visible = false
	G.set.quality = 2; G.apply(); UI.vig.visible = false; UI.fader.color.a = 0; UI.hud.visible = false; L.env.fog_enabled = false; L.env.background_color = Color(.36, .33, .3); var cam := Camera3D.new(); M.add_child(cam); cam.current = true
	var S := [[["p3", 0, 0, .1, "hold"]], [["boy", 0, 0, 0, ""]], [["man_red", -.22, 0, .1, ""], ["boy", .3, .12, -.1, ""]], [["p2", -.27, 0, .1, ""], ["zohra", .27, .05, .9, ""]], [["hadi", -1.0, 0, .1, ""], ["p1", -.5, .1, 0, ""], ["man_red", 0, 0, 0, ""], ["p4", .5, .1, 0, ""], ["faraj", 1.0, 0, -.1, ""]]]
	var C := [[1.25, 2.6, 26.0], [.82, 2.4, 26.0], [.95, 3.6, 30.0], [1.2, 3.0, 27.0], [1.05, 4.6, 24.0]]
	for i in S.size():
		var ns := []
		for q in S[i]:
			var h := Human.make(L, q[0], Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[1], 100, q[2]))); h.smile = .8 if i != 3 else 0.0; h.set_process(false); h._uni("probe", Vector3(.5, .5, .5)); ns.append(h); h.blink = 3; h.t = 0; h.blob.visible = false
			if q[4] == "hold":
				for s in 2: h.arm[s].rotation = Vector3(-.55, 0, .18 if s == 0 else -.18); h.fore[s].rotation = Vector3(-1.25, 0, .55 if s == 0 else -.55)
				for b in h.rig.size(): h.skel.set_bone_pose(b, h.rig[b].transform)
				var m := L.prop(func(Q): Q.mat(Props.CLOTH, Color(1.5, 1.45, 1.35), .3); Q.ball(Vector3(0, 0, 0), Vector3(.2, .1, .1), 14, 10); Q.mat(Props.PLAIN, Color(.95, .68, .52), 0); Q.ball(Vector3(.13, .04, .05), Vector3(.06, .06, .055), 12, 9), Transform3D(Basis.IDENTITY, Vector3(0, 101.12, .26))); m.material_override.set_shader_parameter("probe", Vector3(.6, .6, .6)); ns.append(m)
			else: h._pose(0)
		if i == 1: var m := L.prop(func(Q): Q.mat(Props.WOOD, Color(.6, .35, .2), .5); Q.box(Vector3.ZERO, Vector3(.24, .2, .09)), Transform3D(Basis(Vector3.UP, .2), Vector3(-.24, 100.3, .06))); m.material_override.set_shader_parameter("probe", Vector3(.6, .6, .6)); ns.append(m)
		cam.fov = C[i][2]; cam.position = Vector3(0, 100 + C[i][0], C[i][1]); cam.look_at(Vector3(0, 100 + C[i][0] - .02, 0))
		for f in 5: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://").path_join("../docs/film/raw_%d.png" % i)); for x in ns: x.queue_free()
## faces of the player's look -> docs/shots/me.jpg
func me(_a: Array) -> void:
	var M := get_parent(); var L: Level = M.set_level("hub"); for c in L.get_children(): if c is MeshInstance3D or c is Label3D or c is Door: c.visible = false
	G.set.quality = 2; G.apply(); UI.vig.visible = false; UI.fader.color.a = 0; UI.hud.visible = false; L.env.fog_enabled = false; L.env.background_color = Color(.2, .19, .2); var cam := Camera3D.new(); M.add_child(cam); cam.current = true
	var D := [{}, {skin = 0, hair = 2, hairc = 3, beard = 0, top = 2}, {skin = 2, hair = 0, beard = 3, outfit = 2, top = 0, head = 2}, {skin = 3, hair = 3, hairc = 1, beard = 2, top = 5}, {skin = 4, hair = 1, beard = 1, top = 3, outfit = 1, head = 1}, {skin = 1, hair = 2, hairc = 4, beard = 3, top = 6, head = 2}]
	for i in D.size(): var h := Human.make(L, "me", Transform3D(Basis(Vector3.UP, .4), Vector3(i % 3 * .62, 100 - (i / 3) * .62, 0))); h.set_process(false); h.dress(D[i]); h._uni("probe", Vector3(.62, .56, .5)); if i > 2: h.position.z = .0
	for i in 3: pass
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 1.24; cam.position = Vector3(.62, 101.22, 3); cam.near = 1.0; cam.far = 6.0
	for i in 8: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://").path_join("../docs/shots/me.jpg"), .92)
## real mouse clicks: menu -> new game -> change the look -> start; the choice must reach the player's body and the settings file
func clicks(_a: Array) -> void:
	var M := get_parent(); G.save.started = false; var old = G.set.look.duplicate(); M.menu(true); await get_tree().create_timer(3.0).timeout
	await _click(G.t("new")); await _click(G.t("lk_hair_n").split(",")[3]); await _snap(ProjectSettings.globalize_path("res://").path_join("../docs/shots/ui_pc_near")); await _click(G.t("lk_outfit_n").split(",")[2]); await _click(G.t("lk_head_n").split(",")[3])
	await _click(G.t("lk_go")); await get_tree().create_timer(5.0).timeout; var b: Human = G.player.body if G.player else null
	print("CLICKS look=", G.set.look, " chapter=", G.save.chapter, " body=", b.body.mesh.resource_path if b else "none", " ", "OK" if b and b.body.mesh.resource_path.contains("vest") and G.set.look.hair == 3 and G.set.look.head == 3 else "FAIL"); G.set.look = old; G.save_settings()
func _click(t: String) -> void:
	for b in UI.find_children("*", "Button", true, false):
		if b.text == t and b.is_visible_in_tree():
			var p: Vector2 = b.get_global_transform_with_canvas() * (b.size / 2); p = get_viewport().get_screen_transform() * p
			for d in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = d; e.position = p; e.global_position = p; Input.parse_input_event(e); await get_tree().process_frame; await get_tree().process_frame
			await get_tree().create_timer(.4).timeout; return
	print("NO BUTTON ", t)
## teaser video from the real game: godot --write-movie out.avi --fixed-fps 30 -- --test trailer (tools/trailer.sh)
func trailer(_a: Array) -> void:
	var M := get_parent(); G.set.quality = 2; G.apply(); Engine.max_fps = 0; UI.hud.visible = false; var card := UI._label("", 40, UI.CREAM); card.set_anchors_preset(Control.PRESET_FULL_RECT); card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; card.add_theme_font_override("font", UI.f_t); UI.root.add_child(card)
	Snd.music("menu", -6, .5); Snd.amb("wind", -22)
	for line in FileAccess.get_file_as_string("res://tests/trailer.txt").split("\n"):
		var f := line.strip_edges().split(" ", false); if f.size() < 5 or f[0].begins_with("#"): continue
		var T := float(f[0]); var t := 0.0
		if f[1] == "-":
			UI.fader.color.a = 1; card.text = " ".join(f.slice(6)); card.visible = true
			while t < T: card.modulate.a = clampf(minf(t, T - t) * 2.2, 0, 1); await get_tree().process_frame; t += get_process_delta_time()
			card.visible = false; continue
		UI.fader.color.a = 1; var L: Level = M.set_level(f[1]); L.mood(Moods.M[f[2]]); var p := f[3].split(":"); var x := L.at(p[0]); var pl := Player.new(); M.add_child(pl); pl.place(x); pl.active = false; pl.cam.current = true; pl.set_physics_process(false); pl.set_process(false)
		if is_instance_valid(pl.body): pl.body.visible = false
		await get_tree().physics_frame; await get_tree().physics_frame
		if p[1].begins_with("auto"):
			var used := []; var by := 0.0
			for rank in (2 if p[1] == "auto2" else 1):
				var bl := 0.0
				for i in 48:
					var y := TAU * i / 48; if used.any(func(u): return absf(angle_difference(u, y)) < 1.2): continue
					var o := pl.global_position + Vector3.UP * 1.5; var hit := pl.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + Vector3(-sin(y), 0, -cos(y)) * 40, 1)); var l: float = 40.0 if hit.is_empty() else o.distance_to(hit.position)
					if l > bl: bl = l; by = y
				used.append(by)
			pl.yaw = by
		else: pl.yaw += deg_to_rad(float(p[1]))
		var fw := pl.facing()
		for k in range(7, f.size()):
			var q := f[k].split("@"); var w := q[1].split("+"); var at := Transform3D(Basis(Vector3.UP, pl.yaw), pl.global_position + fw * float(w[1])); if w.size() > 2: at.origin += at.basis.x * float(w[2])
			var h := Human.make(L, q[0], at); h.watch = pl.cam
		for i in 6: pl._cam(0); await get_tree().process_frame
		while t < T: UI.fader.color.a = 1 - clampf(minf(t, T - t) * 2.2, 0, 1); var d := get_process_delta_time(); pl.global_position += fw * float(f[4]) * d; pl.yaw += deg_to_rad(float(f[5])) * d; pl._cam(0); await get_tree().process_frame; t += d
		UI.fader.color.a = 1; pl.queue_free()
	Snd.play("knock_hard", 2); card.add_theme_font_size_override("font_size", 110); card.text = "الشاشية السوداء"; card.visible = true; var e := 0.0
	while e < 4.5: card.modulate.a = clampf(minf(e * 1.2, (4.5 - e) * 1.5), 0, 1); await get_tree().process_frame; e += get_process_delta_time()
