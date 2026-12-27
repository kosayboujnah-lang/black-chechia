class_name Geo
extends RefCounted
## Procedural mesh builder. Everything static lands in few chunk meshes sharing one texture-array material.

var chunks := {}            # key -> {v,n,t,uv,uv2,c0,i}
var faces := PackedVector3Array()
var chunk_size := 12.0
var region := ""            # forces a chunk name (rooms); "" = spatial
var detail := false         # detail chunks fade out at distance (LOD)
var xf := Transform3D.IDENTITY
var raw := false            # true: xf already warped
var solid := false          # quads also feed the collision mesh
var sub := 1.0              # tessellation step (vertex lighting density)
var layer := 0
var tint := Color.WHITE
var emis := 0.0
var tile := 2.0             # metres per texture repeat; <=0 fits the quad

func warp(p: Vector3) -> Vector3:
	return p

func pt(p: Vector3) -> Vector3:
	return xf * p if raw else warp(xf * p)

func mat(l: int, t := Color.WHITE, ti := 2.0, e := 0.0) -> void:
	layer = l; tint = t; tile = ti; emis = e

func _arr(p: Vector3) -> Dictionary:
	var k: String = region
	if k == "":
		k = "%d_%d" % [floori(p.x / chunk_size), floori(p.z / chunk_size)]
	if detail:
		k += "+d"
	if not chunks.has(k):
		chunks[k] = {v = PackedVector3Array(), n = PackedVector3Array(), t = PackedFloat32Array(), uv = PackedVector2Array(),
			uv2 = PackedVector2Array(), c0 = PackedByteArray(), i = PackedInt32Array()}
	return chunks[k]

func _vert(a: Dictionary, p: Vector3, n: Vector3, t: Vector3, uv: Vector2) -> void:
	a.v.append(p); a.n.append(n)
	a.t.append(t.x); a.t.append(t.y); a.t.append(t.z); a.t.append(1.0)
	a.uv.append(uv); a.uv2.append(Vector2(layer, emis))
	a.c0.append(int(clampf(tint.r, 0, 1) * 255)); a.c0.append(int(clampf(tint.g, 0, 1) * 255))
	a.c0.append(int(clampf(tint.b, 0, 1) * 255)); a.c0.append(255)

## Quad: origin o, u = right, v = up when looking at its front face.
func quad(o: Vector3, u: Vector3, v: Vector3, uvo := Vector2.ZERO) -> void:
	var nu := maxi(1, ceili(u.length() / sub - .01)); var nv := maxi(1, ceili(v.length() / sub - .01))
	var a := _arr(pt(o + (u + v) * .5)); var b: int = a.v.size()
	var su := (u.length() / tile) if tile > 0 else 1.0; var sv := (v.length() / tile) if tile > 0 else 1.0
	for j in nv + 1:
		for i in nu + 1:
			var fu := float(i) / nu; var fv := float(j) / nv
			var p := pt(o + u * fu + v * fv)
			var e := .01
			var pu := pt(o + u * (fu + e) + v * fv) - p; var pv := pt(o + u * fu + v * (fv + e)) - p
			_vert(a, p, pu.cross(pv).normalized(), pu.normalized(), Vector2(uvo.x + su * fu, -uvo.y - sv * fv))
	for j in nv:
		for i in nu:
			var q := b + j * (nu + 1) + i; var r := q + nu + 1
			a.i.append_array(PackedInt32Array([q, r, r + 1, q, r + 1, q + 1]))
			if solid:
				for k in [q, r, r + 1, q, r + 1, q + 1]:
					faces.append(a.v[k])

func quad2(o: Vector3, u: Vector3, v: Vector3) -> void:
	quad(o, u, v); quad(o + u, -u, v)

## Axis-aligned box in local space, c = centre of the base.
func box(c: Vector3, s: Vector3, bottom := false) -> void:
	var h := s * .5; var o := c + Vector3(0, h.y, 0)
	var X := Vector3(s.x, 0, 0); var Yy := Vector3(0, s.y, 0); var Z := Vector3(0, 0, s.z)
	quad(o + Vector3(-h.x, -h.y, h.z), X, Yy)
	quad(o + Vector3(h.x, -h.y, -h.z), -X, Yy)
	quad(o + Vector3(h.x, -h.y, h.z), -Z, Yy)
	quad(o + Vector3(-h.x, -h.y, -h.z), Z, Yy)
	quad(o + Vector3(-h.x, h.y, h.z), X, -Z)
	if bottom:
		quad(o + Vector3(-h.x, -h.y, -h.z), X, Z)

## Collision-only box (local space, base centre).
func col(c: Vector3, s: Vector3) -> void:
	var h := s * .5; var p := []
	for i in 8:
		p.append(pt(c + Vector3(h.x if i & 1 else -h.x, s.y if i & 2 else 0.0, h.z if i & 4 else -h.z)))
	for f in [[0, 1, 3, 2], [5, 4, 6, 7], [4, 0, 2, 6], [1, 5, 7, 3], [2, 3, 7, 6], [0, 4, 5, 1]]:
		for k in [0, 1, 2, 0, 2, 3]:
			faces.append(p[f[k]])

## Smooth loft. rings: [y, rx, rz, ox, oz] bottom to top (local space). sq>0 squares the section.
func loft(rings: Array, seg := 12, cap := true, sq := 0.0, ramp: Array = []) -> void:
	var a := _arr(pt(Vector3(0, rings[0][0], 0))); var b: int = a.v.size(); var nr := rings.size()
	var P := []
	for r in rings:
		var row := []
		for s in seg + 1:
			var an := TAU * s / seg; var c := cos(an); var d := sin(an)
			if sq > 0:
				var m := maxf(absf(c), absf(d)); c = lerpf(c, c / m, sq); d = lerpf(d, d / m, sq)
			row.append(pt(Vector3(c * r[1] + (r[3] if r.size() > 3 else 0.0), r[0], d * r[2] + (r[4] if r.size() > 4 else 0.0))))
		P.append(row)
	var base := tint
	for j in nr:
		if ramp.size() == nr:
			tint = ramp[j]
		for s in seg + 1:
			var s0 := (s - 1 + seg) % seg; var s1 := (s + 1) % seg
			var du: Vector3 = P[j][s1] - P[j][s0]; var dv: Vector3 = P[mini(j + 1, nr - 1)][s] - P[maxi(j - 1, 0)][s]
			var n := dv.cross(du)
			if n.length() < 1e-9:
				n = Vector3.UP if j > nr / 2 else Vector3.DOWN
			n = n.normalized()
			var t := tile if tile > 0 else 1.0
			_vert(a, P[j][s], n, (-du).normalized(), Vector2(-float(s) / seg * roundf(maxf(1, TAU * rings[nr / 2][1] / t)), -rings[j][0] / t))
	for j in nr - 1:
		for s in seg:
			var q := b + j * (seg + 1) + s; var r := q + seg + 1
			a.i.append_array(PackedInt32Array([q, q + 1, r + 1, q, r + 1, r]))
	if cap:
		for e in [[0, -1.0], [nr - 1, 1.0]]:
			if ramp.size() == nr:
				tint = ramp[e[0]]
			var c := Vector3.ZERO
			for s in seg: c += P[e[0]][s]
			c /= seg
			var cb: int = a.v.size(); var up := (pt(Vector3(0, 1, 0)) - pt(Vector3.ZERO)).normalized() * float(e[1])
			_vert(a, c, up, Vector3.RIGHT, Vector2(.5, .5))
			for s in seg + 1:
				_vert(a, P[e[0]][s], up, Vector3.RIGHT, Vector2(.5 + .5 * cos(TAU * s / seg), .5 + .5 * sin(TAU * s / seg)))
			for s in seg:
				if e[1] > 0: a.i.append_array(PackedInt32Array([cb, cb + 1 + s, cb + 2 + s]))
				else: a.i.append_array(PackedInt32Array([cb, cb + 2 + s, cb + 1 + s]))
	tint = base

func cyl(c: Vector3, r: float, h: float, seg := 10, r2 := -1.0) -> void:
	if r2 < 0: r2 = r
	loft([[c.y, r, r, c.x, c.z], [c.y + h, r2, r2, c.x, c.z]], seg)

## profile: Array of [r, y]
func lathe(c: Vector3, prof: Array, seg := 14, cap := true) -> void:
	var r := []
	for p in prof: r.append([c.y + p[1], p[0], p[0], c.x, c.z])
	loft(r, seg, cap)

func tube(p: Vector3, q: Vector3, r: float, seg := 6, r2 := -1.0) -> void:
	var d := q - p; var y := d.normalized(); var x := y.cross(Vector3(.13, .3, .94)).normalized()
	var keep := xf
	xf = xf * Transform3D(Basis(x, y, x.cross(y)), p)
	cyl(Vector3.ZERO, r, d.length(), seg, r2)
	xf = keep

func ball(c: Vector3, r: Vector3, seg := 10, rows := 6) -> void:
	var a := []
	for i in rows + 1:
		var t := -PI / 2 + PI * i / rows
		a.append([c.y + sin(t) * r.y, maxf(.0005, cos(t)) * r.x, maxf(.0005, cos(t)) * r.z, c.x, c.z])
	loft(a, seg, false)

## Local sub-transform helper: with(pos, yaw, func)
func at(p: Vector3, yaw: float, f: Callable, pitch := 0.0, roll := 0.0) -> void:
	var keep := xf
	xf = xf * Transform3D(Basis.from_euler(Vector3(pitch, yaw, roll)), p)
	f.call()
	xf = keep

static func mesh_from(a: Dictionary, colors := PackedColorArray()) -> ArrayMesh:
	var m := ArrayMesh.new(); var A := []; A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = a.v; A[Mesh.ARRAY_NORMAL] = a.n; A[Mesh.ARRAY_TANGENT] = a.t
	A[Mesh.ARRAY_TEX_UV] = a.uv; A[Mesh.ARRAY_TEX_UV2] = a.uv2; A[Mesh.ARRAY_CUSTOM0] = a.c0; A[Mesh.ARRAY_INDEX] = a.i
	if colors.size(): A[Mesh.ARRAY_COLOR] = colors
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return m

## All chunks merged into one mesh (runtime dynamic objects).
func single() -> ArrayMesh:
	if chunks.is_empty(): return ArrayMesh.new()
	var a: Dictionary = chunks.values()[0].duplicate(true)
	for c in chunks.values().slice(1): # an object standing on the origin spans several spatial chunks
		var o: int = a.v.size()
		for k in ["v", "n", "t", "uv", "uv2", "c0"]: a[k].append_array(c[k])
		for x in c.i: a.i.append(x + o)
	return mesh_from(a)
