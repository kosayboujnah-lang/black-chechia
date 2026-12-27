extends Chapter
## الحارة
var faraj: Human; var zohra: Human; var hadi: Human; var roua: Human; var cat: Cat; var man: Human; var asked := false
func setup(step: int) -> void:
	count = 7; level("hara_day", "dusk"); player(["start", "faraj_front", "zohra_door", "cat2", "zohra_door", "w8", "zohra_door"][step]); Snd.music("hara", -13); Snd.amb("city", -9); Snd.amb("wind", -26)
	faraj = Human.make(L, "faraj", L.at("faraj")); zohra = Human.make(L, "zohra", L.at("zohra")); hadi = Human.make(L, "hadi", L.at("hadi")); roua = Human.make(L, "roua", L.at("bench"))
	for h in [faraj, zohra, hadi, roua]: h.watch = P.cam; h.smile = .6
	for s in [["p1", "sit1"], ["p4", "sit3"]]: var h := Human.make(L, s[0], L.at(s[1])); h.sit()
	var n: int = [2, 4, 6][G.set.quality]
	for i in n: var h := Human.make(L, ["p2", "p3", "p1", "p4"][i % 4], L.at("w%d" % (2 + i * 3))); h.wander(["w2", "w4", "w5", "w6", "w7", "w8", "w9", "w10", "w11", "w12", "w14", "w16", "w17"])
	for c in [["w3", Color(.3, .3, .32)], ["fountain", Color(.85, .82, .76)], ["w10", Color(.12, .11, .12)]]: Cat.make(L, L.at(c[0]).translated(Vector3(.4, 0, 0)), c[1])
	L.things.sq_clock.show_time(18 * 60 + 5)
	if step < 4: cat = Cat.make(L, L.at("cat1" if step < 3 else "cat3")); cat.calls = step == 2
	bot_ev_list = [ev(1, "ev1", "p_look", func(Q): Q.mat(Props.WOOD, Color(.5, .4, .3), .5); Q.box(Vector3.ZERO, Vector3(.42, .03, .16)); Q.mat(Props.CHAR, Color(1.4, 1.3, 1.2), .4); Q.box(Vector3(0, .03, 0), Vector3(.3, .006, .1))), ev(2, "ev2", "p_look", func(Q): Q.frame(Vector3.ZERO, .5, .36, Props.PAPER, Color(.62, .5, .36)); for i in 6: Q.mat(Props.PLAIN, Color(.2, .15, .12), 0); Q.box(Vector3(-.18 + i * .07, -.12, .018), Vector3(.045, .14, .003)); Q.mat(Props.PLAIN, Props.RED if i != 3 else Color(.9, .88, .8), 0); Q.box(Vector3(-.18 + i * .07, .02, .018), Vector3(.032, .05, .003)))]
	act(roua, "p_talk", func(): _kid(), G.t("n_K1"), 2.4)
var bot_ev_list := []
func _kid() -> void:
	if busy: return
	busy = true; roua.face(P.global_position); await say("119", roua); busy = false
func talk(h: Human, name_k: String, o := "") -> void:
	await use(h, "p_talk", o, G.t(name_k), 2.6); h.face(P.global_position); P.look_at_point(h.global_position + Vector3.UP * 1.5 * h.look.h, .6); busy = true
func s0() -> void:
	await wait(.2); UI.fade(0, 3.5); say_intro(); await wait(8.5); if not G.bot: UI.toast(G.t("tut_move_t" if G.touch else "tut_move"), 6)
	await talk(faraj, "n_F", "o_coal"); await say("102", faraj); await say("103"); await say("104", faraj); await say("105"); await say("106", faraj); G.item("coal"); Snd.play("cloth"); if not G.touch: UI.toast(G.t("tut_use"), 5)
	if await UI.choose(["ch_ask17", "ch_bye"]) == 0: await say("107"); await say("108", faraj)
	await say("109"); busy = false; if G.bot: for i in bot_ev_list: await bot_ev(i)
func say_intro() -> void: await say("i1"); await say("i2"); await say("101")
func s1() -> void:
	UI.fade(0, 1.5); await talk(zohra, "n_Z", "o_zohra"); await say("110", zohra); await say("111", zohra); await say("112"); await say("113", zohra); busy = false
func s2() -> void:
	UI.fade(0, 1.5); obj("o_cat"); cat.calls = true; await near(cat, 5.5); if not G.bot: UI.toast(G.t("tut_crouch"), 5)
	for spot in ["cat2", "cat3"]: # runs off twice
		await near(cat, 3.0); Snd.at("meow", cat.global_position, 4); cat.go(L.pos(spot)); if spot == "cat2": think("114")
		cat.calls = false; await cat.arrived; cat.calls = true
	obj("o_cat2"); var ok := [false]; var i := act(cat, "p_catch", func(): ok[0] = true, "", 1.7); if G.bot: await bot_use(i)
	var spots := ["cat1", "cat2", "cat3"]; var k := 0
	while not ok[0]:
		await get_tree().process_frame; var d := P.global_position.distance_to(cat.global_position); var sp := Vector2(P.velocity.x, P.velocity.z).length()
		if cat.pts.is_empty() and d < 3.2 and sp > 1.6: Snd.at("meow", cat.global_position, 4); cat.go(L.pos(spots[k % 3])); k += 1
	cat.queue_free(); Snd.play("purr", -4); G.item("cat"); await say("115")
func s3() -> void:
	UI.fade(0, 1.5); await talk(zohra, "n_Z", "o_zohra2"); G.item("cat", false); Cat.make(L, L.at("zohra").translated_local(Vector3(-.6, 0, .2))); await say("116", zohra); G.item("key"); Snd.play("keys"); await say("117"); await say("118", zohra); busy = false
func s4() -> void:
	UI.fade(0, 1.5); await talk(hadi, "n_H", "o_hadi"); await say("120", hadi); await say("121"); await say("122", hadi); await say("123"); hadi.smile = 0; await say("124", hadi); G.item("letter"); Snd.play("paper")
	if await UI.choose(["ch_tell", "ch_leave"]) == 0: await say("125"); await say("126", hadi)
	busy = false
func s5() -> void:
	UI.fade(0, 1.5); obj("o_home"); man = Human.make(L, "man", L.at("home_door")); if G.bot: bot_walk(L.pos("home_door"), 5.0)
	await until(func(): return L.path(P.global_position, man.global_position).size() * L.B.nav_step < 11.5)
	Snd.music("", 0, 2.5); Snd.amb("city", -34, 2.5); man.watch = P.cam; man.go(P.global_position, 1.15); var rep := 0.0
	while man.global_position.distance_to(P.global_position) > 2.7:
		await get_tree().process_frame; rep += get_process_delta_time(); if rep > .8: rep = 0; man.go(P.global_position, 1.15)
	man.stop(); man.face(P.global_position); freeze(man.global_position + Vector3.UP * 1.62); P.bot_path = []; await wait(.9)
	for l in [["127", 1], ["128", 0], ["129", 1], ["130", 0], ["131", 1]]: await say(l[0], man if l[1] else null, 2.0 if l[0] == "129" else 0.0); await wait(.35)
	unfreeze(); man.watch = null; man.go(L.pos("man_gone"), 1.2); _leave(man); Snd.amb("city", -12, 7.0); await wait(2.6); think("132")
	var i := act(hadi, "p_talk", _ask, G.t("n_H"), 2.6); i.one_shot = true
func _leave(m: Human) -> void:
	while is_instance_valid(m) and alive:
		await get_tree().process_frame; if is_instance_valid(m) and is_instance_valid(P) and (P.global_position.distance_to(m.global_position) > 7 and not m.seen() or m.pts.is_empty()): m.queue_free()
func _ask() -> void: if not busy: busy = true; await say("133"); await say("134", hadi); Snd.play("glass", -6); busy = false
func s6() -> void:
	UI.fade(0, 1.5); await _home()
	freeze(); Snd.play("keys"); await wait(.7); Snd.play("door_open"); await UI.fade(1, 1.6); G.item("coal"); next()
func _home() -> void: obj("o_home"); await use(L.pos("home_door") + Vector3.UP * 1.1, "p_open", "", "", 2.4)
