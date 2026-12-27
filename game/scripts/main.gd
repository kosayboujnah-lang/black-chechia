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
	var s := l.at("man_meet"); var o := s.origin + Vector3(.2, 0, .1)
	l.prop(func(P): P.chair(Props.BROWN), Transform3D(Basis(Vector3.UP, .5), o)); l.prop(func(P): P.chechia(Color(.035, .032, .04), 1.35), Transform3D(Basis.from_euler(Vector3(-.12, .3, .1)), o + Vector3(0, .465, 0)))
	var li := OmniLight3D.new(); li.light_color = Color(1, .7, .4); li.light_energy = 1.6; li.omni_range = 4; li.position = o + Vector3(.7, 1.7, .9); l.add_child(li); li.name = "Key"
	menu_cam.set_meta("o", o); menu_cam.set_meta("d", s.basis.z); mt = 0; Snd.music("menu", -8); Snd.amb("wind", -16); _menu_cam(0); UI.fade(0.0, 2.2); UI.title_menu(self)
func _menu_cam(d: float) -> void:
	mt += d; var o: Vector3 = menu_cam.get_meta("o"); var z: Vector3 = menu_cam.get_meta("d"); var r := Vector3(z.z, 0, -z.x); var k := (1.0 if G.rtl() else -1.0) * minf(1.0, get_viewport().get_visible_rect().size.aspect() / 1.78) # hat opposite the buttons
	menu_cam.position = o + z * (2.7 + sin(mt * .13) * .25) + r * (.5 + sin(mt * .1) * .22) + Vector3(0, .95 + sin(mt * .17) * .05, 0); menu_cam.look_at(o + Vector3(0, .62, 0) + r * .45 * k); var li: OmniLight3D = level.get_node_or_null("Key"); if li: li.light_energy = 1.5 + sin(mt * 2.1) * .1 + (0.0 if G.set.flash else sin(mt * 7.3) * sin(mt * 3.1) * .22)
func _process(d: float) -> void: if is_instance_valid(menu_cam) and is_instance_valid(level): _menu_cam(d)
func start(c: int, step := 0) -> void:
	UI.close_modal(); UI.menu_open = ""; await UI.fade(1.0, .8); clear(); Snd.music("", 0, 1.0); var my := token; UI.hud.visible = true; UI.mouse(false)
	if step == 0 and not G.quick: await UI.center("%s %d\n%s" % [G.t("chapter"), c, G.t("c%d" % c)], 1.8, UI.f_t, 46); if my != token: return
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
