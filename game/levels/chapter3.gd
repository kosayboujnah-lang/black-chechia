extends Chapter
## الحلم الأوّل
var evs := []; var order := []; var chairs := []; var turned := 0
func setup(step: int) -> void:
	count = 6; level("dream", "dream"); player(["wake", "clock_f", "loop_a", "loop_a", "loop_a", "chair_f"][step]); Snd.music("dream", -12); Snd.amb("room", -18); Snd.amb("wind", -32); L.things.m_clock.show_time(200); L.things.big_clock.show_time(6 * 60 + 25 if step < 2 else 200)
	for r in ["corr", "salon", "kit"]: L.gain(r, .75)
	for d in [["d4", 2], ["d6", 3]]: L.doors[d[0]].vanish(step < d[1])
	L.doors.d7.locked = true; if step > 4: L.doors.d7.locked = false; L.doors.d7.toggle(true, .01)
	embers("m_kanoun"); var sl := Human.make(L, "p2", L.at("sleeper") * Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector3(0, .06, .82))); sl.show_blob(false); sl.blink = 1e9; sl.set_process(false); for m in sl.mats: m.set_shader_parameter("blink", 1.0)
	L.prop(func(Q): Q.mat(Props.CLOTH, Color(.5, .55, .7), .8); Q.loft([[0, .5, .75, 0, .25], [.12, .42, .68, 0, .25], [.2, .25, .5, 0, .25], [.22, .05, .1, 0, .25]], 18), L.at("sleeper")); smoke(L.pos("m_kanoun") + Vector3(0, .6, 0), 10, .6, Color(.5, .5, .55, .1))
	evs = [ev(5, "ev5", "p_look", func(Q): Q.paper(Vector3.ZERO, 0, .3)), ev(6, L.pos("ktable") + Vector3(.5, .01, .2), "p_look", func(Q): Q.mat(Props.METAL, Props.GOLD * 1.3, .3); Q.cyl(Vector3.ZERO, .035, .012, 14); Q.mat(Props.PAPER, Color(1, 1, 1), 3); Q.cyl(Vector3(0, .012, 0), .029, .002, 14); Q.mat(Props.METAL, Props.GOLD, .3); for i in 6: Q.ball(Vector3(.045 + i * .014, .004, .01 * (i % 2)), Vector3(.007, .004, .007), 5, 4))]
	act("scrawl", "p_read", func(): UI.read(G.t("scrawl_t"), G.t("scrawl")), "", 2.0); L.label("ما تخزرش قدّامك", L.at("scrawl"), .16, Color(.6, .15, .1))
	act("win_f", "p_look", _window, "", 1.6).position += Vector3(0, 1.3, 0)
func _window() -> void:
	if busy: return
	busy = true; P.look_at_point(L.pos("sleeper") + Vector3(0, .1, 0)); await say("304"); P.look_at_point(L.things.m_clock.global_position, 1.0); busy = false
func s0() -> void: ## wake
	P.tilt = .5; create_tween().tween_property(P, "tilt", 0.0, 3.0); UI.fade(0, 3.0); await wait(1.5); await say("301"); obj("o_d1"); Snd.at("creak_long", L.pos("loop_a"), 0); if G.bot: await bot_ev(evs[0])
	await near("clock_f", 4.6); await say("302")
func s1() -> void:
	UI.fade(0, 1); obj("o_d2"); think("303"); var ok := false; var hint := 0
	if G.bot: await bot_walk(L.pos("win_f"), .7)
	while not ok:
		await use("clock", "p_turn", "", "", 2.2); var m: int = await UI.clock_puzzle(200)
		if m >= 0: L.things.big_clock.show_time(m); ok = m == 200; if not ok: Snd.play("wrong", -6); L.flicker("corr", .8, .75); hint += 1; if hint == 3: think("304")
	Snd.play("chime", -4); await L.flicker("corr", 1.2, .75); await say("305"); freeze(L.doors.d4.global_position + Vector3.UP); await wait(.9); L.doors.d4.vanish(false); Snd.play("sub", -8); unfreeze(); await say("306")
func s2() -> void: ## photos in story order; indices shown shuffled
	UI.fade(0, 1); var slots := [2, 0, 3, 1]; var its := []; order = []; var pr := []
	for s in 4:
		var k: int = slots[s]; pr.append(L.prop(func(Q): _photo(Q, k), L.at("fr%d" % s))); its.append(act("fr%d" % s, "p_look", _pick.bind(k, s, pr), "", 1.9))
	await near("fr1_f", 5.5, "o_d3"); think("307"); if G.bot: for k in 4: await bot_use(its[slots.find(k)]); await until(func(): return not busy)
	await until(func(): return order == [0, 1, 2, 3]); for i in its: i.enabled = false
	Snd.play("chime", -8); await wait(1.0); Snd.at("door_close", L.doors.d6.global_position, 4); L.doors.d6.vanish(false)
func _photo(Q, k: int) -> void:
	Q.frame(Vector3.ZERO, .46, .56, Props.PAPER if k != 2 else Props.CHAR, [Color(.75, .7, .6), Color(.7, .62, .5), Color(1.6, 1.4, 1.2), Color(.65, .7, .75)][k]); var fig := func(x: float, h: float, c: Color): Q.mat(Props.PLAIN, c, 0); Q.box(Vector3(x, -.24, .018), Vector3(h * .28, h * .7, .002)); Q.mat(Props.PLAIN, Color(.7, .52, .4), 0); Q.box(Vector3(x, -.24 + h * .7, .018), Vector3(h * .16, h * .2, .002))
	match k:
		0: fig.call(0.0, .5, Color(.4, .3, .5)); Q.mat(Props.PLAIN, Color(.95, .93, .9), 0); Q.box(Vector3(.03, -.06, .021), Vector3(.16, .08, .002))
		1: fig.call(0.0, .32, Color(.25, .35, .55)); Q.mat(Props.PLAIN, Color(.5, .25, .12), 0); Q.box(Vector3(.06, -.14, .021), Vector3(.09, .08, .002))
		2: fig.call(-.06, .5, Color(.08, .07, .08)); fig.call(.09, .26, Color(.2, .14, .12))
		3: fig.call(-.1, .48, Color(.2, .25, .3)); fig.call(.11, .42, Color(.4, .3, .5))
func _pick(k: int, s: int, pr: Array) -> void:
	if busy or k in order: return
	busy = true; await say(["308", "309", "310", "311"][k])
	if k == order.size(): order.append(k); pr[s].glow(.45); Snd.play("found", -14, 1 + k * .12)
	else: order = []; for p in pr: p.glow(0); 
	if order.is_empty() and k != 0: Snd.play("wrong", -8); await say("312")
	busy = false
func s3() -> void: ## chairs that move when unseen
	UI.fade(0, 1); L.doors.d6.vanish(false)
	for i in 3: chairs.append(L.prop(func(Q): Q.chair(Props.BROWN), L.at("kc%d" % i)))
	await near("ktable", 3.4, "o_d4"); think("313"); var tgt := L.pos("ktable"); var moved := 0; var away := 0.0; var told := false; var saw := [0.0, 0.0, 0.0]
	while moved < 7:
		await get_tree().process_frame; var dt := get_process_delta_time()
		if G.bot: moved = 7
		for i in 3:
			var c: Prop = chairs[i]; var vis := P.cam.is_position_in_frustum(c.global_position + Vector3.UP * .5); if vis: saw[i] += dt; continue
			if saw[i] > .5 and P.global_position.distance_to(c.global_position) > .9: saw[i] = 0; moved += 1; var a := TAU * (moved * .29); var q := P.global_position + Vector3(cos(a), 0, sin(a)) * maxf(1.3, 2.6 - moved * .2); q.x = clampf(q.x, 10.6, 15.4); q.z = clampf(q.z, 9.6, 12.2); c.global_position = q; c.look_at(Vector3(P.global_position.x, 0, P.global_position.z) * 1.0001, Vector3.UP, true); c.reprobe(); Snd.at("stone_turn", q, -2, 1.4)
		if moved >= 3 and not told: told = true; UI.say("314")
	var c: Prop = chairs[0]; var k := L.prop(func(Q): Q.mat(Props.METAL, Props.GOLD * 1.4, .2); Q.cyl(Vector3(0, 0, -.05), .025, .008, 10); Q.box(Vector3(0, 0, .01), Vector3(.012, .008, .1)); Q.box(Vector3(.015, 0, .05), Vector3(.03, .008, .012)), c.global_transform.translated_local(Vector3(0, .475, 0)))
	await use(k, "p_take", "o_d4", G.t("i_dkey")); k.queue_free(); G.item("dkey"); Snd.play("keys"); await say("315"); if G.bot: await bot_ev(evs[1])
func s4() -> void: ## the corridor that only ends when you stop looking at its end
	UI.fade(0, 1); obj("o_d5"); var A := L.pos("loop_a"); var B := L.pos("loop_b"); var loops := 0; var D: Door = L.doors.d7; D.locked = true
	if G.bot: P.yaw = PI / 2; await bot_walk(L.pos("end_door"), 1.2); D.locked = false; loops = 99
	while loops < 99:
		await get_tree().physics_frame
		if P.global_position.x > B.x:
			if P.facing().x <= -.35: break
			P.global_position.x -= B.x - A.x; loops += 1; L.gain("corr", maxf(.35, .75 - loops * .06)); Snd.at("door_close", B, -4, .8)
			if loops == 1: think("316")
			if loops == 2: UI.say("317")
			if loops == 3: man_glimpse(L.pos("end_door") + Vector3(-.6, 0, .3), true, 3.0)
	D.locked = false; Snd.play("sub", -10); await use(D.global_position + Vector3(-.1, 1.1, 0), "p_open", "", "", 2.4); G.item("dkey", false); Snd.play("lock"); D.toggle(true)
func s5() -> void:
	UI.fade(0, 1); var x := L.at("chair"); L.prop(func(Q): Q.chair(Props.BROWN * .8), x * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3.ZERO)); var h := L.prop(func(Q): Q.chechia(), x.translated_local(Vector3(0, .465, 0))); L.gain("end", 1.0); Snd.music("", 0, 2); await near("chair", 1.5, "o_d6")
	freeze(h.global_position); Snd.amb_stop("", .4); L.flicker("end", 1.4, .5); await wait(1.0); var m := Human.make(L, "man", x.translated(Vector3(1.6, 0, 0))); m.rotation.y = -PI / 2; m.watch = P.cam; await say("318", m, 3.5); scare(-10); L.gain("end", 0); L.gain("corr", 0); await UI.fade(1, .35); await wait(1.5); next()
