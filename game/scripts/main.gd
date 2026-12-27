extends Node3D
var chap: Chapter; var level: Level; var menu_cam: Camera3D; var mt := 0.0; var token := 0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; var a := OS.get_cmdline_user_args()
	if a.size() and a[0].begins_with("--test"): add_child(load("res://tests/runner.gd").new()); return
	menu(true)
func clear() -> void:
	token += 1; get_tree().paused = false; UI.sub_box.visible = false; UI.l_center.modulate.a = 0; UI.haze.color.a = 0; UI.objective("")
	if chap: chap.alive = false; chap.queue_free(); chap = null
	if is_instance_valid(level): level.queue_free(); level = null
	if is_instance_valid(G.player): G.player.queue_free()
	if is_instance_valid(menu_cam): menu_cam.queue_free()
	G.player = null; Snd.amb_stop()
func set_level(n: String) -> Level:
	if is_instance_valid(level): remove_child(level); level.queue_free()
	level = Level.new(); add_child(level); level.process_mode = Node.PROCESS_MODE_PAUSABLE; return level.load_level(n)
func menu(first := false) -> void:
	await UI.fade(1.0, .01 if first else .6); clear(); var l := set_level("hara_night"); l.mood(Moods.M.menu); menu_cam = Camera3D.new(); add_child(menu_cam); menu_cam.fov = 48; menu_cam.current = true
	var o := l.pos("sit2") + Vector3(-.6, .737, .17); var h := l.prop(func(P): P.chechia(Color(.05, .045, .055), 1.3), Transform3D(Basis.from_euler(Vector3(-.10, .3, .08)), o)); h.material_override.set_shader_parameter("boost", 2.0); h.material_override.set_shader_parameter("probe", Vector3(.34, .28, .25))
	var li := OmniLight3D.new(); li.light_color = Color(1, .7, .4); li.light_energy = 1.0; li.omni_range = 3.2; li.position = o + Vector3(-.5, .9, .9); l.add_child(li); li.name = "Key"
	menu_cam.set_meta("o", o); var man := l.pos("man_meet"); man.x = o.x - 4.0; menu_cam.set_meta("m", man); mt = 0; dip = 0; Snd.music("menu", -8); Snd.amb("wind", -16); _menu_cam(0); UI.fade(0.0, 2.2); UI.title_menu(self); _visitor(l, man)
## the man stands in the lit passage, and is gone or back whenever the light falters
func _visitor(l: Level, at: Vector3) -> void:
	var h := Human.make(l, "man", Transform3D(Basis(Vector3.UP, PI / 2), at)); h.watch = menu_cam; var my := token
	while my == token:
		await get_tree().create_timer(13.0 if h.visible else 7.0).timeout
		if my != token or not is_instance_valid(h): return
		dip = 1.0; await get_tree().create_timer(.6).timeout
		if my == token and is_instance_valid(h): h.visible = not h.visible
var dip := 0.0
func _menu_cam(d: float) -> void:
	mt += d; dip = move_toward(dip, 0, d * .8); var o: Vector3 = menu_cam.get_meta("o"); var m: Vector3 = menu_cam.get_meta("m"); var wide := minf(1.0, get_viewport().get_visible_rect().size.aspect() / 1.78)
	menu_cam.position = o + Vector3(1.45 + sin(mt * .13) * .06, .42 + sin(mt * .17) * .03, .30 + sin(mt * .1) * .08); var aim := m + Vector3(0, 1.15, -.55 * wide); if not G.rtl(): aim = o + (o - menu_cam.position) * Vector3(2, 0, 2) + Vector3(0, .35, .5 * wide) # words on the free side
	menu_cam.look_at(aim); var li: OmniLight3D = level.get_node_or_null("Key"); if li: li.light_energy = (1.0 + (0.0 if G.set.flash else sin(mt * 7.3) * sin(mt * 3.1) * .12)) * (1.0 - .8 * sin(dip * PI))
	UI.haze.color = Color(0, 0, 0, .8 * sin(dip * PI))
func _process(d: float) -> void: if is_instance_valid(menu_cam) and is_instance_valid(level): _menu_cam(d)
func start(c: int, step := 0) -> void:
	UI.close_modal(); UI.menu_open = ""; await UI.fade(1.0, .8); clear(); Snd.music("", 0, 1.0); var my := token; UI.hud.visible = true; UI.mouse(false)
	if step == 0 and not G.quick: await UI.card(c); if my != token: return
	chap = load("res://levels/chapter%d.gd" % c).new(); chap.main = self; chap.num = c; add_child(chap); chap.process_mode = Node.PROCESS_MODE_PAUSABLE; chap.begin(step)
func ending(n: int) -> void:
	var my := token; if not n in G.save.endings: G.save.endings.append(n)
	G.checkpoint(6, 0); await UI.fade(1.0, 2.0); if my != token: return
	Snd.music("end" if n != 2 else "menu"); UI.hud.visible = false; await UI.center(G.t("e%d" % n), 4.0, UI.f_t, 50); if n < 3: await UI.center(G.t("e_hint%d" % n), 4.0)
	await UI.center(G.t("credits_t"), 7.0, null, 22); if my == token and not G.bot: menu()
	if G.bot: G.set_meta("ended", n)
func _unhandled_input(e: InputEvent) -> void:
	if UI.menu_open == "main" or not is_instance_valid(chap): return
	if G.is_key(e, "pause"):
		if UI.menu_open == "pause": UI.menu_open = ""; get_tree().paused = false; UI.done()
		elif UI.menu_open == "bag": UI.menu_open = ""; UI.done()
		else: UI.pause(self)
	elif G.is_key(e, "bag"):
		if UI.menu_open == "bag": UI.menu_open = ""; UI.done()
		else: UI.bag(); UI.show_obj()
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(chap) and not UI.modal and not G.bot and UI.menu_open == "": UI.pause(self)
	if w == NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(chap) and not UI.modal: UI.pause(self)
