extends CanvasLayer
## Whole interface, built in code: HUD, dialogue, menus, settings, puzzles, touch controls.
signal picked(v)
signal adv
var root := Control.new(); var hud := Control.new(); var modal := false; var modal_node: Control
var f_ui: Font; var f_t: Font; var theme_: Theme
var l_prompt: Label; var dot: Panel; var l_obj: Label; var obj_box: PanelContainer; var l_toast: Label; var sub_box: PanelContainer; var l_name: Label; var l_sub: Label; var l_sub2: Label; var fader: ColorRect; var l_center: Label; var vig: TextureRect; var haze: ColorRect
var stick := Vector2.ZERO; var look := Vector2.ZERO; var t_run := false; var t_crouch := false; var touch_ui: Control; var stick_id := -1; var look_id := -1; var stick_o := Vector2.ZERO; var look_p := Vector2.ZERO; var knob: Panel; var base: Panel
var obj_key := ""; var rebinding := ""; var speaking: Human; var menu_open := ""
const GOLD := Color(.93, .78, .48); const INK := Color(.05, .045, .05, .9); const CREAM := Color(.96, .92, .84)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; layer = 10
	var fv := FontVariation.new(); fv.base_font = load("res://assets/fonts/Cairo.ttf"); fv.variation_opentype = {"wght": 560}; f_ui = fv; f_t = load("res://assets/fonts/ArefRuqaa-Bold.ttf")
	theme_ = Theme.new(); theme_.default_font = f_ui; theme_.default_font_size = 22
	var sb := func(c: Color, b := Color.TRANSPARENT, m := 14) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.border_color = b; s.set_border_width_all(1 if b.a > 0 else 0); s.set_corner_radius_all(4); s.content_margin_left = m; s.content_margin_right = m; s.content_margin_top = 8; s.content_margin_bottom = 8; return s
	theme_.set_stylebox("normal", "Button", sb.call(Color(.1, .09, .09, .72), Color(.93, .78, .48, .18))); theme_.set_stylebox("hover", "Button", sb.call(Color(.2, .15, .1, .92), GOLD)); theme_.set_stylebox("pressed", "Button", sb.call(Color(.3, .2, .1, .95), GOLD)); theme_.set_stylebox("focus", "Button", sb.call(Color(0, 0, 0, 0), GOLD)); theme_.set_stylebox("disabled", "Button", sb.call(Color(.08, .08, .08, .5)))
	theme_.set_color("font_color", "Button", CREAM); theme_.set_color("font_hover_color", "Button", GOLD); theme_.set_color("font_disabled_color", "Button", Color(.5, .48, .45)); theme_.set_color("font_color", "Label", CREAM); theme_.set_stylebox("panel", "PanelContainer", sb.call(INK, Color(.93, .78, .48, .25), 24))
	root.theme = theme_; root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	haze = ColorRect.new(); haze.color = Color(.35, .3, .26, 0); _full(haze, root)
	vig = TextureRect.new(); var g := GradientTexture2D.new(); g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(.5, .5); g.fill_to = Vector2(1.08, .5); g.width = 128; g.height = 128; g.gradient = Gradient.new(); g.gradient.set_color(0, Color(0, 0, 0, 0)); g.gradient.set_color(1, Color(0, 0, 0, .55)); g.gradient.set_offset(0, .55); vig.texture = g; vig.stretch_mode = TextureRect.STRETCH_SCALE; vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _full(vig, root)
	_full(hud, root); touch_ui = Control.new(); _full(touch_ui, hud); _build_touch()
	dot = Panel.new(); var ds := StyleBoxFlat.new(); ds.bg_color = Color(1, 1, 1, .55); ds.set_corner_radius_all(4); dot.add_theme_stylebox_override("panel", ds); dot.size = Vector2(5, 5); dot.set_anchors_preset(Control.PRESET_CENTER); dot.position -= Vector2(2.5, 2.5); dot.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(dot)
	l_prompt = _label("", 23, CREAM); _anchor(l_prompt, hud, .5, .6, 600, 40)
	obj_box = PanelContainer.new(); obj_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; l_obj = _label("", 21, CREAM); l_obj.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; obj_box.add_child(l_obj); obj_box.set_anchors_preset(Control.PRESET_CENTER_TOP); obj_box.grow_horizontal = Control.GROW_DIRECTION_BOTH; obj_box.offset_top = 22; hud.add_child(obj_box); obj_box.modulate.a = 0
	l_toast = _label("", 21, GOLD); _anchor(l_toast, hud, .5, .2, 900, 40); l_toast.modulate.a = 0
	sub_box = PanelContainer.new(); sub_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); sub_box.add_child(v); l_name = _label("", 18, GOLD); l_sub = _label("", 26, CREAM); l_sub2 = _label("", 18, Color(.78, .75, .7)); for l in [l_name, l_sub, l_sub2]: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 780; v.add_child(l)
	sub_box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); sub_box.grow_horizontal = Control.GROW_DIRECTION_BOTH; sub_box.grow_vertical = Control.GROW_DIRECTION_BEGIN; sub_box.offset_bottom = -34; root.add_child(sub_box); sub_box.visible = false
	fader = ColorRect.new(); fader.color = Color(0, 0, 0, 1); _full(fader, root); l_center = _label("", 34, CREAM); l_center.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _anchor(l_center, root, .5, .5, 900, 240); l_center.modulate.a = 0
	hud.visible = false; root.move_child(sub_box, -1); G.settings_changed.connect(_refresh); _refresh()

func _refresh() -> void: touch_ui.visible = G.touch; root.layout_direction = Control.LAYOUT_DIRECTION_RTL if G.rtl() else Control.LAYOUT_DIRECTION_LTR; if obj_key != "": l_obj.text = G.t(obj_key)
func _full(c: Control, p: Control) -> void: c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(c)
func _label(s: String, sz: int, c: Color) -> Label: var l := Label.new(); l.text = s; l.text_direction = Control.TEXT_DIRECTION_INHERITED; l.add_theme_font_size_override("font_size", sz); l.add_theme_color_override("font_color", c); l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .8)); l.add_theme_constant_override("shadow_offset_y", 2); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
func _anchor(c: Control, p: Control, ax: float, ay: float, w: float, h: float) -> void: c.anchor_left = ax; c.anchor_right = ax; c.anchor_top = ay; c.anchor_bottom = ay; c.offset_left = -w / 2; c.offset_right = w / 2; c.offset_top = -h / 2; c.offset_bottom = h / 2; p.add_child(c)

# ---------- HUD ----------
func prompt(s: String) -> void:
	l_prompt.text = s if G.touch or s == "" else "[%s]  %s" % [OS.get_keycode_string(G.set.keys.use), s]; dot.modulate = GOLD if s != "" else Color.WHITE; dot.scale = Vector2.ONE * (1.6 if s != "" else 1.0)
func pulse() -> void: pass
func objective(k: String) -> void:
	obj_key = k; if k == "": 
		if _ot: _ot.kill()
		obj_box.modulate.a = 0; return
	l_obj.text = G.t(k); show_obj(); if not G.quick: Snd.play("paper", -16)
var _ot: Tween
func show_obj() -> void:
	if obj_key == "": return
	if _ot: _ot.kill()
	_ot = create_tween(); _ot.tween_property(obj_box, "modulate:a", 1.0, .5); _ot.tween_interval(6.5); _ot.tween_property(obj_box, "modulate:a", .38, 1.2)
var _tt: Tween
func toast(s: String, sec := 2.4) -> void:
	l_toast.text = s; if _tt: _tt.kill()
	_tt = create_tween(); _tt.tween_property(l_toast, "modulate:a", 1.0, .3); _tt.tween_interval(sec); _tt.tween_property(l_toast, "modulate:a", 0.0, .8)
func say(id: String, who: Human = null, hold := 0.0) -> void:
	var L: Dictionary = G.lines[id]; var tn: String = L.t[0]; var k: String = L.who
	if who and is_instance_valid(who): who.talking = 1.0
	if G.quick:
		if OS.get_cmdline_user_args().has("say"): print("   say ", id)
		await get_tree().process_frame
		if is_instance_valid(who): who.talking = 0
		return
	l_name.text = G.t("n_" + ("M2" if k == "M" and G.flag("named") else ("K1" if id == "119" else k))); l_sub.text = tn if G.set.lang == 0 or G.set.subs == 2 or G.set.subs == 1 else tn; var tr: String = L.t[G.set.lang] if G.set.lang > 0 and G.set.subs == 2 else ""
	if G.set.subs == 1 and G.set.lang > 1: l_sub.text = tn
	l_sub2.text = tr; l_sub2.visible = tr != ""; l_sub.add_theme_color_override("font_color", Color(.85, .87, .95) if k == "Y" else CREAM); sub_box.visible = true; sub_box.reset_size(); l_sub.visible_ratio = 0
	var n := l_sub.text.length(); var t := 0.0; var tt := n * .034; _skip = false; var stopped := false
	while t < tt + (hold if hold > 0 else 1.5 + n * .042):
		await get_tree().process_frame
		if modal and menu_open == "pause": continue
		t += get_process_delta_time(); l_sub.visible_ratio = clampf(t / tt, 0, 1)
		if t > tt and not stopped: stopped = true; if is_instance_valid(who): who.talking = 0
		if _skip:
			_skip = false
			if t < tt: t = tt
			else: break
	if is_instance_valid(who): who.talking = 0
	sub_box.visible = false
var _skip := false
func fade(a: float, t := 1.0) -> void:
	if G.quick: fader.color.a = a; await get_tree().process_frame; return
	var w := create_tween(); w.tween_property(fader, "color:a", a, t); await w.finished
func center(s: String, t := 3.0, f: Font = null, sz := 34) -> void:
	if G.quick: return
	l_center.text = s; l_center.add_theme_font_size_override("font_size", sz); if f: l_center.add_theme_font_override("font", f)
	else: l_center.remove_theme_font_override("font")
	var w := create_tween(); w.tween_property(l_center, "modulate:a", 1.0, .9); w.tween_interval(t); w.tween_property(l_center, "modulate:a", 0.0, .9); await w.finished

# ---------- modal plumbing ----------
func mouse(free: bool) -> void:
	if G.bot: return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if free or G.touch or menu_open == "main" else Input.MOUSE_MODE_CAPTURED
func open(title := "", w := 760.0, dim := .72) -> VBoxContainer:
	close_modal(); modal = true; stick = Vector2.ZERO; mouse(true); var bg := ColorRect.new(); bg.color = Color(0, 0, 0, dim); bg.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(bg); modal_node = bg; var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); bg.add_child(c); var p := PanelContainer.new(); p.custom_minimum_size.x = w; c.add_child(p); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); p.add_child(v)
	if title != "": var l := _label(title, 32, GOLD); l.add_theme_font_override("font", f_t); v.add_child(l)
	return v
func _auto(v) -> void: ## film mode answers for the player after a moment
	if not G.film: return
	var n := modal_node; await get_tree().create_timer(2.4).timeout
	if n == modal_node: picked.emit(v)
func close_modal() -> void:
	if modal_node: modal_node.queue_free(); modal_node = null
	modal = false
func done() -> void: close_modal(); mouse(false)
func btn(s: String, f: Callable, p: Control, foc := false) -> Button:
	var b := Button.new(); b.text = s; b.custom_minimum_size.y = 50; b.pressed.connect(func(): Snd.play("click", -8); f.call()); p.add_child(b)
	if foc: b.grab_focus.call_deferred()
	return b
func choose(opts: Array, right := 0) -> int:
	if G.quick:
		await get_tree().process_frame
		return right
	var v := open("", 720, .25); var i := 0
	for o in opts: var k := i; btn(G.t(o), func(): picked.emit(k), v, i == 0); i += 1
	_auto(right); var r = await picked; done(); return r
func ask(q: String) -> bool:
	var v := open("", 700); var l := _label(q, 24, CREAM); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l); var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 20); v.add_child(h); for k in [["yes", true], ["no", false]]: var b := btn(G.t(k[0]), func(): picked.emit(k[1]), h, not k[1]); b.custom_minimum_size.x = 160
	var r = await picked; close_modal(); return r
func read(title: String, body: String) -> void:
	if G.quick: await get_tree().process_frame; return
	Snd.play("paper", -6); var v := open("", 700, .6); var p: PanelContainer = v.get_parent(); var s := StyleBoxFlat.new(); s.bg_color = Color(.87, .8, .66); s.set_content_margin_all(34); s.shadow_color = Color(0, 0, 0, .6); s.shadow_size = 18; p.add_theme_stylebox_override("panel", s); var a := _label(title, 32, Color(.35, .12, .08)); a.add_theme_font_override("font", f_t); a.add_theme_color_override("font_shadow_color", Color.TRANSPARENT); v.add_child(a)
	var b := _label(body, 24, Color(.16, .12, .1)); b.add_theme_color_override("font_shadow_color", Color.TRANSPARENT); b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.custom_minimum_size.x = 620; v.add_child(b); btn(G.t("close"), func(): picked.emit(0), v, true); _auto(0); await picked; done()
func evidence(i: int) -> void:
	var fresh := not G.has_ev(i); G.add_ev(i); if not G.quick: Snd.play("found", -8)
	await read(G.t("ev%d_t" % i), G.t("ev%d" % i)); if fresh: toast("%s  (%d/%d)" % [G.t("found"), G.save.ev.size(), G.EVIDENCE])
func clock_puzzle(ans: int) -> int:
	if G.quick: await get_tree().process_frame; return ans
	var st := [6, 5]; var v := open(G.t("clock_t"), 560); var f := ClockFace.new(); f.custom_minimum_size = Vector2(280, 280); v.add_child(f); var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 14); v.add_child(h); var up := func(): f.hh = st[0]; f.mm = st[1] * 5; f.queue_redraw(); Snd.play("tick", -6)
	for k in 2: var b := VBoxContainer.new(); h.add_child(b); b.add_child(_label(G.t("hour" if k == 0 else "minute"), 20, GOLD)); var r := HBoxContainer.new(); b.add_child(r); for s in [-1, 1]: var x := btn("−" if s < 0 else "+", func(): st[k] = posmod(st[k] + s, 12); up.call(), r); x.custom_minimum_size.x = 90
	up.call(); var r2 := HBoxContainer.new(); r2.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(r2); btn(G.t("ok"), func(): picked.emit(st[0] * 60 + st[1] * 5), r2, true).custom_minimum_size.x = 170; btn(G.t("back"), func(): picked.emit(-1), r2).custom_minimum_size.x = 170; _auto(ans); var r = await picked; done(); return r
class ClockFace extends Control:
	var hh := 6; var mm := 25
	func _draw() -> void:
		var c := size / 2; var R := 132.0; draw_circle(c, R, Color(.9, .84, .7)); draw_arc(c, R, 0, TAU, 64, Color(.35, .22, .12), 9, true)
		for i in 12: var a := TAU * i / 12; var d := Vector2(sin(a), -cos(a)); draw_line(c + d * R * .8, c + d * R * .92, Color(.15, .1, .08), 5 if i % 3 == 0 else 2, true)
		var a := TAU * (hh + mm / 60.0) / 12; var b := TAU * mm / 60.0; draw_line(c, c + Vector2(sin(a), -cos(a)) * R * .5, Color(.1, .07, .06), 8, true); draw_line(c, c + Vector2(sin(b), -cos(b)) * R * .78, Color(.1, .07, .06), 4, true); draw_circle(c, 7, Color(.4, .1, .08))
func code(ans: String, title: String) -> String:
	if G.quick: await get_tree().process_frame; return ans
	var st := [0, 0, 0, 0]; var v := open(title, 560); var h := HBoxContainer.new(); h.layout_direction = Control.LAYOUT_DIRECTION_LTR; h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 14); v.add_child(h)
	for i in 4: var b := VBoxContainer.new(); h.add_child(b); var l := _label("0", 54, CREAM); btn("▲", func(): st[i] = (st[i] + 1) % 10; l.text = str(st[i]), b).custom_minimum_size.x = 84; b.add_child(l); btn("▼", func(): st[i] = posmod(st[i] - 1, 10); l.text = str(st[i]), b)
	var r2 := HBoxContainer.new(); r2.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(r2); btn(G.t("ok"), func(): picked.emit("".join(st.map(func(x): return str(x)))), r2, true).custom_minimum_size.x = 170; btn(G.t("back"), func(): picked.emit(""), r2).custom_minimum_size.x = 170; _auto(ans); var r = await picked; done(); return r
class Sym extends Button:
	var k := 0
	func _draw() -> void: UI.draw_sym(self, k, size / 2 - Vector2(0, 8), minf(size.x, size.y) * .3, UI.GOLD)
func draw_sym(c: CanvasItem, k: int, o: Vector2, r: float, col: Color) -> void:
	var P := PackedVector2Array()
	match k:
		0: for i in 21: var a := lerpf(.7, TAU - .7, i / 20.0); P.append(o + Vector2(cos(a), sin(a)) * r)
		1: for i in 25: var a := TAU * i / 24.0; P.append(o + Vector2(sin(a) * r, sin(a * 2) * r * .42 * (1.0 if cos(a) > 0 or true else 0.0)))
		2:
			P = PackedVector2Array([o + Vector2(-.45, 1) * r, o + Vector2(-.5, .1) * r, o + Vector2(-.95, -.15) * r, o + Vector2(-.75, -.3) * r, o + Vector2(-.45, -.15) * r, o + Vector2(-.42, -.8) * r, o + Vector2(-.18, -.8) * r, o + Vector2(-.12, -.2) * r, o + Vector2(-.12, -1) * r, o + Vector2(.12, -1) * r, o + Vector2(.12, -.2) * r, o + Vector2(.18, -.8) * r, o + Vector2(.42, -.8) * r, o + Vector2(.45, -.15) * r, o + Vector2(.75, -.3) * r, o + Vector2(.95, -.15) * r, o + Vector2(.5, .1) * r, o + Vector2(.45, 1) * r, o + Vector2(-.45, 1) * r])
			c.draw_circle(o + Vector2(0, .35) * r, r * .16, col)
		3: for i in 17: var a := TAU * i / 16.0; P.append(o + Vector2(sin(a), -cos(a)) * r * (1.0 if i % 2 == 0 else .62))
		4: c.draw_arc(o - Vector2(r * .55, 0), r * .38, 0, TAU, 24, col, 4, true); P = PackedVector2Array([o - Vector2(r * .17, 0), o + Vector2(r, 0), o + Vector2(r, r * .4), o + Vector2(r * .72, r * .4), o + Vector2(r * .72, 0), o + Vector2(r * .45, 0), o + Vector2(r * .45, r * .3)])
	if k == 0: for i in 21: var a := lerpf(TAU - .95, .95, i / 20.0); P.append(o + Vector2(.36, 0) * r + Vector2(cos(a), sin(a)) * r * .78)
	c.draw_polyline(P, col, 4, true)
func symbols(ans: Array) -> Array:
	if G.quick: await get_tree().process_frame; return ans
	var got := []; var v := open(G.t("sym_t"), 760); var lab := _label("· · · · ·", 26, GOLD); v.add_child(lab); var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 12); v.add_child(h)
	for k in [2, 4, 0, 3, 1]:
		var b := Sym.new(); b.k = k; b.custom_minimum_size = Vector2(128, 140); b.text = G.t("s%d" % k); b.vertical_icon_alignment = VERTICAL_ALIGNMENT_BOTTOM; b.add_theme_font_size_override("font_size", 18); b.clip_text = false; b.alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_theme_constant_override("line_spacing", 0); b.text = "\n\n\n" + b.text; h.add_child(b)
		b.pressed.connect(func(): Snd.play("lock", -8); got.append(k); b.disabled = true; lab.text = "  ".join(got.map(func(x): return G.t("s%d" % x))); if got.size() == 5: picked.emit(got))
	btn(G.t("back"), func(): picked.emit([]), v); _auto(ans); var r = await picked; done(); return r
func bag() -> void:
	if modal: return
	menu_open = "bag"; var v := open(G.t("bag"), 900); v.add_child(_label(G.t(obj_key) if obj_key != "" else "", 22, GOLD)); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 24); v.add_child(h); var a := VBoxContainer.new(); a.custom_minimum_size.x = 250; h.add_child(a); a.add_child(_label(G.t("items"), 24, GOLD)); for i in G.save.items: a.add_child(_label(G.t("i_" + i), 21, CREAM))
	if G.save.items.is_empty(): a.add_child(_label(G.t("empty"), 19, Color(.6, .58, .55)))
	var b := VBoxContainer.new(); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(b); b.add_child(_label("%s  %d/%d" % [G.t("evidence"), G.save.ev.size(), G.EVIDENCE], 24, GOLD)); var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(560, 330); b.add_child(sc); var g := GridContainer.new(); g.columns = 2; g.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(g)
	for i in range(1, G.EVIDENCE + 1): var x := btn(G.t("ev%d_t" % i) if G.has_ev(i) else "؟" if G.rtl() else "?", func(): menu_open = ""; await read(G.t("ev%d_t" % i), G.t("ev%d" % i)); bag(), g); x.disabled = not G.has_ev(i); x.custom_minimum_size = Vector2(265, 44); x.add_theme_font_size_override("font_size", 19)
	btn(G.t("close"), func(): menu_open = ""; done(), v, true)

# ---------- menus ----------
func title_menu(main: Node) -> void:
	var fresh := menu_open != "main"; menu_open = "main"; close_modal(); modal = true; mouse(true); hud.visible = false; var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(c); modal_node = c; var rtl := G.rtl()
	var sh := TextureRect.new(); var gt := GradientTexture2D.new(); gt.gradient = Gradient.new(); gt.gradient.colors = PackedColorArray([Color(.02, .013, .01, .94), Color(.02, .013, .01, .72), Color(.02, .013, .01, 0)]); gt.gradient.offsets = PackedFloat32Array([0, .4, 1]); gt.width = 256; gt.height = 4; sh.texture = gt; sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sh.flip_h = rtl; sh.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(sh)
	sh.anchor_left = 0; sh.anchor_right = .62; sh.anchor_bottom = 1
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); v.anchor_top = .5; v.anchor_bottom = .5; v.grow_vertical = Control.GROW_DIRECTION_BOTH; v.custom_minimum_size.x = 380; v.layout_direction = root.layout_direction; v.anchor_left = .07; v.anchor_right = .07; c.add_child(v); var all := []
	var t := _label(G.t("title"), 92 if rtl else 58, CREAM); t.add_theme_font_override("font", f_t); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(t); all.append(t)
	var s := _label(G.t("tagline"), 20, Color(.80, .72, .60)); s.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(s); all.append(s); var sp := Control.new(); sp.custom_minimum_size.y = 26; v.add_child(sp)
	var L := []; if G.save.started: L.append(["continue", func(): main.start(G.save.chapter, G.save.step)])
	L.append_array([["new", func(): if not G.save.started or await ask(G.t("overwrite")): look_page(G.t("lk_go"), func(): G.new_game(); main.start(1, 0))
	else: title_menu(main)], ["chapters", func(): chapters(main)], ["look", func(): look_page(G.t("lk_ok"), func(): title_menu(main))], ["settings", func(): settings(func(): title_menu(main))]])
	var first := true
	for l in L:
		var b := btn(G.t(l[0]), l[1], v, first); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size.y = 52; plain(b, 31 if first else 26, rtl); all.append(b); first = false
		if l[0] == "continue": b.text += "   ·   %d. %s" % [G.save.chapter, G.t("c%d" % G.save.chapter)]
	var gap := Control.new(); gap.custom_minimum_size.y = 18; v.add_child(gap); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 6); v.add_child(h); all.append(h)
	var S := [["about", func(): info("about", "about_t", main)], ["credits", func(): info("credits", "credits_t", main)]]; if not OS.has_feature("web"): S.append(["quit", func(): get_tree().quit()])
	for l in S: var b := btn(G.t(l[0]), l[1], h); b.custom_minimum_size.y = 46; plain(b, 18, rtl)
	var ver := _label("Kosay Studio   v" + G.VERSION, 15, Color(.62, .56, .48)); ver.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); ver.position += Vector2(16, -34); c.add_child(ver)
	if fresh and not G.quick:
		for i in all.size(): all[i].modulate.a = 0; var w: Tween = all[i].create_tween(); w.tween_interval(.9 + i * .13 + (.5 if i else 0.0)); w.tween_property(all[i], "modulate:a", 1.0, 1.4 if i == 0 else .5)
## a menu entry without a box: a gold bar marks the one you are on
func plain(b: Button, sz: int, rtl: bool) -> void:
	b.add_theme_font_size_override("font_size", sz); var off := StyleBoxEmpty.new(); var on := StyleBoxFlat.new(); on.bg_color = Color(.89, .66, .33, .10)
	for st in [off, on]: st.content_margin_left = 16; st.content_margin_right = 16
	if rtl: on.border_width_right = 4
	else: on.border_width_left = 4
	on.border_color = GOLD; b.add_theme_stylebox_override("normal", off)
	for k in ["hover", "focus", "pressed", "hover_pressed"]: b.add_theme_stylebox_override(k, on)
	b.add_theme_color_override("font_color", Color(.87, .81, .71)); b.add_theme_color_override("font_focus_color", Color.WHITE); b.add_theme_color_override("font_hover_color", Color.WHITE)
## chapter opening: a still of the place, its name and a hint; a tap or a key skips it
func card(n: int) -> void:
	if G.quick: return
	var c := Control.new(); _full(c, root); c.modulate.a = 0; var im := TextureRect.new(); im.texture = load("res://assets/cards/%d.jpg" % n); im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; _full(im, c); im.modulate = Color(.62, .58, .55); im.pivot_offset = root.size / 2
	var sh := TextureRect.new(); var gt := GradientTexture2D.new(); gt.gradient = Gradient.new(); gt.gradient.colors = PackedColorArray([Color(0, 0, 0, .1), Color(0, 0, 0, .95)]); gt.gradient.offsets = PackedFloat32Array([.25, 1]); gt.fill_to = Vector2(0, 1); gt.width = 4; gt.height = 256; sh.texture = gt; sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _full(sh, c)
	var a := _label("%s %d" % [G.t("chapter"), n], 24, GOLD); _anchor(a, c, .5, .66, 900, 40); var b := _label(G.t("c%d" % n), 78, CREAM); b.add_theme_font_override("font", f_t); _anchor(b, c, .5, .77, 1000, 120); var tip := _label(G.t("tip%d" % n), 20, Color(.80, .74, .65)); _anchor(tip, c, .5, .90, 1000, 40)
	for l in [a, b, tip]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_skip = false; carding = true; var t := 0.0; var T := 4.2
	while t < T and is_instance_valid(c):
		if _skip: _skip = false; T = minf(T, t + .5)
		im.scale = Vector2.ONE * (1.03 + t * .012); c.modulate.a = clampf(minf(t / .9, (T - t) / .5), 0, 1); await get_tree().process_frame; t += get_process_delta_time()
	carding = false; if is_instance_valid(c): c.queue_free()
var carding := false
func info(a: String, b: String, main: Node) -> void: var v := open(G.t(a), 860); var l := _label(G.t(b), 21, CREAM); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 800; v.add_child(l); btn(G.t("back"), func(): title_menu(main), v, true)
func chapters(main: Node) -> void:
	var v := open(G.t("chapters"), 700)
	for i in range(1, 7): var ok: bool = i <= G.save.max; var b := btn("%d.  %s" % [i, G.t("c%d" % i) if ok else G.t("locked")], func(): G.save.items = []; G.save.flags = {}; main.start(i, 0), v, i == 1); b.disabled = not ok
	btn(G.t("back"), func(): title_menu(main), v)
func pause(main: Node) -> void:
	if modal: return
	menu_open = "pause"; get_tree().paused = true; var v := open(G.t("paused"), 460); var un := func(): menu_open = ""; get_tree().paused = false; done()
	btn(G.t("resume"), un, v, true); btn(G.t("bag"), func(): un.call(); bag(), v); btn(G.t("look"), func(): look_page(G.t("lk_ok"), func(): close_modal(); pause(main)), v); btn(G.t("settings"), func(): settings(func(): close_modal(); pause(main)), v); btn(G.t("restart_cp"), func(): un.call(); main.start(G.save.chapter, G.save.step), v); btn(G.t("tomenu"), func(): un.call(); main.menu(), v)
## character page: live, turnable preview on one side, choices on the other
func look_page(done_text: String, back: Callable) -> void:
	var v := open(G.t("look"), 1120, .9); var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 22); v.add_child(hb)
	var vc := SubViewportContainer.new(); vc.custom_minimum_size = Vector2(430, 520); vc.stretch = true; hb.add_child(vc); var vp := SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.size = Vector2i(430, 520); vc.add_child(vp)
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(.20, .165, .14); env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.environment.tonemap_white = 4.0; env.environment.tonemap_exposure = 1.7; vp.add_child(env)
	var d: Dictionary = Human.LOOK.duplicate(); d.merge(G.set.look, true); var h := Human.make(vp, "me", Transform3D(Basis(Vector3.UP, .35), Vector3.ZERO)); h._uni("probe", Vector3(.80, .73, .66)); h.probe_t = 1e9; h.dress(d); var cam := Camera3D.new(); vp.add_child(cam); cam.fov = 28; cam.current = true; var near := [false]
	var aim := func(): cam.position = Vector3(0, 1.66, 1.35) if near[0] else Vector3(0, 1.05, 3.9); cam.look_at(Vector3(0, 1.60, 0) if near[0] else Vector3(0, .93, 0))
	aim.call(); vc.gui_input.connect(func(e): if e is InputEventMouseMotion and e.button_mask & 1: h.rotation.y += e.relative.x * .012)
	var b := VBoxContainer.new(); b.add_theme_constant_override("separation", 7); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hb.add_child(b); var marks := []
	var save := func(): G.set.look = d.duplicate(); G.save_settings(); h.dress(d); if is_instance_valid(G.player) and is_instance_valid(G.player.body): G.player.body.dress(d)
	var paint := func(): for m in marks: var on: bool = int(d[m[1]]) == m[2]; m[0].modulate = Color.WHITE if on or m[0].text == "" else Color(.72, .72, .72); m[0].add_theme_stylebox_override("normal", m[3 if on else 4]); m[0].add_theme_stylebox_override("hover", m[3]); m[0].add_theme_stylebox_override("focus", m[3])
	for k in ["skin", "hair", "hairc", "beard", "head", "outfit", "top", "pants"]:
		var r := HBoxContainer.new(); b.add_child(r); var l := _label(G.t("lk_" + k), 20, CREAM); l.custom_minimum_size.x = 150; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; r.add_child(l); var names: PackedStringArray = [] if k in ["skin", "hairc", "top", "pants"] else G.t("lk_%s_n" % k).split(",")
		for i in Human.ME[k].size():
			var pick := func():
				d[k] = i; near[0] = k in ["skin", "hair", "hairc", "beard", "head"]
				aim.call(); paint.call(); save.call()
			var x := btn(names[i] if names.size() else "", pick, r); x.custom_minimum_size = Vector2(0, 46); x.size_flags_horizontal = Control.SIZE_EXPAND_FILL; x.add_theme_font_size_override("font_size", 18); var on_s: StyleBox = theme_.get_stylebox("hover", "Button"); var off: StyleBox = theme_.get_stylebox("normal", "Button")
			if names.is_empty(): var c2: Color = Human.ME[k][i] * (Color(.80, .62, .50) if k == "skin" else Color.WHITE); c2.a = 1; on_s = on_s.duplicate(); off = off.duplicate(); on_s.bg_color = c2; off.bg_color = c2; on_s.set_border_width_all(3); x.tooltip_text = G.t("lk_" + k)
			marks.append([x, k, i, on_s, off])
	paint.call(); var z := HBoxContainer.new(); v.add_child(z); var go := btn(done_text, func(): save.call(); back.call(), z, true); go.size_flags_horizontal = Control.SIZE_EXPAND_FILL; go.size_flags_stretch_ratio = 2
	var dice := func():
		for k in d: d[k] = randi() % Human.ME[k].size()
		paint.call(); save.call()
	var rn := btn(G.t("lk_rand"), dice, z); rn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
func settings(back: Callable) -> void:
	var v := open(G.t("settings"), 940); var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(890, 500); v.add_child(sc); var b := VBoxContainer.new(); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(b)
	var again := func(): G.save_settings(); G.apply(); settings(back)
	var row := func(k: String) -> HBoxContainer: var h := HBoxContainer.new(); b.add_child(h); var l := _label(G.t(k), 21, CREAM); l.custom_minimum_size.x = 300; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; h.add_child(l); return h
	var pick := func(k: String, names: Array, vals: Array): var h: HBoxContainer = row.call(k); for i in names.size(): var x := btn(names[i], func(): G.set[k] = vals[i]; again.call(), h); x.custom_minimum_size.y = 42; x.size_flags_horizontal = Control.SIZE_EXPAND_FILL; x.add_theme_font_size_override("font_size", 18); if is_equal_approx(float(G.set[k]), float(vals[i])): x.add_theme_color_override("font_color", GOLD); x.add_theme_stylebox_override("normal", theme_.get_stylebox("hover", "Button"))
	pick.call("lang", G.LANG_NAMES, [0, 1, 2, 3]); pick.call("subs", [G.t("subs1"), G.t("subs2")], [1, 2]); pick.call("quality", [G.t("q0"), G.t("q1"), G.t("q2")], [0, 1, 2]); pick.call("scale", ["50%", "75%", "100%"], [.5, .75, 1.0]); pick.call("fps", ["30", "45", "60", G.t("unlimited")], [30, 45, 60, 0])
	for k in [["sens", .2, 3.0], ["music", 0.0, 1.0], ["sfx", 0.0, 1.0]]: var h: HBoxContainer = row.call({"music": "vmusic", "sfx": "vsfx"}.get(k[0], k[0])); var s := HSlider.new(); s.min_value = k[1]; s.max_value = k[2]; s.step = .05; s.value = G.set[k[0]]; s.custom_minimum_size.y = 38; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.value_changed.connect(func(x): G.set[k[0]] = x; G.apply(); G.save_settings()); h.add_child(s)
	for k in ["scares", "shake", "flash"]: var h: HBoxContainer = row.call(k); for i in 2: var on := i == 0; var x := btn(G.t("on" if on else "off"), func(): G.set[k] = on; again.call(), h); x.custom_minimum_size.y = 42; x.size_flags_horizontal = Control.SIZE_EXPAND_FILL; if G.set[k] == on: x.add_theme_color_override("font_color", GOLD); x.add_theme_stylebox_override("normal", theme_.get_stylebox("hover", "Button"))
	if not G.touch:
		b.add_child(_label(G.t("keys"), 25, GOLD)); var g := GridContainer.new(); g.columns = 4; b.add_child(g)
		for a in G.DEF_KEYS: var l := _label(G.t(a), 19, CREAM); l.custom_minimum_size.x = 200; g.add_child(l); var x := btn(OS.get_keycode_string(G.set.keys[a]), func(): pass, g); x.custom_minimum_size = Vector2(210, 40); x.pressed.connect(func(): x.text = G.t("presskey"); rebinding = a; _rb = again)
		btn(G.t("defaults"), func(): G.set.keys = G.DEF_KEYS.duplicate(); again.call(), b)
	btn(G.t("back"), back, v, true)
var _rb: Callable
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed and not G.touch: G.touch = true; _refresh(); mouse(modal) # iPads and touch laptops do not announce themselves
	elif e is InputEventKey and e.pressed and G.touch and not OS.has_feature("mobile"): G.touch = false; _refresh(); mouse(modal)
	if rebinding != "" and e is InputEventKey and e.pressed: G.set.keys[rebinding] = e.physical_keycode if e.physical_keycode else e.keycode; rebinding = ""; get_viewport().set_input_as_handled(); _rb.call(); return
	if carding and (e is InputEventKey or e is InputEventMouseButton or e is InputEventScreenTouch) and e.is_pressed(): _skip = true
	if sub_box.visible and not modal and (G.is_key(e, "use") or (not G.touch and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed and e.position.y > get_viewport().get_visible_rect().size.y * .72)): _skip = true
	if G.touch and hud.visible and not modal: _touch(e)

# ---------- touch ----------
func _build_touch() -> void:
	var mk := func(r: float, a := .16) -> Panel: var p := Panel.new(); var s := StyleBoxFlat.new(); s.bg_color = Color(1, 1, 1, a); s.border_color = Color(1, 1, 1, .4); s.set_border_width_all(2); s.set_corner_radius_all(int(r)); p.add_theme_stylebox_override("panel", s); p.size = Vector2(r, r) * 2; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; touch_ui.add_child(p); return p
	base = mk.call(82.0, .08); knob = mk.call(36.0, .28); base.visible = false; knob.visible = false; touch_ui.layout_direction = Control.LAYOUT_DIRECTION_LTR
	for b in [["use", "✋", -120, -130, 58], ["run", "»", -250, -80, 42], ["crouch", "▾", -262, -190, 42], ["torch", "☀", -120, -262, 40], ["bag", "▣", -62, 52, 34], ["pause", "Ⅱ", -146, 52, 34]]:
		var p: Panel = mk.call(float(b[4]), .2); var top: bool = b[3] > 0; p.anchor_left = 1; p.anchor_right = 1; p.anchor_top = 0 if top else 1; p.anchor_bottom = p.anchor_top; p.offset_left = b[2] - b[4]; p.offset_right = b[2] + b[4]; p.offset_top = b[3] - b[4]; p.offset_bottom = b[3] + b[4]; p.name = b[0]; p.set_meta("r", b[4]); var ic := TIcon.new(); ic.k = b[0]; ic.set_anchors_preset(Control.PRESET_FULL_RECT); ic.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(ic)
class TIcon extends Control:
	var k := ""
	func _draw() -> void:
		var c := size / 2; var r := size.x * .24; var w := Color(1, .96, .88, .95); var L := func(a: Vector2, b: Vector2): draw_line(c + a * r, c + b * r, w, 4, true)
		match k:
			"use": draw_circle(c, r * .38, w); draw_arc(c, r, 0, TAU, 32, w, 3, true)
			"run": for x in [-.7, .2]: L.call(Vector2(x, -.8), Vector2(x + .7, 0)); L.call(Vector2(x + .7, 0), Vector2(x, .8))
			"crouch": L.call(Vector2(-.8, -.3), Vector2(0, .5)); L.call(Vector2(0, .5), Vector2(.8, -.3)); L.call(Vector2(-.8, .95), Vector2(.8, .95))
			"torch": L.call(Vector2(-.9, .9), Vector2(0, 0)); draw_circle(c + Vector2(.15, -.15) * r, r * .35, w); for a in [-1.9, -.785, .3]: L.call(Vector2(.15, -.15) + Vector2(cos(a), sin(a)) * .6, Vector2(.15, -.15) + Vector2(cos(a), sin(a)) * 1.1)
			"bag": draw_rect(Rect2(c + Vector2(-.9, -.35) * r, Vector2(1.8, 1.25) * r), w, false, 3); draw_arc(c + Vector2(0, -.35) * r, r * .45, PI, TAU, 16, w, 3, true)
			"pause": L.call(Vector2(-.4, -.8), Vector2(-.4, .8)); L.call(Vector2(.4, -.8), Vector2(.4, .8))
func _touch(e: InputEvent) -> void:
	var vs := get_viewport().get_visible_rect().size
	if e is InputEventScreenTouch:
		if e.pressed:
			for b in touch_ui.get_children():
				if b.has_meta("r") and e.position.distance_to(b.global_position + b.size / 2) < b.get_meta("r") * 1.2:
					match String(b.name):
						"use": if G.player: G.player.act()
						"run": t_run = not t_run; t_crouch = false
						"crouch": t_crouch = not t_crouch; t_run = false
						"torch": if G.player: G.player.toggle_torch()
						"bag": bag()
						"pause": pause(get_tree().current_scene)
					for q in ["run", "crouch"]: touch_ui.get_node(q).modulate = GOLD if (t_run if q == "run" else t_crouch) else Color.WHITE
					return
			if e.position.x < vs.x * .42 and stick_id < 0: stick_id = e.index; stick_o = e.position; base.visible = true; knob.visible = true; base.position = e.position - base.size / 2; knob.position = e.position - knob.size / 2
			elif look_id < 0: look_id = e.index; look_p = e.position
		else:
			if e.index == stick_id: stick_id = -1; stick = Vector2.ZERO; base.visible = false; knob.visible = false
			if e.index == look_id: look_id = -1
	elif e is InputEventScreenDrag:
		if e.index == stick_id: var d: Vector2 = (e.position - stick_o).limit_length(82); stick = d / 82 if d.length() > 10 else Vector2.ZERO; knob.position = stick_o + d - knob.size / 2
		elif e.index == look_id: look += e.position - look_p; look_p = e.position
func take_look() -> Vector2: var l := look; look = Vector2.ZERO; return l
