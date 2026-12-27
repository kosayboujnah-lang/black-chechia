extends Chapter
## العودة إلى الدار
var on := {"salon": true, "kit": true, "bath": true, "hall": true}; var keys: Prop; var evs := []; var tvs: MeshInstance3D; var tvl: OmniLight3D
func setup(step: int) -> void:
	count = 8; level("house", "home"); player(["front_in", "hall", "window_f", "tv_f", "tv_f", "hall", "hall", "window_f"][step]); Snd.music("home", -14); Snd.amb("room", -20); Snd.amb("wind", -24); Snd.amb("cricket", -34)
	L.things.hall_clock.show_time(20 * 60 + 40); L.things.hall_clock.rate = 1.0 / 60; L.things.bed_clock.show_time(20 * 60 + 40); L.gain("bed", .9)
	if step > 1: L.casement(false, .01); embers("kanoun")
	if step > 0 and step < 4: _keys("keys")
	for r in on: var i := act("sw_" + {"salon": "salon", "kit": "kit", "bath": "bath", "hall": "hall"}[r], "p_off", _switch.bind(r), "", 1.7); i.name = "sw_" + r
	evs = [ev(3, "ev3", "p_open", func(Q): Q.mat(Props.WOOD, Props.BROWN, .4); Q.box(Vector3.ZERO, Vector3(.28, .1, .2)); Q.mat(Props.METAL, Props.GOLD, .3); Q.box(Vector3(0, .05, .1), Vector3(.04, .03, .01))), ev(4, "ev4", "p_read", func(Q): Q.paper(Vector3.ZERO, .4, .26, Color(.95, .85, .65)))]
	for d in L.doors.values(): if d.id != "d6" and step > 0: d.toggle(true, .01)
	if step > 0: L.doors.d6.locked = true
func _keys(m: String) -> void:
	if keys: keys.queue_free()
	keys = L.prop(func(Q): Q.mat(Props.METAL, Color(1.3, 1.1, .7), .2); for i in 3: Q.at(Vector3(i * .025 - .02, .004, 0), .4 * i - .4, func(): Q.box(Vector3(0, 0, .035), Vector3(.012, .005, .07)); Q.cyl(Vector3.ZERO, .016, .005, 8)), L.at(m))
func _switch(r: String) -> void: on[r] = not on[r]; Snd.play("switch"); L.gain(r, 1.0 if on[r] else .03); L.get_node("sw_" + r).key = "p_off" if on[r] else "p_light"
func s0() -> void:
	L.doors.d6.locked = false; UI.fade(0, 2.0); await wait(1); think("201"); await use(L.doors.d6.global_position + Vector3(0, 1.25, -.1), "p_lock", "o_lock"); L.doors.d6.locked = true; Snd.play("lock"); await use("keys", "p_put", "o_keys", G.t("i_key")); _keys("keys"); Snd.play("keys"); G.item("key", false)
func s1() -> void:
	UI.fade(0, 1); think("202"); await use("window", "p_close", "o_window"); L.casement(false); Snd.play("door_close", -6); Snd.amb("wind", -38); await use("kanoun", "p_light", "o_kanoun"); G.item("coal", false); Snd.play("match"); await wait(.7); embers("kanoun"); await say("203")
func s2() -> void:
	UI.fade(0, 1); await use("fridge", "p_open", "o_food"); Snd.play("door_open", -12, 1.4); G.item("eggs"); await use("prep", "p_cut", "o_prep"); Snd.play("chop"); await wait(1.2); await use("stove", "p_cook", "o_cook")
	G.item("eggs", false); Snd.play("match"); var pan := L.prop(func(Q): Q.mat(Props.PLAIN, Color(.1, .1, .11), 0); Q.lathe(Vector3.ZERO, [[.1, 0], [.14, .04], [.13, .04], [.1, .012]], 16); Q.box(Vector3(0, .02, .2), Vector3(.03, .02, .18)); Q.mat(Props.PLAIN, Color(.75, .14, .05), 0); Q.cyl(Vector3(0, .012, 0), .115, .014, 14); for i in 3: Q.mat(Props.PLAIN, CREAM_, 0); Q.cyl(Vector3(cos(i * 2.1) * .055, .026, sin(i * 2.1) * .055), .034, .005, 9); Q.mat(Props.PLAIN, Color(1, .7, .1), 0); Q.ball(Vector3(cos(i * 2.1) * .055, .032, sin(i * 2.1) * .055), Vector3(.014, .009, .014), 7, 5), L.at("stove"))
	var z := Snd.loop3d("sizzle", L.pos("stove"), -4); think("204"); await wait(5); z.queue_free(); await use("stove", "p_take", "", "", 2.0); pan.global_position = L.pos("eat"); pan.reprobe(); Snd.play("click"); await use("eat", "p_eat", "o_eat"); freeze(L.pos("eat")); await UI.fade(1, .8); await wait(.8); Snd.play("click"); UI.fade(0, 1.2); unfreeze(); await say("205")
const CREAM_ := Color(.96, .94, .88)
func tv(v: bool, c := Color(.55, .7, 1)) -> void:
	if not tvs: tvs = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.58, .42); tvs.mesh = q; tvs.transform = L.at("tv").translated_local(Vector3(0, 0, .004)); L.add_child(tvs); tvl = omni(L.at("tv").translated_local(Vector3(0, .1, .6)).origin, c, .9, 4.5); var m := ShaderMaterial.new(); m.shader = load("res://assets/tv.gdshader"); tvs.material_override = m
	tvs.visible = v; tvl.visible = v; tvs.material_override.set_shader_parameter("tint", Vector3(c.r, c.g, c.b)); tvl.light_color = c
func s3() -> void:
	UI.fade(0, 1); await use("tv", "p_light", "o_tv", "", 2.4); Snd.play("switch"); tv(true); var a := Snd.loop3d("tvtalk", L.pos("tv"), -2, 12); await say("206"); await say("207"); tvs.material_override.set_shader_parameter("noise", .5); await say("208"); tvs.material_override.set_shader_parameter("noise", 1.0); a.stream = Snd.stream("sfx/static_loop"); if not G.bot: a.play()
	await wait(1.6); a.queue_free(); tv(false); Snd.play("switch"); Snd.music("", 0, 1.0); await L.flicker("salon", .9); await say("209"); if G.bot: for i in evs: await bot_ev(i)
func s4() -> void:
	UI.fade(0, 1); Snd.music("", 0, .5); await wait(2.5); var kn := func(): Snd.at("knock", L.at("doorstep").origin + Vector3(0, 1.3, -.6), 5, 1, 40)
	kn.call(); await wait(2); await say("210"); obj("o_knock"); await wait(1.5); kn.call(); var D: Door = L.doors.d6; await use(D.global_position + Vector3(0, 1.1, -.1), "p_open", "o_knock"); Snd.play("lock"); await wait(.5); D.locked = false; D.toggle(true); await wait(1.4); await say("211")
	if keys: keys.queue_free(); keys = null
	await use(D.global_position + Vector3(0, 1.1, -.2), "p_close"); D.toggle(false); D.locked = true; await near("keys", 1.9, "o_keys"); await say("212"); _keys("bed_chair"); obj("o_keys2"); if not G.touch: UI.toast(G.t("tut_torch"), 6)
	await use("bed_chair", "p_take", "o_keys2", G.t("i_key")); keys.queue_free(); keys = null; Snd.play("keys"); await say("213")
func s5() -> void:
	UI.fade(0, 1); var w := Snd.loop3d("water", L.pos("basin"), 2, 20); await wait(1.2); think("214"); await use("basin", "p_close", "o_tap"); w.queue_free(); Snd.play("switch", -4, .7); L.flicker("bath", 1.0); await wait(1.2)
func s6() -> void:
	UI.fade(0, 1); Snd.at("creak", L.at("window").origin, 2); think("215"); var man := Human.make(L, "man", L.at("man_far")); man.watch = P.cam; await use("window", "p_look", "o_look"); freeze(); var w := L.at("window"); var t := create_tween(); t.tween_property(P, "global_position", Vector3(w.origin.x, P.global_position.y, w.origin.z - .55), .7); P.look_at_point(man.global_position + Vector3.UP * 1.3, 1.0); await wait(1.4); var f := create_tween(); f.tween_property(P.cam, "fov", 34.0, 2.2); Snd.amb("cricket", -60, .3); await say("216"); await wait(1.6)
	await L.flicker("street", .8, .02); man.queue_free(); scare(-14); await wait(.9); L.gain("street", 1.0); await wait(1.2); create_tween().tween_property(P.cam, "fov", 72.0, .6); unfreeze(); await say("217")
func s7() -> void:
	UI.fade(0, 1); obj("o_lights"); if G.bot: for r in on: if on[r]: await bot_use(L.get_node("sw_" + r))
	await until(func(): return not (on.salon or on.kit or on.bath or on.hall)); Snd.at("creak_long", L.pos("hall"), -4); await use("bed", "p_sleep", "o_sleep"); freeze(); L.gain("bed", .05); Snd.play("switch"); await say("218"); await UI.fade(1, 2.5); await wait(1.2); next()
