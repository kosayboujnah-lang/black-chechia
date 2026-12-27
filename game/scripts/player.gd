class_name Player
extends CharacterBody3D
signal passed
var cam := Camera3D.new(); var torch := SpotLight3D.new(); var shape := CollisionShape3D.new(); var cap := CapsuleShape3D.new()
var yaw := 0.0; var pitch := 0.0; var active := true; var look_only := false; var crouched := false; var ph := 0.0; var bob := 0.0; var h := 1.62; var target: Interact; var can_run := true; var slow := 1.0; var tilt := 0.0; var shake := 0.0
var bot_path: PackedVector3Array = []; var bot_i := 0; var last_foot := 0; var torch_ok := false; var ray := PhysicsRayQueryParameters3D.new(); var scan := 0.0
func _ready() -> void:
	G.player = self; collision_layer = 0; collision_mask = 5; cap.radius = .26; cap.height = 1.72; shape.shape = cap; shape.position.y = .86; add_child(shape); add_child(cam); cam.fov = 72; cam.near = .04; cam.far = 220; cam.current = true
	torch.light_color = Color(1, .9, .74); torch.light_energy = 3.2; torch.spot_range = 15; torch.spot_angle = 31; torch.spot_angle_attenuation = .9; torch.spot_attenuation = .9; torch.visible = false; cam.add_child(torch); torch.position = Vector3(.16, -.16, 0); torch.shadow_enabled = G.set.quality == 2; torch.shadow_bias = .06
	if not G.quick: make_body()
	floor_snap_length = .25; safe_margin = .02; ray.collision_mask = 1; G.settings_changed.connect(func(): torch.shadow_enabled = G.set.quality == 2)
func place(x: Transform3D, p := 0.0) -> void:
	global_position = x.origin + Vector3.UP * .05; velocity = Vector3.ZERO; yaw = atan2(x.basis.z.x, x.basis.z.z) + PI; pitch = p; _cam(0); reset_physics_interpolation()
func look_at_point(p: Vector3, time := .8) -> void:
	var d := p - cam.global_position; var y := atan2(-d.x, -d.z); var q := atan2(d.y, Vector2(d.x, d.z).length()); var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "yaw", yaw + angle_difference(yaw, y), time); t.tween_property(self, "pitch", q, time)
func facing() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func _input(e: InputEvent) -> void:
	if not active and not look_only or UI.modal: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: turn(e.relative * .0022)
func turn(d: Vector2) -> void: yaw -= d.x * G.set.sens; pitch = clampf(pitch - d.y * G.set.sens, -1.45, 1.45)
func act() -> void:
	if active and not UI.modal and is_instance_valid(target): UI.pulse(); target.fire()
func toggle_torch() -> void:
	if active: torch.visible = not torch.visible; Snd.play("switch", -8)
func _unhandled_input(e: InputEvent) -> void:
	if UI.modal or not active: return
	if G.is_key(e, "use") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED): act()
	elif G.is_key(e, "torch"): toggle_torch()
func _physics_process(d: float) -> void:
	var v := Vector2.ZERO; var run := false; var cr := false
	if active and not UI.modal:
		if G.key_down("fwd") or Input.is_physical_key_pressed(KEY_UP): v.y -= 1
		if G.key_down("bck") or Input.is_physical_key_pressed(KEY_DOWN): v.y += 1
		if G.key_down("lft") or Input.is_physical_key_pressed(KEY_LEFT): v.x -= 1
		if G.key_down("rgt") or Input.is_physical_key_pressed(KEY_RIGHT): v.x += 1
		run = G.key_down("run"); cr = G.key_down("crouch"); if UI.stick != Vector2.ZERO: v = UI.stick
		run = run or UI.t_run; cr = cr or UI.t_crouch; v = v.limit_length()
	var dir := Vector3(v.x, 0, v.y).rotated(Vector3.UP, yaw)
	if G.bot: dir = _bot(); run = true
	if not crouched and cr or crouched and not cr and _room(): crouched = cr
	var sp := (1.15 if crouched else (4.1 if run and can_run and v.y <= .1 else 2.15)) * slow
	if G.bot: sp = 2.4 * slow if G.film else 5.0
	var goal := dir * sp; velocity.x = move_toward(velocity.x, goal.x, d * 14); velocity.z = move_toward(velocity.z, goal.z, d * 14); velocity.y -= 14 * d
	move_and_slide()
	if global_position.y < -8: global_position = G.level.pos("start") if G.level.B.marks.has("start") else Vector3.UP
	var hs := Vector2(velocity.x, velocity.z).length(); ph += hs * d * (1.55 if hs < 3 else 1.25); var f := int(ph)
	if f != last_foot and is_on_floor() and hs > .3: last_foot = f; if not G.quick: Snd.play("step_" + G.level.surface, -13 if crouched else (-4 if hs > 3 else -8), randf_range(.92, 1.08))
	bob = lerpf(bob, minf(hs / 4.0, 1.0), d * 8); h = lerpf(h, .95 if crouched else 1.62, d * 9); cap.height = lerpf(cap.height, 1.05 if crouched else 1.72, d * 12); shape.position.y = cap.height * .5
	if G.level and G.level.dome: G.level.dome.global_position = global_position
	scan -= d; if scan < 0: scan = .08; _scan()
func _room() -> bool:
	ray.from = global_position + Vector3.UP * .5; ray.to = global_position + Vector3.UP * 1.75; return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
func _process(d: float) -> void:
	if active and not UI.modal or look_only: var l := UI.take_look(); if l != Vector2.ZERO: turn(l * .0045)
	_cam(d)
## Yassine's own body, seen when looking down
var body: Human; var by := 0.0
func make_body() -> void:
	body = Human.make(self, "me", Transform3D.IDENTITY); body.set_process(false); body.head.visible = false; body.col.free(); by = yaw
	for m in body.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _body(d: float) -> void:
	if not is_instance_valid(body): return
	var hs := Vector2(velocity.x, velocity.z).length(); by = lerp_angle(by, yaw, clampf(d * (9.0 if hs > .3 else 4.0), 0, 1)); if absf(angle_difference(by, yaw)) > .7: by = yaw - .7 * signf(angle_difference(by, yaw))
	body.rotation.y = by + PI; body.position = Vector3(sin(by), 0, cos(by)) * (.30 if crouched else .10); body.pose = "crouch" if crouched else "stand"; body.speed = minf(hs, 1.7) * (0.0 if crouched else 1.0); body.t += d; body._pose(d); body.visible = pitch < -.35; body.probe_t -= d; if body.probe_t < 0: body.probe_t = .25; body._reprobe()
func _cam(d: float) -> void:
	_body(d)
	var k: float = 1.0 if G.set.shake else 0.0; shake = move_toward(shake, 0, d * .8)
	cam.position = Vector3(sin(ph * PI) * .018 * bob * k, h - absf(cos(ph * PI)) * .035 * bob * k, 0); cam.rotation = Vector3(pitch + randf_range(-1, 1) * shake * .02 * k, yaw + randf_range(-1, 1) * shake * .02 * k, tilt + sin(ph * PI) * .0035 * bob * k)
func _scan() -> void:
	var best: Interact = null; var bs := .0; var o := cam.global_position; var f := -cam.global_basis.z
	if active and not UI.modal:
		for i in Interact.all:
			if not i.enabled or not i.is_visible_in_tree(): continue
			var to := i.global_position - o; var dist := to.length(); if dist > i.radius + .35: continue
			var a := f.dot(to / maxf(dist, .01)); if a < (.86 if G.touch else .9) and dist > .5: continue
			var s := a * 3 - dist * .25
			if s > bs:
				ray.from = o; ray.to = i.global_position; var r := get_world_3d().direct_space_state.intersect_ray(ray)
				if r and r.position.distance_to(i.global_position) > .55: continue
				bs = s; best = i
	target = best; UI.prompt(best.label() if best else "")
# ---- automated walkthrough ----
func bot_go(p: Vector3) -> void: bot_path = G.level.path(global_position, p); bot_i = 0
func bot_done() -> bool: return bot_i >= bot_path.size()
func _bot() -> Vector3:
	if bot_i >= bot_path.size(): return Vector3.ZERO
	var to := bot_path[bot_i] - global_position; to.y = 0
	if to.length() < .22: bot_i += 1; return _bot()
	if G.film and active: # look where you walk
		var ahead := bot_path[mini(bot_i + 7, bot_path.size() - 1)] - global_position; if ahead.length() > .5: yaw = lerp_angle(yaw, atan2(-ahead.x, -ahead.z), .045); pitch = lerpf(pitch, -.03, .05)
	return to.normalized()
