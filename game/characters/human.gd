class_name Human
extends Node3D
## Procedural low-poly person: sculpted head with moving face, segmented body, walk/idle/talk/sit animation, path following.
signal arrived
const LOOKS := {
 "man": {robe = "burnous", c = Color(.105, .1, .115), c2 = Color(.2, .16, .13), hat = "black", beard = .55, hair = Color(.34, .32, .31), skin = Color(.72, .53, .4), h = 1.02, shoes = Color(.1, .08, .07), age = .8},
 "man_red": {robe = "burnous", c = Color(.45, .4, .33), c2 = Color(.85, .8, .7), hat = "red", beard = .55, hair = Color(.34, .32, .31), skin = Color(.76, .57, .43), h = 1.02, shoes = Color(.2, .14, .1), age = .8},
 "hadi": {robe = "vest", c = Color(.82, .8, .74), c2 = Color(.3, .22, .18), pants = Color(.24, .23, .25), hat = "red", beard = .0, stache = 1.0, hair = Color(.75, .74, .72), skin = Color(.74, .55, .42), h = .98, fat = 1.22, age = 1.0},
 "faraj": {robe = "apron", c = Color(.35, .5, .62), c2 = Color(.85, .82, .72), pants = Color(.3, .26, .22), hat = "", beard = .0, stache = .9, hair = Color(.13, .1, .09), skin = Color(.7, .5, .37), h = .99, fat = 1.12, age = .3},
 "zohra": {robe = "woman", c = Color(.35, .32, .5), c2 = Color(.86, .82, .74), hat = "scarf", beard = .0, hair = Color(.7, .7, .7), skin = Color(.78, .6, .48), h = .9, fat = 1.12, age = 1.0},
 "roua": {robe = "kid", c = Color(.85, .45, .3), c2 = Color(.8, .7, .4), pants = Color(.25, .35, .55), hat = "", long = true, beard = .0, hair = Color(.12, .08, .06), skin = Color(.78, .59, .46), h = .66, head = 1.28, age = 0.0},
 "boy": {robe = "kid", c = Color(.3, .5, .4), c2 = Color(.8, .7, .4), pants = Color(.35, .28, .22), hat = "", beard = .0, hair = Color(.1, .07, .06), skin = Color(.76, .57, .44), h = .68, head = 1.26, age = 0.0},
 "p1": {robe = "jebba", c = Color(.86, .82, .72), c2 = Color(.6, .5, .3), hat = "red", beard = .3, hair = Color(.5, .5, .5), skin = Color(.7, .52, .4), h = 1.0, age = .6},
 "p2": {robe = "shirt", c = Color(.5, .2, .18), c2 = Color(.2, .2, .2), pants = Color(.18, .2, .3), hat = "", beard = .25, hair = Color(.1, .08, .07), skin = Color(.68, .48, .36), h = 1.03, age = .1},
 "p3": {robe = "woman", c = Color(.55, .25, .28), c2 = Color(.3, .3, .4), hat = "scarf", beard = .0, hair = Color(.1, .1, .1), skin = Color(.76, .58, .46), h = .94, age = .2},
 "p4": {robe = "shirt", c = Color(.35, .42, .35), c2 = Color(.2, .2, .2), pants = Color(.3, .27, .22), hat = "", beard = .0, stache = .6, hair = Color(.3, .28, .27), skin = Color(.72, .52, .4), h = .99, fat = 1.1, age = .6}}
var look := {}; var kind := ""
var mats: Array[ShaderMaterial] = []
var hips := Node3D.new(); var torso := Node3D.new(); var head := Node3D.new(); var skirt := Node3D.new()
var arm := []; var fore := []; var leg := []; var shin := []; var eyes := []
var speed := 0.0; var phase := 0.0; var talking := 0.0; var pose := "stand"; var watch: Node3D; var smile := 0.0; var brow := 0.0
var pts: PackedVector3Array = []; var pi := 0; var walk_speed := 1.25; var t := randf() * 10; var blink := 2.0; var probe_t := 0.0; var yaw_goal = null
var routes := []; var wait := 0.0; var step_sfx := true; var last_step := 0.0; var glow := 0.0
var hatmesh: MeshInstance3D; var blob: MeshInstance3D; var col: StaticBody3D

static func make(parent: Node, k: String, x: Transform3D) -> Human:
	var h := Human.new(); h.kind = k; h.look = LOOKS[k]; h.transform = x; parent.add_child(h); h._build(); return h

func _mesh(parent: Node3D, f: Callable, p := Vector3.ZERO) -> MeshInstance3D:
	var P := Props.new(); P.raw = true; P.sub = 9; f.call(P); var mi := MeshInstance3D.new(); mi.mesh = P.single(); var m := Level.dyn_mat(); mats.append(m); mi.material_override = m; mi.position = p; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.set.quality == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(mi); return mi

func _build() -> void:
	var L := look; var fat: float = L.get("fat", 1.0); var robe: String = L.robe; var kid := robe == "kid"
	add_child(hips); hips.add_child(torso); hips.add_child(skirt); scale = Vector3.ONE * L.h
	var long := robe in ["burnous", "jebba", "woman"]; var c: Color = L.c; var c2: Color = L.c2
	# legs
	for s in [-1, 1]:
		var l := Node3D.new(); l.position = Vector3(s * .095, .88, 0); hips.add_child(l); leg.append(l); var k := Node3D.new(); k.position.y = -.42; l.add_child(k); shin.append(k)
		var pc: Color = L.get("pants", c * .7); var sk: Color = L.skin
		_mesh(l, func(P): P.mat(Props.CLOTH, pc, .7); P.loft([[-.44, .068, .072], [-.2, .08, .085], [.02, .095, .1]], 9))
		_mesh(k, func(P):
			P.mat(Props.CLOTH, pc if not kid else sk, .7); P.loft([[-.4, .05, .055], [-.2, .06, .066], [.01, .068, .072]], 9)
			P.mat(Props.PLAIN, L.get("shoes", Color(.16, .12, .1)), 0); P.loft([[-.46, .045, .12, 0, .05], [-.42, .048, .125, 0, .05], [-.37, .04, .06, 0, -.005]], 10))
	# torso
	_mesh(torso, func(P):
		var m := Props.FELT if robe == "burnous" else Props.CLOTH
		P.mat(m, c, .5)
		P.loft([[.84, .17 * fat, .125 * fat], [.95, .165 * fat, .125 * fat, 0, .01 * fat], [1.1, .175 * fat, .125 * fat, 0, .012 * fat], [1.28, .2, .125], [1.38, .19, .11], [1.44, .12, .085], [1.5, .058, .06]], 16)
		if robe == "burnous": # shawl, open front with braid, hood resting on the back
			P.mat(m, c * 1.25, .5); P.loft([[1.33, .235, .17, 0, -.005], [1.4, .21, .15], [1.47, .13, .115], [1.515, .085, .095, 0, -.01]], 18)
			P.loft([[1.2, .03, .02, 0, -.17], [1.3, .11, .06, 0, -.16], [1.42, .13, .085, 0, -.12], [1.5, .09, .06, 0, -.085]], 12)
			P.mat(Props.CLOTH, c2, .2); P.box(Vector3(0, .86, .128), Vector3(.03, .5, .03)); for s in [-1, 1]: P.tube(Vector3(s * .015, .95, .15), Vector3(s * .012, .8, .16), .008, 5)
		elif robe == "jebba": P.mat(Props.CLOTH, c2, .2); P.box(Vector3(0, 1.02, .118), Vector3(.055, .42, .022)); P.box(Vector3(0, 1.36, .1), Vector3(.12, .02, .02))
		elif robe == "vest":
			P.mat(Props.CLOTH, c2, .4); for s in [-1, 1]: P.loft([[.86, .1 * fat, .137 * fat, s * .085, 0], [1.1, .1 * fat, .137 * fat, s * .088, .01], [1.36, .085, .115, s * .1, 0], [1.4, .05, .08, s * .1, 0]], 10)
		elif robe == "apron": P.mat(Props.CLOTH, c2, .4); P.box(Vector3(0, .62, .135 * fat), Vector3(.3, .62, .012)); P.box(Vector3(0, 1.2, .137), Vector3(.2, .14, .012))
		elif robe == "shirt": P.mat(Props.CLOTH, c * .6, .4); P.box(Vector3(0, .9, .12), Vector3(.02, .5, .02)); P.mat(Props.CLOTH, c * 1.2, .4); P.loft([[1.43, .1, .085], [1.49, .068, .07], [1.5, .06, .065]], 12)
		P.mat(Props.PLAIN, L.skin * .92, 0); P.loft([[1.44, .058, .06], [1.58, .05, .054, 0, .008]], 10))
	if long: _mesh(skirt, func(P): P.mat(Props.FELT if robe == "burnous" else Props.CLOTH, c, .5); var w := 1.0 if robe != "woman" else 1.12; P.loft([[-.76, .235 * w, .2 * w], [-.72, .24 * w, .205 * w], [-.45, .215 * w, .175 * w], [-.15, .19 * w, .15 * w], [.03, .172 * fat, .13 * fat]], 18, false), Vector3(0, .84, 0))
	# arms
	for s in [-1, 1]:
		var a := Node3D.new(); a.position = Vector3(s * .2, 1.38, 0); torso.add_child(a); arm.append(a); var e := Node3D.new(); e.position.y = -.27; a.add_child(e); fore.append(e); var wd := 1.35 if long else 1.0
		_mesh(a, func(P): P.mat(Props.FELT if robe == "burnous" else Props.CLOTH, c, .5); P.loft([[-.29, .046 * wd, .05 * wd], [-.12, .053 * wd, .056 * wd], [.02, .06, .065], [.05, .035, .04]], 10))
		_mesh(e, func(P):
			P.mat(Props.FELT if robe == "burnous" else Props.CLOTH, c if not kid else L.skin, .5); P.loft([[-.22, .055 if long else .036, .06 if long else .04], [-.1, .048 * wd, .05 * wd], [.02, .046 * wd, .05 * wd]], 10)
			P.mat(Props.PLAIN, L.skin, 0); P.loft([[-.4, .008, .012, 0, .02], [-.385, .014, .03, 0, .018], [-.33, .018, .042, 0, .01], [-.27, .02, .036], [-.2, .024, .026]], 9); P.loft([[-.35, .008, .009, -s * .008, .055], [-.27, .011, .013, -s * .004, .03]], 6))
	# head
	torso.add_child(head); head.position = Vector3(0, 1.655, .012); var hs: float = L.get("head", 1.0); head.scale = Vector3.ONE * hs
	_mesh(head, _head)
	for s in [-1, 1]:
		var e := Node3D.new(); e.position = Vector3(s * .0305, .018, .0745); head.add_child(e); eyes.append(e)
		_mesh(e, func(P): P.mat(Props.PLAIN, Color(.86, .84, .8), 0); P.ball(Vector3.ZERO, Vector3(.0135, .0125, .0135), 10, 8); P.mat(Props.PLAIN, Color(.13, .07, .04), 0); P.ball(Vector3(0, 0, .0072), Vector3(.0062, .0066, .0068), 8, 6); P.mat(Props.PLAIN, Color(.01, .01, .01), 0); P.ball(Vector3(0, 0, .0105), Vector3(.0032, .0034, .0042), 6, 5))
	if L.hat in ["black", "red"]: hatmesh = _mesh(head, func(P): P.at(Vector3(0, .072, -.012), 0, P.chechia.bind(Props.RED if L.hat == "red" else Color(.035, .032, .04), .94), -.08))
	blob = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(.95, .95); blob.mesh = q; var bm := StandardMaterial3D.new(); bm.albedo_texture = load("res://assets/soft.png"); bm.albedo_color = Color(0, 0, 0, .62); bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; blob.material_override = bm; blob.position.y = .015; add_child(blob)
	col = StaticBody3D.new(); var cs := CollisionShape3D.new(); var cy := CapsuleShape3D.new(); cy.radius = .26; cy.height = 1.7; cs.shape = cy; cs.position.y = .85; col.add_child(cs); col.collision_layer = 4; add_child(col)
	_reprobe(); _pose(0)

func _head(P: Props) -> void:
	P.layer = Props.PLAIN; P.tile = 0; var a := P._arr(Vector3.ZERO); var nu := 40; var nv := 36; var S: Color = look.skin; var age: float = look.age
	var g := func(x: float, w: float) -> float: return exp(-x * x / (2 * w * w))
	var V := []; var hair: Color = look.hair; var scarf: bool = look.hat == "scarf"; var bald := false
	for j in nv + 1:
		var row := []
		for i in nu + 1:
			var th := TAU * i / nu; var ph := -PI / 2 + PI * j / nv
			th -= sin(th) * .45 * 0.0 # (kept uniform)
			var d := Vector3(sin(th) * cos(ph), sin(ph), cos(th) * cos(ph)); var y := d.y * .118
			var rx := .079; var rz := .096 if d.z < 0 else .086
			var jaw := clampf((-y - .02) / .1, 0, 1); rx *= 1.0 - .26 * jaw; if d.z < 0: rz *= 1.0 - .3 * jaw
			var p := Vector3(d.x * rx * (1.0 + .1 * (1 - absf(d.y))), y, d.z * rz)
			var f := clampf(d.z * 1.6, 0, 1); var ax := absf(p.x)
			var nose: float = g.call(p.x, .0095 + .005 * clampf((.02 - y) / .04, 0, 1)) * clampf((.036 - y) / .055, 0, 1) * smoothstep(-.03, -.018, y)
			p.z += f * (nose * .027 + .006 * g.call(y - .037, .008) * g.call(ax - .03, .024) - .0125 * g.call(y - .017, .0125) * g.call(ax - .031, .0145)
				+ .006 * g.call(y + .008, .015) * g.call(ax - .045, .014) + .0055 * g.call(y + .047, .006) * g.call(ax, .019) + .0045 * g.call(y + .06, .005) * g.call(ax, .016) - .004 * g.call(y + .0535, .0028) * g.call(ax, .02) + .009 * g.call(y + .092, .014) * g.call(ax, .02) - .003 * age * g.call(y + .035, .02) * g.call(ax - .03, .006))
			if ax > .068 and absf(y - .0) < .035 and absf(d.z) < .28: p.x += signf(p.x) * .012 * g.call(y, .017) # ears
			var c: Color = S * (1.0 - .1 * g.call(ax, .012) * float(y < -.01 and y > -.03)); c = c.lerp(S * Color(.68, .55, .52), f * .75 * g.call(y - .018, .011) * g.call(ax - .031, .016)); c = c.lerp(S * Color(1.02, .82, .76), .5 * f * g.call(y + .01, .015) * g.call(ax - .04, .016))
			var lip := f * maxf(g.call(y + .047, .0045), g.call(y + .059, .0045)) * float(ax < .027); c = c.lerp(S * Color(.82, .5, .46), lip * .85); c = c.lerp(S * .22, f * g.call(y + .0533, .0018) * float(ax < .025))
			var br: float = f * g.call(y - .0405 + .12 * maxf(0, ax - .038), .0042) * smoothstep(.009, .015, ax) * (1 - smoothstep(.048, .054, ax)); c = c.lerp(hair * .8, clampf(br * 1.3, 0, 1))
			var B: float = look.get("beard", 0.0); var bz := smoothstep(-.028, -.045, y) * float(d.z > -.25) * (1.0 - float(ax < .02 and y < -.043 and y > -.064 and f > .5))
			if B > 0: c = c.lerp(hair, bz * minf(1, B * 1.5)); p += d * bz * B * .008
			var st: float = maxf(look.get("stache", 0.0), minf(1.0, B * 1.6)); var sb: float = f * g.call(y + .037, .0048) * float(ax < .031); if st > 0: c = c.lerp(hair, clampf(sb * st * 1.5, 0, 1)); p.z += sb * st * .005
			var hl := smoothstep(.05, .06, y + (0.0 if d.z > .2 else .075 * (1 - clampf(d.z / .2 , 0, 1)))) ; if not scarf: c = c.lerp(hair, hl); p += d * hl * .006
			if look.get("long", false) and d.z < .15: p += Vector3(d.x * .012, 0, -.012); c = c.lerp(hair, float(d.z < .1))
			var w := 0.0; var k := 0.0
			var jw := f * smoothstep(-.0535, -.058, y) * (1 - .4 * smoothstep(.03, .06, ax)); if jw > .02: k = 1; w = jw * .95
			elif br > .1: k = 3; w = minf(br, .95)
			elif f * g.call(y + .053, .006) * g.call(ax - .025, .006) > .1: k = 5; w = f * g.call(y + .053, .006) * g.call(ax - .025, .006) * .95
			row.append([p, c, -(k + w) if k > 0 else 0.0])
		V.append(row)
	var b: int = a.v.size()
	for j in nv + 1:
		for i in nu + 1:
			var du: Vector3 = V[j][(i + 1) % nu][0] - V[j][(i - 1 + nu) % nu][0]; var dv: Vector3 = V[mini(nv, j + 1)][i][0] - V[maxi(0, j - 1)][i][0]; var n := du.cross(dv); n = n.normalized() if n.length() > 1e-9 else Vector3(0, signf(j - nv * .5), 0)
			P.tint = V[j][i][1]; P.emis = V[j][i][2]; P._vert(a, V[j][i][0], n, Vector3.RIGHT, Vector2(.5, .5))
	for j in nv:
		for i in nu: var q := b + j * (nu + 1) + i; var r := q + nu + 1; a.i.append_array(PackedInt32Array([q, r, r + 1, q, r + 1, q + 1]))
	P.emis = 0
	for s in [-1, 1]: # eyelids
		P.mat(Props.PLAIN, S * Color(.9, .78, .74), 0); var b0: int = a.v.size(); P.ball(Vector3(s * .0305, .018 + .0105, .0738), Vector3(.0155, .0085, .0148), 10, 6)
		for i in range(b0, a.v.size()): a.uv2[i].y = -7.95
	if scarf:
		var sc: Color = look.c2; P.mat(Props.CLOTH, sc, .3); var rs := []
		for r in [[-.16, .1, .1, -.02], [-.12, .088, .1, -.02], [-.06, .09, .11, -.02], [0, .093, .112, -.018], [.06, .088, .11, -.016], [.1, .066, .085, -.014], [.128, .02, .03, -.012]]: rs.append(r)
		var bs: int = a.v.size(); var seg := 22 # open-front shell
		for r in rs:
			for i in seg + 1:
				var th := lerpf(.62, TAU - .62, float(i) / seg); if r[0] > .055: th = lerpf(.62 * (1 - (r[0] - .055) / .05), TAU - .62 * (1 - (r[0] - .055) / .05), float(i) / seg) if r[0] < .1 else TAU * i / seg
				P._vert(a, Vector3(sin(th) * r[1], r[0], cos(th) * r[2] + r[3] + .012), Vector3(sin(th), .15, cos(th)).normalized(), Vector3.RIGHT, Vector2(i * .1, r[0] * 4))
		for j in rs.size() - 1:
			for i in seg: var q := bs + j * (seg + 1) + i; var r := q + seg + 1; a.i.append_array(PackedInt32Array([q, r, r + 1, q, r + 1, q + 1, q, r + 1, r, q, q + 1, r + 1]))
		P.loft([[-.2, .15, .13, 0, -.015], [-.15, .11, .105, 0, -.012], [-.115, .075, .08, 0, 0]], 14, false)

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
	visible = visible and true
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
	phase += speed * d * (4.9 / look.h); var w := clampf(speed / 1.2, 0, 1.4); var s := sin(phase); var long: bool = look.robe in ["burnous", "jebba", "woman"]; var am := (.36 if long else .55) * w
	hips.position.y = absf(cos(phase)) * .025 * w + (-.4 if pose == "sit" else 0.0) + (-.52 if pose == "crouch" else 0.0); hips.rotation.y = s * .06 * w
	torso.rotation = Vector3(.02 + .03 * w + (.5 if pose == "crouch" else 0.0), -s * .09 * w, s * .02 * w); torso.scale.y = 1 + sin(t * 1.5) * .003
	for i in 2:
		var k := s if i == 0 else -s
		if pose == "sit": leg[i].rotation.x = -1.5; shin[i].rotation.x = 1.45; arm[i].rotation = Vector3(-.5, 0, (-.12 if i == 0 else .12)); fore[i].rotation.x = -.9
		elif pose == "crouch": leg[i].rotation.x = -2.1; shin[i].rotation.x = 2.3; arm[i].rotation = Vector3(-1.1, 0, (.25 if i == 0 else -.25)); fore[i].rotation.x = -1.3
		else:
			leg[i].rotation.x = -k * am; shin[i].rotation.x = maxf(0, sin(phase + (0.0 if i == 0 else PI) + 1.9)) * am * 1.35
			var g := sin(t * 2.1 + i * 2) * talking; arm[i].rotation = Vector3(k * am * .8 - .12 * talking * (1 if i == 1 else .3) + .02, 0, (-.1 if i == 0 else .1) + sin(t * 1.5) * .008); fore[i].rotation.x = -.16 - .22 * w - (.75 + .25 * g) * talking * (1.0 if i == 1 else .25)
	skirt.rotation.x = s * .05 * w; skirt.visible = pose != "crouch"
	if pose == "sit" and long: skirt.rotation.x = -1.1; skirt.scale.y = .75
	# head + face
	var want := Vector3(sin(t * .4) * .04 + talking * sin(t * 3.1) * .035, sin(t * .23) * .12, 0)
	if is_instance_valid(watch):
		var lp := torso.global_transform.affine_inverse() * watch.global_position - head.position
		if lp.z > -.2: want.y = clampf(atan2(lp.x, lp.z), -1.1, 1.1); want.x = clampf(-atan2(lp.y, Vector2(lp.x, lp.z).length()), -.5, .5) + talking * sin(t * 3.1) * .03
	head.rotation = head.rotation.lerp(want, clampf(d * 5, 0, 1)); blink -= d; var bl := 0.0
	if blink < .14: bl = 1.0 - absf(blink - .07) / .07; if blink < 0: blink = randf_range(1.8, 5)
	if mats.size() == 0: return
	var hm: ShaderMaterial = mats[mats.size() - (4 if hatmesh else 3)]
	hm.set_shader_parameter("blink", bl); hm.set_shader_parameter("mouth", talking * clampf(sin(t * 13) * .5 + sin(t * 8.3) * .4 + .35, 0, 1)); hm.set_shader_parameter("brow", brow + talking * sin(t * 1.7) * .5); hm.set_shader_parameter("smile", smile)

## true when the player's camera can currently see this person
func seen() -> bool:
	var c := get_viewport().get_camera_3d(); if not c or not visible: return false
	var p := global_position + Vector3.UP * 1.3
	if not c.is_position_in_frustum(p): return false
	var q := PhysicsRayQueryParameters3D.create(c.global_position, p, 1); return get_world_3d().direct_space_state.intersect_ray(q).is_empty()
