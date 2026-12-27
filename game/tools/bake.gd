extends SceneTree
## godot --headless --path game -s tools/bake.gd [-- name ...]   -> levels/baked/*.res
const LIST := {"hara_day": ["hara", "day"], "hara_night": ["hara", "night"], "house": ["house", "now"], "oldhouse": ["house", "old"], "dream": ["dream", "now"],
	"hub": ["memory", "hub"], "school": ["memory", "school"], "cafe": ["memory", "cafe"], "souk": ["memory", "souk"], "forge": ["memory", "forge"], "square": ["memory", "square"]}
var space: PhysicsDirectSpaceState3D
var q := PhysicsRayQueryParameters3D.new()
var dirs := []

func _initialize() -> void:
	_run.call_deferred()

func hit(a: Vector3, b: Vector3) -> bool:
	q.from = a; q.to = b; return not space.intersect_ray(q).is_empty()

func light(p: Vector3, n: Vector3, d: Props, up := false) -> Color:
	var c := Color.BLACK
	for l in d.lamps:
		var v: Vector3 = l.p - p; var r := v.length()
		if r > l.r: continue
		var nd := .5 if up else maxf(0.0, v.dot(n) / maxf(r, .01)) * .85 + .15 * float(v.dot(n) > 0)
		if nd <= 0: continue
		var f := pow(1.0 - pow(r / l.r, 2), 2) / (1.0 + .55 * r * r) * 2.4
		if f * nd < .004 or hit(p, l.p): continue
		c += l.c * f * nd * l.e
	if d.sun_c != Color.BLACK:
		var s := .5 if up else n.dot(d.sun)
		if s > 0 and not hit(p, p + d.sun * 60): c += d.sun_c * s
	var occ := 0.0; var w := 0.0
	for v in dirs:
		var x: Vector3 = v
		var k := x.dot(n)
		if k < 0 and not up: x = -x; k = -k
		k = absf(k) + .1; w += k; q.from = p; q.to = p + x * 5.0
		var h := space.intersect_ray(q)
		if h: occ += k * (1.0 - h.position.distance_to(p) / 5.0)
	c.a = clampf(pow(1.0 - occ / w, 1.35), 0, 1)
	return c

func _run() -> void:
	for i in 14:
		var y := 1 - 2 * (i + .5) / 14; var r := sqrt(1 - y * y); dirs.append(Vector3(cos(i * 2.39996) * r, y, sin(i * 2.39996) * r))
	DirAccess.make_dir_recursive_absolute("res://levels/baked")
	var want := OS.get_cmdline_user_args()
	for name in LIST:
		if want.size() and not name in want: continue
		var t0 := Time.get_ticks_msec()
		var d: Props = load("res://levels/%s.gd" % LIST[name][0]).new(); d.variant = LIST[name][1]; d.build()
		var body := StaticBody3D.new(); var cs := CollisionShape3D.new(); var sh := ConcavePolygonShape3D.new()
		sh.backface_collision = true; sh.set_faces(d.faces); cs.shape = sh; body.add_child(cs); root.add_child(body)
		await physics_frame; await physics_frame
		space = root.world_3d.direct_space_state
		var B := BakedLevel.new(); var nv := 0; var nt := 0
		for k in d.chunks:
			var a: Dictionary = d.chunks[k]; var col := PackedColorArray(); col.resize(a.v.size()); nv += a.v.size(); nt += a.i.size() / 3
			var memo := {}
			for i in a.v.size():
				var key := "%.2v|%.1v" % [a.v[i], a.n[i]]
				if not memo.has(key):
					var c := light(a.v[i] + a.n[i] * .04, a.n[i], d)
					memo[key] = Color(sqrt(clampf(c.r * .25, 0, 1)), sqrt(clampf(c.g * .25, 0, 1)), sqrt(clampf(c.b * .25, 0, 1)), c.a)
				col[i] = memo[key]
			B.chunks[k] = Geo.mesh_from(a, col)
		B.faces = d.faces; B.marks = d.marks; B.doors = d.doors; B.texts = d.texts; B.things = d.things; B.cell = d.cell
		# nav + light probes, on a half-metre grid in unwarped space
		var W := 0
		for r in d.rows: W = maxi(W, r.length())
		var st := d.cell / (5.0 if d.cell < 1.5 else 7.0) # odd split: a cell centre always sits in the middle of a one-cell doorway
		B.nav_step = st; B.nav_w = ceili(W * d.cell / st); B.nav_h = ceili(d.rows.size() * d.cell / st)
		B.nav.resize(B.nav_w * B.nav_h); B.probes.resize(B.nav_w * B.nav_h); B.nav_pos.resize(B.nav_w * B.nav_h)
		var sq := PhysicsShapeQueryParameters3D.new(); var cap := CapsuleShape3D.new(); cap.radius = .27; cap.height = 1.2; sq.shape = cap
		for z in B.nav_h:
			for x in B.nav_w:
				var i := z * B.nav_w + x; var u := Vector3((x + .5) * st, 0, (z + .5) * st); var p := d.warp(u); B.nav_pos[i] = p
				var c := d.ch(floori(u.x / d.cell), floori(u.z / d.cell)); var fl: float = d.lg(c).get("f", 0.0)
				if c == "#": continue
				sq.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, .8, 0)); sq.margin = 0.0
				B.nav[i] = 1 if fl < .3 and space.intersect_shape(sq, 1).is_empty() else 0
				B.probes[i] = light(p + Vector3(0, 1.3, 0), Vector3.UP, d, true)
		ResourceSaver.save(B, "res://levels/baked/%s.res" % name, ResourceSaver.FLAG_COMPRESS)
		print("%s: %d chunks %d verts %d tris %d lamps %d ms" % [name, d.chunks.size(), nv, nt, d.lamps.size(), Time.get_ticks_msec() - t0])
		body.queue_free(); await process_frame
	quit()
