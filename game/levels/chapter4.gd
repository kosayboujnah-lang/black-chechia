extends Chapter
## الحارة الفارغة
var fixed := 0; var fixes := []; var evs := []; var nodes := {}; var seen_loop := 0
const EXITS := [["start", "w8"], ["w11", "w2"], ["w15", "w5"]]
func setup(step: int) -> void:
	count = 2; level("hara_night", "empty"); player(["home_door", "w5"][step]); Snd.music("empty", -10); Snd.amb("wind", -13); L.things.sq_clock.show_time(200); L.things.sq_clock.rate = -40.0 if step == 0 else 0.0; P.torch.visible = true
	evs = [ev(7, L.at("hadi").origin + Vector3(.5, .02, 0), "p_read", func(Q): Q.mat(Props.CLOTH, Color(.3, .12, .1), .4); Q.box(Vector3.ZERO, Vector3(.2, .03, .28))), ev(8, L.at("an_cat").origin + Vector3(.5, .02, .1), "p_take", func(Q): Q.mat(Props.METAL, Color(.8, .5, .35), .3); Q.box(Vector3.ZERO, Vector3(.02, .012, .13)); Q.cyl(Vector3(0, 0, -.08), .03, .012, 10); Q.box(Vector3(.02, 0, .05), Vector3(.03, .012, .02))), ev(9, L.at("plaza_arch").origin + Vector3(.5, .02, -.4), "p_read")]
	act("faraj_front", "p_read", func(): UI.read(G.t("note_t"), G.t("note")), "", 2.0).position += Vector3(0, 1.4, 0) + L.at("faraj").basis.z * -1.0
	L.prop(func(Q): Q.at(Vector3(0, 1.5, 0), 0, func(): Q.mat(Props.PAPER, Color.WHITE, 0); Q.box(Vector3.ZERO, Vector3(.24, .32, .004))), L.at("faraj").translated_local(Vector3(0, 0, -.32)))
	act("fountain", "p_read", func(): UI.read(G.t("rhyme_t"), G.t("rhyme")), "", 2.2).position += Vector3(0, .6, 0) - L.at("fountain").basis.z * .6
	for i in 5: smoke(L.pos(["w5", "w8", "w3", "w14", "w10"][i]), 10, 1.4, Color(.2, .2, .21, .14))
func _swap(id: String, m, bad: Callable, good: Callable, line: String, echo: String, off := Vector3.ZERO) -> void:
	var x: Transform3D = L.at(m) if m is String else m; var b := L.prop(bad, x); nodes[id] = b; var i := act(x.origin + off, "p_fix", func(): pass, "", 2.7); i.one_shot = true
	i.cb = func(): b.queue_free(); L.prop(good, x); fixed += 1; Snd.play("whoosh", -6); L.flicker("", .6, .85); await _after(line, echo)
	fixes.append(i)
func _after(line: String, echo: String) -> void:
	busy = true; await say(line); await wait(.4); await say(echo); UI.toast("%d / 5" % fixed, 2.5); busy = false; if fixed in [2, 4]: man_glimpse(["man_exit", "w4", "man_gone"][fixed / 2 % 3])
func s0() -> void:
	UI.fade(0, 3); think("401"); var cafe := L.at("hadi").translated_local(Vector3(.4, 3.5, -.86)); var z := L.at("zohra_door").translated_local(Vector3(0, 0, -.72)); var pl := L.at("shop17")
	await wait(5); think("402"); obj("o_h1"); await wait(6); think("403")
	_swap("sign", cafe, func(Q): Q.mat(Props.WOOD, Color(.2, .05, .04), 1); Q.box(Vector3(0, -.3, .03), Vector3(2.7, .6, .03)); Q.mat(Props.CHAR, Color.WHITE, .5); Q.box(Vector3(0, -.05, .05), Vector3(1.8, .12, .01)), func(Q): Q.mat(Props.PLAIN, Color(.1, .1, .1), 0); Q.box(Vector3(0, -3, 0), Vector3(.01, .01, .01)), "406", "407", Vector3(0, -1.7, 0) + L.at("hadi").basis.z * .1)
	_swap("door", z, func(Q): _door(Q, Color(.62, .08, .07)), func(Q): _door(Q, Props.BLUE), "408", "409", Vector3(0, 1.2, 0) + z.basis.z * .1)
	var clk := L.at("clock"); var ci := act(clk.origin + Vector3(0, -2.2, 0) + clk.basis.z * .3, "p_fix", func(): pass, "", 3.2); ci.one_shot = true; ci.cb = func(): L.things.sq_clock.rate = 0; L.things.sq_clock.show_time(1080); fixed += 1; Snd.play("chime", -8); await _after("410", "411")
	fixes.append(ci)
	var px := pl.translated_local(Vector3(0, 0, 0)); px = Transform3D(px.basis.rotated(Vector3.UP, PI), px.origin); px = px.translated_local(Vector3(1.0, 1.55, -.76)); var lab := L.label("71", px.translated_local(Vector3(0, .15, .045)), .2, Color.WHITE)
	_swap("num", px, func(Q): Q.mat(Props.PLAIN, Color(.45, .08, .07), 0); Q.box(Vector3.ZERO, Vector3(.36, .3, .035)), func(Q): Q.mat(Props.PLAIN, Color(.12, .25, .5), 0); Q.box(Vector3.ZERO, Vector3(.36, .3, .035)); lab.text = "17", "412", "413", Vector3(0, .1, 0) + px.basis.z * .1)
	_swap("ball", "an_pot", func(Q): Q.mat(Props.PLAIN, Color(.75, .1, .08), 0); Q.ball(Vector3(0, .13, 0), Vector3(.13, .13, .13), 14, 10); Q.mat(Props.PLAIN, Color(.9, .85, .75), 0); Q.ball(Vector3(0, .13, 0), Vector3(.1305, .03, .1305), 14, 4), func(Q): Q.pot_plant(.9), "414", "415", Vector3(0, .3, 0))
	_loops(); if G.bot: for i in fixes: await bot_use(i); await until(func(): return not busy)
	await until(func(): return fixed >= 5 and not busy); if G.bot: for e in evs: await bot_ev(e)
	L.mood(Moods.M.empty)
func _door(Q, c: Color) -> void: Q.mat(Props.DOOR, c, 0); Q.box(Vector3(-.36, .1, 0), Vector3(.7, 2.35, .06)); Q.box(Vector3(.36, .1, 0), Vector3(.7, 2.35, .06))
func _loops() -> void: ## some alleys lead back to where you were
	if G.bot: return
	var cool := 0.0
	while alive and fixed < 5:
		await get_tree().physics_frame; cool -= .0167; if not is_instance_valid(P): return
		for e in EXITS:
			if cool < 0 and P.global_position.distance_to(L.pos(e[0])) < 1.6: cool = 14; P.active = false; await UI.fade(1, .35); var y := P.yaw; P.place(L.at(e[1])); P.yaw = y + PI; Snd.play("whoosh", -10); await UI.fade(0, .5); P.active = true; seen_loop += 1; if seen_loop < 3: think("404" if seen_loop == 1 else "405")
func s1() -> void:
	UI.fade(0, 1); fixed = 5; think("416"); var X := L.at("shop17"); var ok := false; var p := X.origin + Vector3(0, 1.25, 0) - X.basis.z.rotated(Vector3.UP, PI) * .7; obj("o_h2")
	L.prop(func(Q): Q.mat(Props.METAL, Props.GOLD, .5); Q.box(Vector3(0, -.12, 0), Vector3(.7, .24, .05)), Transform3D(X.basis.rotated(Vector3.UP, PI), p + X.basis.z * .02))
	while not ok:
		await use(p, "p_use", "", "", 2.4); var r: Array = await UI.symbols([0, 1, 2, 3, 4]); ok = r == [0, 1, 2, 3, 4]; if not ok and r.size(): Snd.play("wrong", -4)
	freeze(); Snd.play("lock"); await wait(.6); Snd.play("stone_turn"); P.shake = .3; await say("417"); await UI.fade(1, 1.4); next()
