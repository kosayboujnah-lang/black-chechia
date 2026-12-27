extends Chapter
## الفيقان
var right := 0; var hatp: Prop; var tvs: MeshInstance3D
func setup(step: int) -> void:
	count = 5
	if step == 0: _house("morning", "wake")
func _house(mood: String, mark: String) -> void:
	level("house", mood); player(mark); L.doors.d6.locked = true
func s0() -> void:
	Snd.music("", 0, 1); Snd.amb("room", -24); Snd.amb("city", -24); L.things.hall_clock.show_time(8 * 60 + 10); L.things.hall_clock.rate = -20; L.things.bed_clock.show_time(200); embers("kanoun")
	P.tilt = .4; create_tween().tween_property(P, "tilt", 0.0, 2.5); UI.fade(0, 3); await wait(1.5); await say("601"); obj("o_w1"); await say("602"); var n := [0]; var bz := [false]; var tk := func(l: String): if bz[0]: return
	else: bz[0] = true; n[0] += 1; await say(l); bz[0] = false
	L.prop(func(Q): for s in [-1, 1]: Q.mat(Props.PLAIN, Props.CREAM, 0); Q.lathe(Vector3(s * .28, 0, 0), [[.06, 0], [.12, .015], [.125, .022]], 14); Q.at(Vector3(s * .28, .02, .16), 0, Q.tea_glass), L.at("eat"))
	var a := act(L.things.hall_clock.global_position + L.things.hall_clock.global_basis.z * .1, "p_look", tk.bind("603"), "", 2.6); a.one_shot = true; var b := act("tv", "p_light", tk.bind("604"), "", 2.4); b.one_shot = true; var c := act("eat", "p_look", tk.bind("605")); c.one_shot = true
	b.cb = func(): _tv(); tk.call("604")
	if G.bot: for i in [a, b, c]: await bot_use(i); await until(func(): return not bz[0])
	await until(func(): return n[0] >= 3 and not bz[0] or not alive); if is_instance_valid(tvs): tvs.visible = false
	L.mood(Moods.M.home); L.gain_all(.55); Snd.amb_stop("city", .2); scare(-12); P.shake = .3; await wait(1.4); await say("606")
func _tv() -> void:
	Snd.play("switch"); tvs = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.58, .42); tvs.mesh = q; tvs.transform = L.at("tv").translated_local(Vector3(0, 0, .004)); var m := ShaderMaterial.new(); m.shader = load("res://assets/tv.gdshader"); m.set_shader_parameter("noise", .35); tvs.material_override = m; L.add_child(tvs)
func s1() -> void:
	if not is_instance_valid(L): _house("home", "hall"); L.gain_all(.55); UI.fade(0, 1)
	L.things.hall_clock.rate = 0; L.things.hall_clock.show_time(200); Snd.amb("heart", -14); smoke(L.pos("hall") + Vector3(0, 2, 0), 14, 1.6, Color(.3, .28, .27, .16)); var D: Door = L.doors.d6; var run := [true]; _knocks(D, run); obj("o_w2"); await say("607")
	if G.bot: await bot_walk(L.pos("front_in"), .8)
	await use(D.global_position + Vector3(0, 1.1, -.1), "p_open", "", "", 2.4); run[0] = false; Snd.play("lock"); D.locked = false; await wait(.4); D.toggle(true)
	var x := L.at("doorstep"); hatp = L.prop(func(Q): Q.chechia(), Transform3D(Basis.IDENTITY, x.origin + Vector3(0, .01, 0))); var pp := L.prop(func(Q): Q.paper(Vector3.ZERO, .3, .26), Transform3D(Basis.IDENTITY, L.at("mat").origin + Vector3(.35, .015, 0))); var e := act(pp.global_position + Vector3(0, .05, 0), "p_read", func(): UI.evidence(15); pp.visible = false); e.one_shot = true; bot_ev_i = e
	await wait(.9); if G.bot: await bot_ev(e)
	await use(hatp, "p_take", "", G.t("i_chechia")); hatp.queue_free(); G.item("chechia"); Snd.play("cloth"); await say("608"); freeze(); await wait(.4); await UI.fade(1, 1.6)
var bot_ev_i: Interact
func _knocks(D: Door, run: Array) -> void:
	while run[0] and alive and is_instance_valid(D): Snd.at("knock_hard", D.global_position + Vector3(0, 1.2, .4), 6, 1, 45); await get_tree().create_timer(3.2, false).timeout
func s2() -> void:
	level("hara_night", "smoke"); player("home_door"); G.item("chechia"); Snd.music("fire", -12); Snd.amb("heart", -18); Snd.amb("wind", -18); UI.haze.color = Color(.3, .16, .08, .12); P.torch.visible = true; UI.fade(0, 2); var S := L.at("shop17"); var fr := S.translated_local(Vector3(0, 0, -.6)).origin; omni(fr + Vector3(0, 1.4, 0), Color(1, .42, .1), 3.0, 11)
	for m in ["w5", "w8", "w3", "w14", "w10", "w2"]: smoke(L.pos(m) + Vector3(0, .8, 0), 12, 1.5, Color(.25, .15, .1, .2))
	_trail(S.origin); Snd.loop3d("fire", fr, 0, 30); P.slow = .85; think("609"); await near(S.origin, 3.0, "o_w3"); await use(fr + Vector3(0, 1.2, 0), "p_enter", "", "", 2.6); freeze(); Snd.play("door_open"); await UI.fade(1, 1.0)
func _trail(goal: Vector3) -> void: ## glowing embers drift along the way to the shop
	var pth := L.path(P.global_position, goal); for i in range(4, pth.size(), 9): var e := L.prop(func(Q): Q.mat(Props.PLAIN, Color(1, .4, .1), 0, 1.0); for k in 5: Q.ball(Vector3(sin(k * 2.4) * .16, .02, cos(k * 2.4) * .16), Vector3(.022, .016, .022), 5, 4), Transform3D(Basis.IDENTITY, pth[i])); e.glow(1.0)
func s3() -> void:
	level("forge", "fire"); player("start"); L.doors.exit.locked = true; P.slow = 1.0; Snd.music("fire", -9); Snd.amb("heart", -20); UI.haze.color = Color(.35, .16, .06, .14); for i in 6: flame("fire%d" % i, 1.2); Snd.loop3d("fire", L.pos("fire%d" % i), -9)
	smoke(L.pos("mid") + Vector3(0, 2.8, 0), 16, 1.6, Color(.1, .08, .07, .3)); var man := Human.make(L, "man", L.at("man")); man.watch = P.cam; man.hatmesh.visible = false; var kid := Human.make(L, "boy", L.at("child")); kid.pose = "crouch"; UI.fade(0, 2); _firelight(); await wait(1.2); await say("610", man); await use(man, "p_talk", "o_w4", G.t("n_M"), 2.8); freeze(man.global_position + Vector3.UP * 1.62); man.face(P.global_position)
	var bad := G.bot and G.bot_ending == 2; right = 0
	for q in [["611", "q1"], ["612", "q2"], ["613", "q3"], ["614", "q4"]]:
		if q[1] == "q2": P.look_at_point(kid.global_position + Vector3.UP * .7); await say(q[0], man); await wait(.5); P.look_at_point(man.global_position + Vector3.UP * 1.62)
		else: await say(q[0], man, 2.0 if q[1] == "q1" else 0.0)
		var o := [q[1] + "a", q[1] + "b", q[1] + "c"]; var ans: String = o[0]; o.shuffle(); var r := await UI.choose(o, o.find(q[1] + ("c" if bad else "a"))); if not alive: return
		if o[r] == ans: right += 1; G.flag(q[1], true); await say("615", man)
		else: G.flag(q[1], false); await say("616", man); P.shake = .3; Snd.play("collapse", -14)
	await say("617", man); var core: bool = G.flag("q1") and G.flag("q2") and G.flag("q4"); var opts := ["f1", "f2"]; if G.save.ev.size() >= G.EVIDENCE and right == 4: opts.append("f3")
	var pick := await UI.choose(opts, {1: 0, 2: 1, 3: 2}[G.bot_ending] if G.bot else 0); if not alive: return
	var e := 2
	if pick == 1: await say("620"); await say("621", man)
	else:
		G.item("chechia", false); Snd.play("cloth"); man.hatmesh.visible = true; await say("618"); if pick == 2: await say("619"); e = 3
		elif core: e = 1
		if e == 2: await say("616", man)
		else: man.smile = 1.0; await wait(1.2)
	if e == 3: for l in ["721", "722", "723"]: await say(l, man); await wait(.4)
	if e < 3 or true: P.shake = 1.0; Snd.play("collapse"); Snd.play("cough", -4)
	G.flag("ending", e); await UI.fade(1, 1.2); UI.haze.color.a = 0
func _firelight() -> void:
	var lv := L; var t := 0.0
	while alive and is_instance_valid(lv) and lv == L: await get_tree().process_frame; t += get_process_delta_time(); if is_instance_valid(lv): lv.gain("wk", 1.15 + (sin(t * 9) * .08 + sin(t * 5.3) * .1) * (.25 if G.set.flash else 1.0))
func s4() -> void:
	var e: int = int(G.flag("ending", null)) if G.flag("ending") else 2; await wait(1.0)
	if e == 2: await _mystery(); main.ending(2); return
	await _escape(); if not alive: return
	if e == 3: await _truth()
	main.ending(e)
func _wake() -> void: ## poisoned air: window, then door
	_house("home", "wake"); L.gain_all(.4); embers("kanoun"); Snd.music("", 0, .5); Snd.amb("heart", -6); L.things.bed_clock.show_time(200); L.casement(false, .01); for d in L.doors.values(): if d.id != "d6": d.toggle(true, .01)
	for m in ["wake", "hall", "sofa", "front_in"]: smoke(L.pos(m) * Vector3(1, 0, 1) + Vector3(0, 1.9, 0), 10, 1.3, Color(.4, .38, .36, .14))
	UI.haze.color = Color(.05, .04, .05, .45); P.slow = .55; P.can_run = false; UI.fade(0, 2.5); _sway()
func _sway() -> void:
	var p := P; var t := 0.0
	while alive and is_instance_valid(p) and UI.haze.color.a > .05: await get_tree().process_frame; if not is_instance_valid(p): return
	else: t += get_process_delta_time(); p.tilt = sin(t * .9) * .07 * (1.0 if G.set.shake else .2)
	if is_instance_valid(p): p.tilt = 0
func _air() -> void:
	await say("701"); await use("window", "p_open", "o_g1", "", 2.4); L.casement(true); Snd.play("door_open"); Snd.amb("wind", -12); create_tween().tween_property(UI.haze, "color:a", .2, 2.0); P.slow = .75; await say("702")
func _escape() -> void:
	if G.has_meta("skip_escape"): # film test only
		level("house", "home"); player("front_in"); UI.fade(0, .1)
	else: await _wake()
	var D: Door = L.doors.d6; var run := [true]; _knocks(D, run)
	if not G.has_meta("skip_escape"): await _air()
	await use(D.global_position + Vector3(0, 1.1, -.1), "p_open", "o_g2", "", 2.4); run[0] = false; var z := Human.make(L, "zohra", L.at("doorstep").translated_local(Vector3(0, 0, 0))); z.watch = P.cam; z.brow = 1.0; omni(z.global_position + (P.global_position - z.global_position) * .45 + Vector3(.3, 1.9, 0), Color(1, .72, .42), 1.6, 4.5); z.probe_t = 1e9; z._uni("probe", Vector3(.52, .40, .30)); z.face(P.global_position); D.locked = false; Snd.play("lock"); D.toggle(true); create_tween().tween_property(UI.haze, "color:a", 0.0, 2.5); Snd.amb_stop("heart"); Snd.music("end", -10); obj(""); freeze(z.global_position + Vector3.UP * 1.4); await wait(.8)
	await say("703", z); await say("704"); await say("705", z); await UI.fade(1, 2.0)
	if int(G.flag("ending")) == 1: _sunny("shop17"); await UI.fade(0, 2.5); await say("706"); await wait(1.0); var m := Human.make(L, "man_red", L.at("w5")); m.watch = P.cam; m.smile = .8; P.look_at_point(m.global_position + Vector3.UP * 1.5, 1.6); await wait(1.4); await say("707", m, 2.0); await wait(1.0)
func _sunny(mark: String) -> void:
	level("hara_day", "sunny"); player(mark); Snd.amb_stop(); Snd.amb("city", -14); Snd.music("end", -10); var S := L.at("shop17"); P.active = false; P.look_only = true; P.set_physics_process(false); var q := S.origin - S.basis.z * 1.75; P.global_position = Vector3(q.x, .05, q.z); P.look_at_point(S.origin + Vector3(0, 1.4, 0), .02)
	var bx := Transform3D(S.basis.rotated(Vector3.UP, PI) if S.basis.z.dot(q - S.origin) < 0 else S.basis, S.origin); L.prop(func(Q): Q.at(Vector3(0, .0, -.35), 0, func(): Q.table(1.0, .5, .8)); Q.at(Vector3(0, .82, -.35), .2, Q.chechia); Q.at(Vector3(-.3, .82, -.3), 0, Q.hat_block.bind(Props.RED)); Q.at(Vector3(.3, .82, -.3), 0, Q.hat_block.bind(Props.RED)), bx)
func _truth() -> void:
	_sunny("shop17"); var S := L.at("shop17"); var c := P.global_position; var f := (S.origin - c).normalized(); f.y = 0; var r := Vector3(-f.z, 0, f.x); var H := Human.make(L, "hadi", Transform3D(Basis.IDENTITY, S.origin + r * .9 - f * .6)); H.look_at(c, Vector3.UP, true); H.watch = P.cam
	var k := ["zohra", "faraj", "p1", "p3", "p4", "roua"]
	for i in 6: var h := Human.make(L, k[i], Transform3D(Basis.IDENTITY, c + r * [-1.3, 1.45, -1.8, 1.9, -.95, 1.1][i] + f * [1.35, 1.2, 1.3, 1.6, 1.9, 2.0][i])); h.look_at(H.global_position, Vector3.UP, true); h.watch = H.head; if k[i] == "zohra": zohra = h
	var sg := Transform3D(Basis.looking_at(f, Vector3.UP), S.origin + Vector3(0, 2.95, 0) + f * .74); L.prop(func(Q): Q.mat(Props.WOOD, Color(.12, .3, .24), 1); Q.box(Vector3(0, -.25, -.03), Vector3(2.5, .55, .04)), sg); L.label("شواشي الطاهر", sg.translated_local(Vector3(0, .02, .01)), .42, Color(1, .88, .6)); await UI.fade(0, 2.5); await wait(.8); P.look_at_point(H.global_position + Vector3.UP * 1.5, .8); await say("724", H, 3.0); P.look_at_point(zohra.global_position + Vector3.UP * 1.3, .9); await say("725", zohra); P.look_at_point(sg.origin, 1.5); await wait(3.0)
	await UI.fade(1, 1.2); for h in L.get_children(): if h is Human: h.queue_free()
	L.mood(Moods.M.dusk); var m := Human.make(L, "man_red", Transform3D(Basis.IDENTITY, c + f * 1.8)); m.look_at(c, Vector3.UP, true); m.watch = P.cam; m.smile = 1.0; P.look_at_point(m.global_position + Vector3.UP * 1.62, .02); await UI.fade(0, 2.5); await wait(1.0); await say("726", null, 2.0); await say("727", m, 3.0); await wait(1.2)
var zohra: Human
func _mystery() -> void:
	_house("morning", "wake"); L.casement(true, .01); Snd.music("", 0, 1); Snd.amb("wind", -14); UI.fade(0, 3); await wait(1.5); await say("711"); if G.bot: await bot_walk(L.pos("hall"), 1.0)
	L.prop(func(Q): Q.chechia(), Transform3D(Basis.IDENTITY, L.at("sofa").origin + Vector3(0, .02, 0))); await near("kanoun", 2.4, ""); await say("712"); await say("713"); var m := Human.make(L, "man", L.at("street_mid")); m.watch = P.cam; m.face(P.global_position); await use("window", "p_look", "o_look", "", 2.4); freeze(m.global_position + Vector3.UP * 1.5); create_tween().tween_property(P.cam, "fov", 38.0, 3.0); await say("714", m, 3.0); await wait(1.0)
