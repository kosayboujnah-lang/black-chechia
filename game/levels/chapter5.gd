extends Chapter
## الذكريات: خمسة بيبان، كلّ واحد يتلعب مرّة، بأيّ ترتيب
const ROOMS := {"a": "school", "b": "cafe", "c": "old", "d": "souk", "e": "square"}
func setup(_step: int) -> void: count = 1
func s0() -> void:
	var first := true
	while alive:
		var left := ROOMS.keys().filter(func(k): return not G.flag("m_" + k)); var pick: String = await hub(left, first); first = false; if not alive: return
		if pick == "": next(); return
		await UI.fade(1, .8); await call(ROOMS[pick]); if not alive: return
		G.flag("m_" + pick, true); G.checkpoint(5, 0); await UI.fade(1, .8)
func hub(left: Array, first: bool) -> String:
	level("hub", "hub"); player("start" if first else "hub"); Snd.amb_stop(); Snd.music("memory", -12); Snd.amb("room", -20); Snd.amb("wind", -34); var got := [""]
	for k in ROOMS: var D: Door = L.doors["m_" + k]; D.on_use = func(): got[0] = k
	for k in ROOMS:
		if not k in left: L.doors["m_" + k].vanish(true)
		else: var i := "abcde".find(k); L.prop(func(Q): _icon(Q, i), L.at("sym_" + k)).glow(.5)
	UI.fade(0, 1.4)
	if left.is_empty(): Snd.play("chime", -8); await say("534"); freeze(); await UI.fade(1, 2.5); return ""
	if left.size() == 5: UI.say("501")
	UI.objective("o_m0"); if G.bot: await bot_use(L.doors["m_" + left[0]].it)
	await until(func(): return got[0] != "" or not alive); Snd.play("door_open"); return got[0]
func _icon(Q, i: int) -> void:
	Q.mat(Props.PLAIN, Color(1, .8, .45), 0, .5)
	match i:
		0: Q.box(Vector3(0, -.12, 0), Vector3(.34, .24, .03)); Q.mat(Props.PLAIN, Color(.1, .25, .18), 0); Q.box(Vector3(0, -.09, .01), Vector3(.28, .18, .03))
		1: Q.lathe(Vector3(0, -.14, 0), [[.06, 0], [.08, .1], [.09, .24], [.075, .24], [.06, .03]], 12)
		2: Q.box(Vector3(0, -.15, 0), Vector3(.28, .2, .03)); Q.box(Vector3(0, .05, 0), Vector3(.2, .06, .03)); Q.box(Vector3(0, .11, 0), Vector3(.1, .05, .03))
		3: Q.at(Vector3(0, -.12, 0), 0, Q.chechia.bind(Props.RED, 1.1))
		4: for x in [-.1, .1]: Q.ball(Vector3(x, .1 if x < 0 else .02, 0), Vector3(.045, .045, .03)); Q.box(Vector3(x, -.16, 0), Vector3(.09, .2 if x < 0 else .13, .03))
func leave(d := "exit") -> void:
	var D: Door = L.doors[d]; var ok := [false]; D.locked = false; D.on_use = (func(): ok[0] = true); obj("o_exit"); if G.bot: await bot_use(D.it)
	await until(func(): return ok[0] or not alive); Snd.play("door_open")
func enter(n: String, mood: String, mark := "start") -> void:
	level(n, mood); player(mark); if L.doors.has("exit"): L.doors.exit.locked = true
	UI.fade(0, 1.6)
func pickup(mark: String, item_k: String, build: Callable) -> Array:
	var got := [false]; var pr := L.prop(build, L.at(mark)); var i := act(mark, "p_take", func(): got[0] = true; pr.queue_free(); G.item(item_k); Snd.play("keys", -8); UI.toast(G.t("i_" + item_k)), G.t("i_" + item_k)); i.one_shot = true; got.append(i); return got
# ---------- school
func school() -> void:
	enter("school", "memory"); L.label("9 فيفري 1999", L.at("board").translated_local(Vector3(0, .28, .01)), .3, Color(.95, .95, .9)); L.label("إنشاء: ليلة ما ننساهاش", L.at("board").translated_local(Vector3(0, -.15, .01)), .24, Color(.9, .9, .85)); L.things.sc_clock.show_time(200)
	var b := act("board", "p_read", func(): UI.read(G.t("board_t"), G.t("board")), "", 3.2); act("map", "p_look", func(): UI.say("502")); obj("o_m1"); await say("502"); await say("503"); if G.bot: await bot_use(b)
	var ok := false; var lk := Transform3D(L.at("locker")); L.prop(func(Q): Q.mat(Props.METAL, Color.WHITE, .3); Q.box(Vector3(0, -.05, 0), Vector3(.12, .1, .05)); Q.mat(Props.PLAIN, Color(.1, .1, .1), 0); for x in 4: Q.box(Vector3(-.04 + x * .026, -.02, .026), Vector3(.018, .035, .006)), lk)
	var told := false
	while not ok and alive:
		await use("locker", "p_open"); if not told: told = true; await say("504")
		var r: String = await UI.code("0902", G.t("code_t")); ok = r == "0902"; if not ok and r != "": Snd.play("wrong", -4)
	Snd.play("lock"); await wait(.4); Snd.play("creak"); await UI.evidence(10); await say("505"); await say("506"); L.flicker("sc", 1.0, .6)
	var m := Human.make(L, "man", L.at("man")); m.watch = P.cam; m.face(P.global_position); scare(-14); await wait(.6); P.look_at_point(m.global_position + Vector3.UP * 1.6); await say("507", m); _bye(m); await leave()
func _bye(m: Human) -> void: ## vanishes at the first moment the player looks away
	var t := 0.0
	while is_instance_valid(m) and alive:
		await get_tree().process_frame; if not is_instance_valid(m): return
		t += get_process_delta_time(); if not m.seen() or t > 25 or (is_instance_valid(P) and P.global_position.distance_to(m.global_position) < 1.0): m.queue_free(); return
# ---------- café
func cafe() -> void:
	enter("cafe", "memory"); L.gain("cf", .32); act("photo", "p_look", func(): UI.say("508")); await say("508"); obj("o_m2")
	var fu := pickup("cards", "fuse", func(Q): Q.mat(Props.PLAIN, Color(.92, .9, .85), 0); Q.at(Vector3(0, .02, 0), .6, func(): Q.tube(Vector3(-.045, 0, 0), Vector3(.045, 0, 0), .017, 10); Q.mat(Props.METAL, Props.GOLD * 1.3, .3); Q.tube(Vector3(-.06, 0, 0), Vector3(-.04, 0, 0), .019, 10); Q.tube(Vector3(.04, 0, 0), Vector3(.06, 0, 0), .019, 10)))
	var ta := pickup("cassette", "tape", func(Q): Q.mat(Props.PLAIN, Color(.15, .15, .17), 0); Q.box(Vector3(0, .0, 0), Vector3(.11, .016, .07)); Q.mat(Props.PAPER, Color(1, .95, .8), .5); Q.box(Vector3(0, .016, -.008), Vector3(.095, .002, .04)))
	L.prop(func(Q): Q.mat(Props.PLAIN, Color(.2, .2, .22), 0); Q.box(Vector3.ZERO, Vector3(.42, .24, .13)); Q.mat(Props.LATTICE, Color(.6, .6, .6), .3); for s in [-1, 1]: Q.box(Vector3(s * .13, .05, .065), Vector3(.12, .14, .01)); Q.mat(Props.METAL, Color.WHITE, .3); Q.box(Vector3(0, .06, .066), Vector3(.11, .08, .008)); Q.tube(Vector3(-.18, .24, 0), Vector3(.1, .5, 0), .005, 5), L.at("radio"))
	var pw := false; var done := false; var fi := act("fuse", "p_use", func(): pass); var ri := act("radio", "p_use", func(): pass); var st := [false, false]
	fi.cb = func():
		if st[0]: return
		if not G.has_item("fuse"): UI.say("509"); Snd.play("locked", -8); return
		G.item("fuse", false); st[0] = true; fi.enabled = false; Snd.play("switch"); L.flicker("cf", 1.2, 1.0)
	ri.cb = func():
		if not st[0]: UI.say("509"); Snd.play("click"); return
		if not G.has_item("tape"): UI.toast(G.t("o_m2")); Snd.play("click"); return
		st[1] = true; ri.enabled = false
	if G.bot: await bot_use(fu[1]); await bot_use(fi); await bot_use(ta[1]); await bot_use(ri)
	await until(func(): return st[1] or not alive); G.item("tape", false); Snd.play("click"); var hs := Snd.loop3d("static", L.pos("radio"), -16); var hd := omni(L.at("radio").translated_local(Vector3(0, .3, .3)).origin, Color(1, .5, .2), .7, 2.5); await wait(.8)
	for l in ["510", "511", "512"]: await say(l); await wait(.4)
	hs.queue_free(); hd.queue_free(); Snd.play("click"); await UI.evidence(11); var m := Human.make(L, "man", L.at("man")); m.pose = "stand"; m.watch = P.cam; L.flicker("cf", .8, .6); await wait(.5); P.look_at_point(m.global_position + Vector3.UP * 1.6); await say("513", m); _bye(m); await leave()
# ---------- old family house, 1999
func old() -> void:
	enter("oldhouse", "olddays", "front_in"); Snd.music("home", -14); L.doors.d6.locked = true; for d in L.doors.values(): if d.id != "d6": d.toggle(true, .01)
	embers("kanoun"); L.things.hall_clock.show_time(16 * 60 + 5); UI.objective("o_m3"); await say("514"); await say("515")
	var sp := ["sofa", "tub", "wardrobe"]
	for n in 3:
		var x := L.at(sp[n]); var o := x.origin; var at_p := Transform3D(x.basis, Vector3(o.x, 0, o.z)) if n != 2 else x.translated_local(Vector3(0, 0, -.25)); if n == 0: at_p = L.at("sofa").translated_local(Vector3(1.75, -.45, .1))
		if n == 1: at_p = L.at("tub").translated_local(Vector3(0, -.3, -.05))
		var b := Human.make(L, "boy", at_p); b.pose = "crouch"; b.smile = 1.0; b.watch = P.cam; b.col.queue_free()
		_giggle(b); await use(b.global_position + Vector3(0, .75, 0), "p_look", "", "", 2.6); b.pose = "stand"; await say("516" if n < 2 else "517", b); await UI.fade(1, .25); b.queue_free(); await UI.fade(0, .4); if n == 0: UI.toast("1 / 3")
		elif n == 1: UI.toast("2 / 3")
	await use("sewing", "p_open", "o_m3b"); Snd.play("creak"); await UI.evidence(12); Snd.music("", 0, 2.0); L.gain_all(.45); L.mood(Moods.M.memory, 2.0)
	for l in ["518", "519", "520", "521"]: await say(l); await wait(.3)
	await leave("d6")
func _giggle(b: Human) -> void:
	while is_instance_valid(b) and alive: Snd.at("creak", b.global_position + Vector3.UP * .5, 3, 1.8, 30); await get_tree().create_timer(4.0, false).timeout
# ---------- chechia workshop
var stage := 0; var hat: Prop
func souk() -> void:
	enter("souk", "memory"); Snd.loop3d("ember", L.pos("vat"), -10); stage = 0; await say("522"); obj("o_m4"); act("steps", "p_read", func(): UI.read(G.t("steps_t"), G.t("steps")))
	var spots := ["knit", "felt", "bench", "vat", "press"]; var its := []; var bz := [false]; var snds := ["cloth", "splash", "cloth", "splash", "stone_turn"]
	for i in 5:
		its.append(act(spots[i], "p_use", func():
			if bz[0]: return
			bz[0] = true
			if i == stage: stage += 1; _hat(spots[i]); Snd.play(snds[i]); await say(["523", "524", "525", "526", "527"][i])
			elif i > stage or stage < 5: Snd.play("wrong", -8); await say("528")
			bz[0] = false, G.t("st%d" % i), 2.2))
	if G.bot: for i in 5: await bot_use(its[i]); await until(func(): return not bz[0])
	await until(func(): return stage >= 5 and not bz[0] or not alive); for i in its: i.enabled = false
	G.flag("named", true); await use("ledger", "p_read", "o_m4"); await UI.evidence(13); var m := Human.make(L, "man_red", L.at("man")); m.watch = P.cam; m.smile = .4; _bye(m); Snd.play("chime", -12); await leave()
func _hat(m: String) -> void:
	if hat and is_instance_valid(hat): hat.queue_free()
	var s := stage; hat = L.prop(func(Q):
		if s < 5: Q.at(Vector3.ZERO, 0, Q.chechia.bind([Props.CREAM, Props.CREAM, Color(.93, .85, .75), Props.RED][s - 1], [1.9, 1.4, 1.3, 1.25][s - 1]))
		else: Q.at(Vector3.ZERO, 0, Q.hat_block.bind(Props.RED)), L.at(m).translated_local(Vector3(.12 if m != "vat" else .0, .02 if m != "vat" else .06, .12)))
# ---------- square: three shadows make one memory
var ang := [3, 2, 5]
func square() -> void:
	enter("square", "square"); Snd.amb("wind", -18); Snd.loop3d("water", L.pos("fountain"), -8); await say("529"); obj("o_m5"); ang = [3, 2, 5]; var figs := []; var shs := []; var W := L.at("shadow_wall"); var bz := [false]
	for i in 3:
		figs.append(L.prop(func(Q): Q.mat(Props.CHAR, Color(1.2, 1.1, 1), .5); _fig(Q, i, .035, .42), L.at("post%d" % i))); var sh := L.prop(func(Q): Q.mat(Props.PLAIN, Color(.012, .014, .025), 0); _fig(Q, i, .004, 1.5), W.translated_local(Vector3([-1.1, .15, 1.45][i], .05, 0))); shs.append(sh)
	var its := []; var upd := func(i: int):
		var a: float = ang[i] * PI / 4; var t := create_tween().set_parallel(); t.tween_property(figs[i], "rotation:y", L.at("post%d" % i).basis.get_euler().y + a, .5); var c := cos(a); var g := L.at("shadow_wall").basis; var sx := c if absf(c) > .1 else .1; t.tween_method(func(v): shs[i].basis = g.scaled_local(Vector3(v if absf(v) > .02 else .02, 1, 1)), shs[i].get_meta("s", .1), sx, .5); shs[i].set_meta("s", sx)
	var turn := func(i: int):
		if not bz[0]: ang[i] = (ang[i] + 1) % 8; upd.call(i); Snd.at("stone_turn", L.pos("post%d" % i), 0)
	for i in 3: upd.call(i); its.append(act("post%d" % i, "p_turn", turn.bind(i)))
	if G.bot: for i in 3: while ang[i] != 0: await bot_use(its[i])
	await until(func(): return ang == [0, 0, 0] or not alive); bz[0] = true; for i in its: i.enabled = false
	await wait(.7); Snd.play("chime", -4); P.look_at_point(W.origin + Vector3.UP, 1.0); omni(W.translated_local(Vector3(1.45, 1, .5)).origin, Color(1, .6, .25), 1.4, 4); await say("530"); L.prop(func(Q): Q.paper(Vector3(0, 0, 0), 0, .3), Transform3D(L.at("plaque").basis * Basis(Vector3.RIGHT, PI / 2), L.pos("plaque"))); await use("plaque", "p_read"); await UI.evidence(14)
	var m := Human.make(L, "man", L.at("man")); m.watch = P.cam; m.face(P.global_position); await wait(.5); P.look_at_point(m.global_position + Vector3.UP * 1.6); await say("531", m); await say("532"); await say("533", m, 2.5); _bye(m); await leave()
func _fig(Q, i: int, d: float, s: float) -> void: ## 0 man reaching right, 1 child, 2 open door
	var B := func(x: float, y: float, w: float, h: float): Q.box(Vector3(x, y, 0) * s, Vector3(w * s, h * s, d))
	match i:
		0: B.call(0, 0, .34, .85); B.call(0, .85, .26, .3); Q.ball(Vector3(0, 1.28, 0) * s, Vector3(.11 * s, .14 * s, d * .5), 14, 8); B.call(0, 1.36, .22, .13); B.call(.28, .88, .42, .09); B.call(.45, .8, .09, .12)
		1: B.call(-.06, 0, .08, .3); B.call(.06, 0, .08, .3); B.call(0, .28, .24, .34); Q.ball(Vector3(0, .74, 0) * s, Vector3(.1 * s, .12 * s, d * .5), 14, 8); B.call(-.24, .55, .3, .07)
		2: B.call(-.36, 0, .08, 1.6); B.call(.36, 0, .08, 1.6); B.call(0, 1.55, .8, .09); B.call(.5, .05, .24, 1.45)
