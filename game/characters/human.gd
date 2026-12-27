class_name Human
extends Node3D
## Procedural low-poly person: sculpted head with moving face, segmented body, walk/idle/talk/sit animation, path following.
signal arrived
const LOOKS := { # shape, colours and clothes live in tools/make_people.py
 "man": {cut = 5, trim = Color(.30, .23, .17), long = true, hat = "black", h = 1.03}, "man_red": {cut = 5, trim = Color(.80, .74, .62), long = true, hat = "red", h = 1.03}, "hadi": {cut = 4, trim = Color(.72, .55, .28), hat = "red", h = .97}, "faraj": {cut = 6, h = .99}, "zohra": {cut = 7, trim = Color(.75, .66, .45), long = true, h = .91},
 "roua": {cut = 2, trim = Color(.95, .82, .5), h = .66, head = 1.3}, "boy": {cut = 1, trim = Color(.86, .83, .74), h = .68, head = 1.28}, "p1": {cut = 3, trim = Color(.55, .36, .16), long = true, hat = "red", h = 1.0}, "p2": {cut = 6, h = 1.03}, "p3": {cut = 7, trim = Color(.85, .7, .4), long = true, h = .94}, "p4": {cut = 6, h = .99}}
var look := {}; var kind := ""
var mats: Array[ShaderMaterial] = []
var hips := Node3D.new(); var torso := Node3D.new(); var head := Node3D.new(); var rig: Array[Node3D] = []; var skel: Skeleton3D; var hm: ShaderMaterial
var arm := []; var fore := []; var leg := []; var shin := []; var eyes := []
var speed := 0.0; var phase := 0.0; var talking := 0.0; var pose := "stand"; var watch: Node3D; var smile := 0.0; var brow := 0.0
var pts: PackedVector3Array = []; var pi := 0; var walk_speed := 1.25; var t := randf() * 10; var blink := 2.0; var probe_t := 0.0; var yaw_goal = null
var routes := []; var wait := 0.0; var step_sfx := true; var last_step := 0.0; var glow := 0.0; var gaze := Vector2.ZERO; var dart := Vector2.ZERO
var hatmesh: MeshInstance3D; var blob: MeshInstance3D; var col: StaticBody3D

static func make(parent: Node, k: String, x: Transform3D) -> Human:
	var h := Human.new(); h.kind = k; h.look = LOOKS[k]; h.transform = x; parent.add_child(h); h._build(); return h

## bones, in the order used by tools/make_people.py; rest position in the parent's space
const BONES := [["hips", -1, Vector3.ZERO], ["torso", 0, Vector3(0, .95, 0)], ["head", 1, Vector3(0, .655, .012)], ["armL", 1, Vector3(-.165, .41, -.006)], ["foreL", 3, Vector3(0, -.27, 0)], ["armR", 1, Vector3(.165, .41, -.006)], ["foreR", 5, Vector3(0, -.27, 0)],
 ["legL", 0, Vector3(-.09, .9, 0)], ["shinL", 7, Vector3(0, -.43, 0)], ["legR", 0, Vector3(.09, .9, 0)], ["shinR", 9, Vector3(0, -.43, 0)]]
const APOSE := .62 # arms are sculpted this far away from the body
static var skin_res: Skin; static var shader: Shader

func _mat(f: String) -> ShaderMaterial:
	if not shader: shader = load("res://assets/person.gdshader")
	var m := ShaderMaterial.new(); m.shader = shader; m.set_shader_parameter("albedo_tex", load("res://assets/world_albedo.png")); m.set_shader_parameter("cut", int(look.get("cut", 0))); m.set_shader_parameter("trim", look.get("trim", Color.WHITE)); m.set_shader_parameter("skin_tex", load("res://characters/baked/%s.png" % f)); mats.append(m); return m
func _part(parent: Node3D, f: String, m: ShaderMaterial) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = load("res://characters/baked/%s.res" % f); mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.set.quality == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.lod_bias = [.5, .8, 1.3][G.set.quality]; parent.add_child(mi); return mi

func _build() -> void:
	var L := look; scale = Vector3.ONE * L.h; mats.clear()
	# a plain node rig drives the animation, the skeleton copies it
	add_child(hips); rig = [hips, torso, head]
	for s in 2: var a := Node3D.new(); var e := Node3D.new(); a.add_child(e); torso.add_child(a); arm.append(a); fore.append(e); rig.append_array([a, e])
	for s in 2: var a := Node3D.new(); var e := Node3D.new(); a.add_child(e); hips.add_child(a); leg.append(a); shin.append(e); rig.append_array([a, e])
	hips.add_child(torso); torso.add_child(head); skel = Skeleton3D.new(); add_child(skel)
	for i in BONES.size(): rig[i].position = BONES[i][2]; skel.add_bone(BONES[i][0]); skel.set_bone_parent(i, BONES[i][1]); skel.set_bone_rest(i, Transform3D(Basis.IDENTITY, BONES[i][2]))
	if not skin_res:
		skin_res = Skin.new(); var gl := []
		for i in BONES.size():
			var x := Transform3D(Basis.IDENTITY, BONES[i][2]); if i in [3, 5]: x.basis = Basis(Vector3.BACK, APOSE * (-1 if i == 3 else 1))
			if BONES[i][1] >= 0: x = gl[BONES[i][1]] * x
			gl.append(x); skin_res.add_bind(i, x.affine_inverse())
	var bm := _part(skel, kind + "_body", _mat(kind)); bm.skin = skin_res; bm.skeleton = NodePath("..")
	hm = _mat(kind); head.scale = Vector3.ONE * float(L.get("head", 1.0)); _part(head, kind + "_head", hm)
	for s in [-1, 1]: var e := Node3D.new(); e.position = Vector3(s * .0315, .0125, .0685); head.add_child(e); eyes.append(e); _part(e, kind + "_eye", hm)
	if L.get("hat", "") in ["black", "red"]:
		var P := Props.new(); P.raw = true; P.sub = 9; P.at(Vector3(0, .066, -.017), 0, P.chechia.bind(Props.RED if L.hat == "red" else Color(.035, .032, .04), .90), -.09)
		hatmesh = MeshInstance3D.new(); hatmesh.mesh = P.single(); var m := Level.dyn_mat(); m.set_shader_parameter("boost", .3); mats.append(m); hatmesh.material_override = m; head.add_child(hatmesh)
	blob = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(.95, .95); blob.mesh = q; var sm := StandardMaterial3D.new(); sm.albedo_texture = load("res://assets/soft.png"); sm.albedo_color = Color(0, 0, 0, .62); sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; blob.material_override = sm; blob.position.y = .015; add_child(blob)
	col = StaticBody3D.new(); var cs := CollisionShape3D.new(); var cy := CapsuleShape3D.new(); cy.radius = .26; cy.height = 1.7; cs.shape = cy; cs.position.y = .85; col.add_child(cs); col.collision_layer = 4; add_child(col)
	_reprobe(); _pose(0)

func _uni(u: String, v) -> void:
	for m in mats: m.set_shader_parameter(u, v)
func _reprobe() -> void:
	if not is_instance_valid(G.level) or not is_inside_tree(): return
	var c: Color = G.level.probe(global_position); _uni("probe", Vector3(c.r, c.g, c.b))
func set_glow(v: float) -> void: glow = v; _uni("glow", v)
func show_blob(v: bool) -> void: blob.visible = v

func go(p: Vector3, sp := 1.25) -> void:
	walk_speed = sp; pts = G.level.path(global_position, p); pi = 0; yaw_goal = null
	if pts.is_empty(): arrived.emit.call_deferred()
func stop() -> void: pts = []; speed = 0
func face(p: Vector3) -> void: var d := p - global_position; yaw_goal = atan2(d.x, d.z)
func wander(marks: Array) -> void: routes = marks; col.queue_free() # passers-by never wall off a narrow alley
func sit() -> void: pose = "sit"

func _process(d: float) -> void:
	t += d; probe_t -= d
	var cam := get_viewport().get_camera_3d(); var dist := 0.0
	if cam: dist = cam.global_position.distance_to(global_position)
	if routes.size(): visible = dist > .6 # brushing past the camera must not fill the screen
	if probe_t < 0 and speed > .01: probe_t = .25; _reprobe()
	var goal := 0.0
	if pi < pts.size():
		var to := pts[pi] - global_position; to.y = 0
		if to.length() < .22:
			pi += 1
			if pi >= pts.size(): pts = []; pi = 0; arrived.emit()
		else:
			goal = walk_speed; var blocked := false
			if G.player and routes.size(): var pd: Vector3 = G.player.global_position - global_position; if pd.length() < 1.1 and pd.dot(to) > 0: blocked = true; goal = 0
			if not blocked: rotation.y = rotate_toward(rotation.y, atan2(to.x, to.z), d * 5.0); global_position += to.normalized() * minf(speed * d, to.length())
	elif routes.size():
		wait -= d
		if wait < 0: wait = randf_range(2, 7); go(G.level.pos(routes.pick_random()), randf_range(1.0, 1.4))
	elif yaw_goal != null: rotation.y = rotate_toward(rotation.y, rotation.y + angle_difference(rotation.y, yaw_goal), d * 3.5)
	speed = move_toward(speed, goal, d * 4)
	if dist > 30: return # far away: position only (LOD)
	_pose(d)
	if step_sfx and speed > .4 and phase - last_step > PI: last_step = phase; if dist < 14: Snd.at("step_" + G.level.surface, global_position, -9 if routes.size() else -4, randf_range(.85, 1.0))

func _pose(d: float) -> void:
	phase += speed * d * (4.9 / look.h); var w := clampf(speed / 1.2, 0, 1.4); var s := sin(phase); var long: bool = look.get("long", false); var am := (.36 if long else .55) * w
	hips.position.y = absf(cos(phase)) * .025 * w + (-.4 if pose == "sit" else 0.0) + (-.52 if pose == "crouch" else 0.0); hips.rotation.y = s * .06 * w
	torso.rotation = Vector3(.02 + .03 * w + (.5 if pose == "crouch" else 0.0), -s * .09 * w, s * .02 * w); torso.scale.y = 1 + sin(t * 1.5) * .003
	for i in 2:
		var k := s if i == 0 else -s
		if pose == "sit": leg[i].rotation.x = -1.5; shin[i].rotation.x = 1.45; arm[i].rotation = Vector3(-.5, 0, (-.2 if i == 0 else .2)); fore[i].rotation.x = -.9
		elif pose == "crouch": leg[i].rotation.x = -2.1; shin[i].rotation.x = 2.3; arm[i].rotation = Vector3(-1.1, 0, (.25 if i == 0 else -.25)); fore[i].rotation.x = -1.3
		else:
			leg[i].rotation.x = -k * am; shin[i].rotation.x = maxf(0, sin(phase + (0.0 if i == 0 else PI) + 1.9)) * am * 1.35
			var g := sin(t * 2.1 + i * 2) * talking; arm[i].rotation = Vector3(k * am * .8 - .12 * talking * (1 if i == 1 else .3) + .02, 0, (-.2 if i == 0 else .2) + sin(t * 1.5) * .008); fore[i].rotation.x = -.16 - .22 * w - (.75 + .25 * g) * talking * (1.0 if i == 1 else .25)
	# head + face
	var want := Vector3(sin(t * .4) * .04 + talking * sin(t * 3.1) * .035, sin(t * .23) * .12, 0)
	if is_instance_valid(watch):
		var lp := torso.global_transform.affine_inverse() * watch.global_position - head.position
		if lp.z > -.2: want.y = clampf(atan2(lp.x, lp.z), -1.1, 1.1); want.x = clampf(-atan2(lp.y, Vector2(lp.x, lp.z).length()), -.5, .5) + talking * sin(t * 3.1) * .03
	head.rotation = head.rotation.lerp(want, clampf(d * 5, 0, 1)); blink -= d; var bl := 0.0
	if blink < .14: bl = 1.0 - absf(blink - .07) / .07; if blink < 0: blink = randf_range(1.8, 5)
	gaze = gaze.lerp(Vector2(clampf(want.x - head.rotation.x, -.3, .3), clampf(want.y - head.rotation.y, -.45, .45)) + (dart if not is_instance_valid(watch) else dart * .3), clampf(d * 14, 0, 1)); if fmod(t, 1.7) < d: dart = Vector2(randf_range(-.08, .08), randf_range(-.22, .22))
	for e in eyes: e.rotation = Vector3(gaze.x, gaze.y, 0)
	for i in rig.size(): skel.set_bone_pose(i, rig[i].transform if i != 2 else Transform3D(Basis(rig[2].quaternion), rig[2].position))
	hm.set_shader_parameter("blink", bl); hm.set_shader_parameter("mouth", talking * clampf(sin(t * 13) * .5 + sin(t * 8.3) * .4 + .35, 0, 1)); hm.set_shader_parameter("brow", brow + talking * sin(t * 1.7) * .5); hm.set_shader_parameter("smile", smile)

## true when the player's camera can currently see this person
func seen() -> bool:
	var c := get_viewport().get_camera_3d(); if not c or not visible: return false
	var p := global_position + Vector3.UP * 1.3
	if not c.is_position_in_frustum(p): return false
	var q := PhysicsRayQueryParameters3D.create(c.global_position, p, 1); return get_world_3d().direct_space_state.intersect_ray(q).is_empty()
