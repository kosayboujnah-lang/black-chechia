class_name Chapter
extends Node
var main: Node; var num := 1; var L: Level; var P: Player; var alive := true; var count := 1; var busy := false
static var fails := []
func begin(step: int) -> void:
	setup(step)
	for i in range(step, count):
		G.checkpoint(num, i); await call("s%d" % i)
		if not alive or not is_inside_tree(): return
func setup(_step: int) -> void: pass
func level(n: String, mood: String) -> Level: L = main.set_level(n); L.mood(Moods.M[mood]); return L
func player(mark: String) -> Player:
	if not is_instance_valid(P): P = Player.new(); main.add_child(P); P.process_mode = Node.PROCESS_MODE_PAUSABLE
	P.place(L.at(mark)); P.active = true; P.cam.current = true; return P
func next() -> void: if alive: G.save.step = 0; main.start(num + 1, 0)
func wait(t: float) -> void:
	if G.quick: await get_tree().process_frame
	else: await get_tree().create_timer(t, false).timeout
func say(id: String, who = null, hold := 0.0) -> void: await UI.say(id, who, hold)
func think(id: String) -> void: UI.say(id) # non blocking remark
func obj(k: String) -> void: UI.objective(k)
func V(p) -> Vector3: return p if p is Vector3 else (L.pos(p) if p is String else p.global_position)
func act(p, key: String, f: Callable, suffix := "", r := 2.1) -> Interact:
	var par: Node = p if p is Node3D else L; var i := Interact.make(par, Vector3(0, 1.35, 0) if p is Human else (V(p) if not p is Node3D else Vector3.ZERO), key, f, r); i.suffix = suffix; return i
## show an objective interaction and wait until the player performs it
func use(p, key: String, o := "", suffix := "", r := 2.1) -> void:
	if o != "": obj(o)
	var s := [false]; var i := act(p, key, func(): s[0] = true, suffix, r); i.one_shot = true
	if G.bot: await bot_use(i)
	while not s[0]:
		if not alive or not is_instance_valid(i): await get_tree().create_timer(9e6).timeout
		await get_tree().process_frame
	i.queue_free()
func near(p, r: float, o := "") -> void:
	if o != "": obj(o)
	if G.bot: await bot_walk(V(p), r * .8)
	while P.global_position.distance_to(V(p) * Vector3(1, 0, 1)) > r: await get_tree().process_frame
func until(f: Callable) -> void:
	while not f.call(): await get_tree().process_frame
func bot_walk(p: Vector3, r := 1.0) -> void:
	P.bot_go(p); var nudge := 0; var n0 := P.bot_path.size(); var t := 0.0; var last := P.global_position; var still := 0.0
	while not P.bot_done():
		await get_tree().physics_frame; t += .0167
		for d in L.doors.values(): if not d.is_open and not d.hidden and not d.on_use.is_valid() and not d.locked and d.global_position.distance_to(P.global_position) < 1.5: d.toggle(true, .05)
		still += .0167
		if P.global_position.distance_to(last) > .4: still = 0; last = P.global_position
		if P.global_position.distance_to(p * Vector3(1, 0, 1)) < r or t > 60: break
		if still > 1.0: # wedged against somebody: sidestep, but give up after a few
			nudge += 1; still = 0; if nudge > 3 or P.bot_path.is_empty(): break
			P.bot_i = mini(P.bot_i + 3, P.bot_path.size() - 1); P.global_position = P.bot_path[P.bot_i] + Vector3.UP * .05; print("BOT NUDGE ch%d s%d at %.1v" % [num, G.save.step, last])
	if n0 > 0 and P.bot_path.is_empty(): return # the scene took over
	if Vector2(P.global_position.x - p.x, P.global_position.z - p.z).length() > (r * 1.15 if r >= 1.2 else 2.3):
		fails.append("ch%d step%d unreachable %.1v from %.1v" % [num, G.save.step, p, P.global_position]); print("BOT FAIL ", fails[-1], " i=", P.bot_i, "/", P.bot_path.size(), " next=", P.bot_path[mini(P.bot_i, P.bot_path.size() - 1)] if P.bot_path.size() else null, " hit=", range(P.get_slide_collision_count()).map(func(k): return [P.get_slide_collision(k).get_normal().snappedf(.1), P.get_slide_collision(k).get_position().snappedf(.1), P.get_slide_collision(k).get_collider().get_parent().get_class()])); P.global_position = Vector3(p.x, .1, p.z)
	P.bot_path = []
func bot_use(i: Interact) -> void:
	await get_tree().physics_frame
	if true: await bot_walk(i.global_position, 1.25 if i.get_parent() is Human else .55)
	if not is_instance_valid(i): return
	var q := i.global_position - P.cam.global_position; if G.film: P.look_at_point(i.global_position, .6); await get_tree().create_timer(.9).timeout
	else: P.yaw = atan2(-q.x, -q.z); P.pitch = atan2(q.y, Vector2(q.x, q.z).length()); P._cam(0)
	P.active = true; P._scan()
	if P.target != i: print("BOT WARN ch%d step%d prompt '%s' not targeted (got %s, dist %.1f)" % [num, G.save.step, i.key, P.target.key if is_instance_valid(P.target) else "none", P.cam.global_position.distance_to(i.global_position)])
	i.fire()
func ev(n: int, p, key := "p_look", build = null) -> Interact:
	var x := L.at(p) if p is String else Transform3D(Basis.IDENTITY, p)
	if build == null: build = func(Q): Q.paper(Vector3.ZERO, .3)
	L.prop(build, x); return act(x.origin + Vector3(0, .05, 0), key, func(): UI.evidence(n))
func bot_ev(i: Interact) -> void: if G.bot and G.bot_ending == 3: await bot_use(i); await get_tree().process_frame
func freeze(at = null) -> void: P.active = false; P.velocity = Vector3.ZERO; UI.prompt(""); if at != null: P.look_at_point(at)
func unfreeze() -> void: P.active = true
func omni(p, c: Color, e := 1.5, r := 5.0) -> OmniLight3D: var o := OmniLight3D.new(); o.light_color = c; o.light_energy = e; o.omni_range = r; o.position = V(p); L.add_child(o); return o
func embers(p) -> Prop:
	var x := Transform3D(Basis.IDENTITY, V(p)); var m := L.prop(func(Q): for i in 14: Q.mat(Props.CHAR, Color(1, 1, 1), .3); var a := i * 2.4; Q.ball(Vector3(cos(a) * .011 * i, .01 * (i % 3), sin(a) * .011 * i), Vector3(.035, .025, .035), 6, 4); if i % 2: Q.mat(Props.PLAIN, Color(1, .28, .05), 0, .9); Q.ball(Vector3(cos(a + 1) * .01 * i, .012, sin(a + 1) * .01 * i), Vector3(.026, .022, .026), 5, 4), x); var o := omni(x.origin + Vector3(0, .35, 0), Color(1, .36, .1), 1.1, 3.6); o.reparent(m); Snd.loop3d("ember", x.origin, -6, 8); return m
func flame(p, s := 1.0) -> CPUParticles3D:
	var f := CPUParticles3D.new(); f.amount = 14 if G.set.quality == 0 else 26; f.lifetime = .9; f.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; f.emission_sphere_radius = .28 * s; f.direction = Vector3.UP; f.spread = 8; f.gravity = Vector3(0, 1.6, 0); f.initial_velocity_min = .7 * s; f.initial_velocity_max = 1.5 * s; f.scale_amount_min = .5 * s; f.scale_amount_max = 1.0 * s
	var c := Curve.new(); c.add_point(Vector2(0, .5)); c.add_point(Vector2(.3, 1)); c.add_point(Vector2(1, 0)); f.scale_amount_curve = c; var g := Gradient.new(); g.set_color(0, Color(1, .75, .3, .8)); g.set_color(1, Color(.5, .08, .02, 0)); g.add_point(.5, Color(1, .35, .06, .6)); f.color_ramp = g; f.mesh = _soft(BaseMaterial3D.BLEND_MODE_ADD, .7); f.position = V(p); L.add_child(f); return f
func smoke(p, n := 18, s := 1.0, col := Color(.12, .1, .09, .35)) -> CPUParticles3D:
	var f := CPUParticles3D.new(); f.amount = n if G.set.quality > 0 else n / 2; f.lifetime = 5; f.preprocess = 4; f.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; f.emission_box_extents = Vector3(1.6, .2, 1.6) * s; f.gravity = Vector3(.05, .1, 0); f.initial_velocity_max = .25; f.scale_amount_min = 1.5 * s; f.scale_amount_max = 3 * s; f.angle_max = 180; var g := Gradient.new(); g.set_color(0, Color(col, 0)); g.set_color(1, Color(col, 0)); g.add_point(.4, col); f.color_ramp = g; f.mesh = _soft(BaseMaterial3D.BLEND_MODE_MIX, 1.0); f.position = V(p); L.add_child(f); return f
func _soft(b: int, s: float) -> QuadMesh:
	var q := QuadMesh.new(); q.size = Vector2(s, s); var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/soft.png"); m.vertex_color_use_as_albedo = true; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = b; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale = true; m.disable_fog = true; m.no_depth_test = false; q.material = m; return q
func scare(db := -6.0) -> void:
	if G.set.scares: Snd.play("sub", db - 6)
	else: Snd.play("sting", db); P.shake = .4
func man_glimpse(mark, face_p := true, gone := 6.5) -> void:
	## the man stands far away; he is gone once you get close, or look away
	var x := L.at(mark) if mark is String else Transform3D(Basis.IDENTITY, mark); var h := Human.make(L, "man", x); h.watch = P.cam; if face_p: h.face(P.global_position)
	var saw := 0.0; var t := 0.0
	while is_instance_valid(h) and alive:
		await get_tree().process_frame; if not is_instance_valid(h) or not is_instance_valid(P): return
		t += get_process_delta_time(); var s := h.seen(); if s: saw += get_process_delta_time()
		if saw > .1 and saw < .2: Snd.play("breath", -14)
		if (saw > .8 and not s) or P.global_position.distance_to(h.global_position) < gone or t > 90: break
	if is_instance_valid(h):
		if h.seen(): L.flicker("", .7); await wait(.25)
		h.queue_free(); Snd.play("whoosh", -14)
## an old photograph (assets/photos/N.png) hung inside a frame at x
func picture(n: int, x: Transform3D, size: Vector2) -> void:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = size; m.mesh = q; var c: Color = L.probe(x.origin + x.basis.z * .3); var e := maxf(.32, minf(1.0, (c.r + c.g + c.b) * .62)); var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.albedo_texture = load("res://assets/photos/%d.png" % n); a.albedo_color = Color(e * 1.05, e, e * .92); m.material_override = a; L.add_child(m); m.global_transform = x.translated_local(Vector3(0, 0, .024))
