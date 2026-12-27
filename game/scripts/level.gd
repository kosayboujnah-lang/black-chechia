class_name Level
extends Node3D
## Runtime side of a baked level: meshes, collision, probes, nav grid, doors, texts, mood.
static var world_mat: ShaderMaterial
static var dyn_shader: Shader
var B: BakedLevel
var doors := {}
var things := {}
var astar := AStarGrid2D.new()
var env := Environment.new()
var region_mat := {}
var surface := "stone"
var dome: MeshInstance3D
var _fog := .0
var amb := Color(.4, .4, .5)
var amb_boost := 1.0

static func setup_mats() -> void:
	if world_mat: return
	world_mat = ShaderMaterial.new(); world_mat.shader = load("res://assets/world.gdshader")
	world_mat.set_shader_parameter("albedo_tex", load("res://assets/world_albedo.png")); world_mat.set_shader_parameter("normal_tex", load("res://assets/world_normal.png"))
	dyn_shader = load("res://assets/dyn.gdshader")

static func dyn_mat(probe := Color(.3, .3, .3)) -> ShaderMaterial:
	setup_mats(); var m := ShaderMaterial.new(); m.shader = dyn_shader
	m.set_shader_parameter("albedo_tex", load("res://assets/world_albedo.png")); m.set_shader_parameter("probe", Vector3(probe.r, probe.g, probe.b)); return m

func load_level(n: String) -> Level:
	setup_mats(); name = "Level"; G.level = self
	B = load("res://levels/baked/%s.res" % n)
	surface = {"hara_day": "stone", "hara_night": "stone", "square": "stone", "souk": "stone", "forge": "stone"}.get(n, "tile")
	var hara := n.begins_with("hara")
	for k in B.chunks:
		var mi := MeshInstance3D.new(); mi.mesh = B.chunks[k]
		if hara: mi.material_override = world_mat
		else:
			var r: String = k.get_slice("+", 0)
			if not region_mat.has(r): region_mat[r] = world_mat.duplicate()
			mi.material_override = region_mat[r]
		if k.ends_with("+d"): mi.visibility_range_end = [16.0, 26.0, 45.0][G.set.quality]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.set.quality == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; add_child(mi)
	var body := StaticBody3D.new(); var cs := CollisionShape3D.new(); var sh := ConcavePolygonShape3D.new(); sh.set_faces(B.faces); cs.shape = sh; body.add_child(cs); add_child(body)
	for t in B.texts: label(t.t, t.xf, t.s, t.c)
	for d in B.doors:
		var D := Door.new(); D.setup(self, d); add_child(D); doors[d.id] = D
	for t in B.things:
		if t.kind == "clock": var c := Clock.new(); c.transform = t.xf; c.scale = Vector3.ONE * t.s; add_child(c); c.build(self); things[t.id] = c
		elif t.kind == "casement": things[t.id] = _casement(t.xf)
	astar.region = Rect2i(0, 0, B.nav_w, B.nav_h); astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; astar.update()
	for i in B.nav.size():
		if B.nav[i] == 0: astar.set_point_solid(Vector2i(i % B.nav_w, i / B.nav_w))
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	env.background_mode = Environment.BG_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 4.0; env.tonemap_exposure = 1.7; env.fog_enabled = true; env.fog_sky_affect = 0.0
	if G.set.quality == 2: env.glow_enabled = true; env.glow_intensity = .5; env.glow_hdr_threshold = .95; env.glow_bloom = .04
	dome = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 90; s.height = 180; s.radial_segments = 24; s.rings = 12; dome.mesh = s; var m := ShaderMaterial.new(); m.shader = load("res://assets/sky.gdshader"); dome.material_override = m; dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dome.extra_cull_margin = 1000; add_child(dome); dome.visible = hara or n in ["house", "oldhouse", "square"]
	return self

func label(txt: String, x: Transform3D, size: float, c: Color) -> Label3D:
	var l := Label3D.new(); l.text = txt; l.font = load("res://assets/fonts/ArefRuqaa-Bold.ttf"); l.font_size = 64; l.pixel_size = size / 64.0; l.modulate = c * Color(.8, .8, .8); l.outline_size = 0; l.transform = x; l.shaded = false; l.double_sided = false
	l.visibility_range_end = 22; l.set_meta("c", c); add_child(l); l.add_to_group("texts"); _tint_label(l); return l

func _tint_label(l: Label3D) -> void:
	var p := probe(l.global_position if l.is_inside_tree() else l.transform.origin); var k := clampf(p.get_luminance() * 1.5, .12, 1.0); var c: Color = l.get_meta("c"); l.modulate = Color(c.r * k, c.g * k, c.b * k)

func mood(m: Dictionary, time := 0.0) -> void:
	## keys: amb, fog (color), dens, gain, top, hor, stars, glow(horizon glow color), wet, begin/end
	amb = m.get("amb", amb); RenderingServer.global_shader_parameter_set("amb_color", Vector3(amb.r, amb.g, amb.b) * amb_boost)
	RenderingServer.global_shader_parameter_set("wet", m.get("wet", 0.0))
	env.fog_light_color = m.get("fog", Color.BLACK); env.fog_light_energy = 1.0; env.background_color = m.get("fog", Color.BLACK)
	if time > 0: create_tween().tween_property(env, "fog_density", m.get("dens", .01), time)
	else: env.fog_density = m.get("dens", .01)
	if m.has("gain"): gain_all(m.gain)
	var s: ShaderMaterial = dome.material_override
	for k in ["top", "hor", "stars", "moon", "clouds"]:
		if m.has(k): s.set_shader_parameter(k, m[k])
	for l in get_tree().get_nodes_in_group("texts"): if l.get_parent() == self: _tint_label(l)
	get_tree().call_group("probed", "reprobe")

func gain_all(g: float) -> void:
	world_mat.set_shader_parameter("lamp_gain", g)
	for r in region_mat: region_mat[r].set_shader_parameter("lamp_gain", g)
func gain(r: String, g: float) -> void:
	if region_mat.has(r): region_mat[r].set_shader_parameter("lamp_gain", g)
func gain_of(r: String) -> float:
	var v = (region_mat[r] if region_mat.has(r) else world_mat).get_shader_parameter("lamp_gain"); return 1.0 if v == null else v

func flicker(r := "", time := 1.2, end := 1.0) -> void:
	var steps := 3 if G.set.flash else 9
	for i in steps:
		var v := end if i == steps - 1 else randf_range(.15, 1.0)
		if r == "": gain_all(v)
		else: gain(r, v)
		await get_tree().create_timer(time / steps).timeout

func near_nav(p: Vector3) -> int:
	# nearest cell by scanning a window around the unwarped guess
	var gx := clampi(int(p.x / B.nav_step), 0, B.nav_w - 1); var gz := clampi(int(p.z / B.nav_step), 0, B.nav_h - 1); var best := -1; var bd := 1e9
	for z in range(maxi(0, gz - 8), mini(B.nav_h, gz + 9)):
		for x in range(maxi(0, gx - 8), mini(B.nav_w, gx + 9)):
			var i := z * B.nav_w + x; var q := B.nav_pos[i]; var d := Vector2(q.x - p.x, q.z - p.z).length_squared()
			if d < bd: bd = d; best = i
	return best

func probe(p: Vector3) -> Color:
	var i := near_nav(p); if i < 0: return amb
	var c := B.probes[i]
	if c.a <= 0 and c.r <= 0:
		for o in [1, -1, B.nav_w, -B.nav_w]:
			if i + o >= 0 and i + o < B.probes.size() and B.probes[i + o].a > 0: c = B.probes[i + o]; break
	var g := gain_of("") if region_mat.is_empty() else 1.0
	var a := maxf(c.a, .12) * amb_boost
	return Color(c.r * g + amb.r * a, c.g * g + amb.g * a, c.b * g + amb.b * a)

func path(a: Vector3, b: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array(); var i := _free(near_nav(a)); var j := _free(near_nav(b))
	if i < 0 or j < 0: return out
	for c in astar.get_id_path(Vector2i(i % B.nav_w, i / B.nav_w), Vector2i(j % B.nav_w, j / B.nav_w), true): out.append(B.nav_pos[c.y * B.nav_w + c.x])
	return out

func _free(i: int) -> int:
	if i < 0 or B.nav[i]: return i
	var X := i % B.nav_w; var Z := i / B.nav_w
	for r in range(1, 16):
		var best := -1; var bd := 1e9
		for z in range(maxi(0, Z - r), mini(B.nav_h, Z + r + 1)):
			for x in range(maxi(0, X - r), mini(B.nav_w, X + r + 1)):
				var k := z * B.nav_w + x; var d := B.nav_pos[k].distance_squared_to(B.nav_pos[i])
				if B.nav[k] and d < bd: bd = d; best = k
		if best >= 0: return best
	return i

func at(m: String) -> Transform3D:
	if not B.marks.has(m): push_error("no mark " + m); return Transform3D.IDENTITY
	return B.marks[m]
func pos(m: String) -> Vector3: return at(m).origin

## small dynamic prop built with the Props library
func prop(build: Callable, x: Transform3D) -> MeshInstance3D:
	var P := Props.new(); P.raw = true; P.sub = 9.0; build.call(P); var mi := Prop.new(); mi.mesh = P.single(); mi.material_override = dyn_mat(); mi.transform = x; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); mi.reprobe(); return mi

func _casement(x: Transform3D) -> Node3D:
	var n := Node3D.new(); n.transform = x; add_child(n)
	for s in [-1, 1]:
		var piv := Node3D.new(); piv.position = Vector3(s * .46, .88, -.3); n.add_child(piv)
		var m := prop(func(P): P.mat(Props.WOOD, Props.BLUE, .6); for y in [0.0, .67, 1.3]: P.box(Vector3(-s * .23, y, 0), Vector3(.46, .06, .04)); P.box(Vector3(-s * .03, 0, 0), Vector3(.05, 1.36, .04)); P.box(Vector3(-s * .43, 0, 0), Vector3(.05, 1.36, .04)), Transform3D.IDENTITY)
		m.reparent(piv, false); m.transform = Transform3D.IDENTITY; piv.rotation.y = s * 1.7; m.reprobe()
	return n
func casement(open: bool, t := .8) -> void:
	var n: Node3D = things.casement; var tw := create_tween().set_parallel()
	for i in 2: tw.tween_property(n.get_child(i), "rotation:y", ((-1 if i == 0 else 1) * 1.7) if open else 0.0, t).set_trans(Tween.TRANS_SINE)
