extends SceneTree
## characters/baked/<kind>.bin (from tools/make_people.py) -> <kind>_{head,eye,body}.res with LODs. Args after --: file stems (<kind>_head, <kind>_body) (default all)
const FL := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
func _init() -> void:
	var D := "res://characters/baked/"; var ks := OS.get_cmdline_user_args()
	if ks.is_empty():
		for f in DirAccess.get_files_at(D): if f.ends_with(".bin") and (OS.get_environment("PART") == "" or f.contains(OS.get_environment("PART"))): ks.append(f.get_basename())
	for k in ks:
		var b := FileAccess.get_file_as_bytes(D + k + ".bin"); var n := b.decode_u32(0); var h: Dictionary = JSON.parse_string(b.slice(4, 4 + n).get_string_from_utf8()); var info := k
		for part in h:
			var e: Dictionary = h[part]; var g := func(q: String) -> PackedFloat32Array: return b.slice(4 + n + int(e[q][0]), 4 + n + int(e[q][0]) + int(e[q][1]) * 4).to_float32_array()
			var t := b.slice(4 + n + int(e.t[0]), 4 + n + int(e.t[0]) + int(e.t[1]) * 4).to_int32_array(); var p: PackedFloat32Array = g.call("p"); var nr: PackedFloat32Array = g.call("n"); var ti: PackedFloat32Array = g.call("tint"); var c := p.size() / 3; var ex: PackedFloat32Array = g.call("slot") if part == "body" else (g.call("d") if e.has("d") else p)
			var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var U2 := PackedVector2Array(); var C := PackedByteArray(); var body: bool = part == "body"
			var uv: PackedFloat32Array = [] if body else g.call("uv"); var w: PackedFloat32Array = [] if body else g.call("w"); var ly: PackedFloat32Array = g.call("layer") if body else PackedFloat32Array()
			for i in c:
				V.append(Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2])); N.append(Vector3(nr[i * 3], nr[i * 3 + 1], nr[i * 3 + 2]).normalized()); for j in 3: C.append(int(clampf(Color(ti[i * 3 + j], 0, 0).linear_to_srgb().r, 0, 1) * 255 + .5))
				C.append(255)
				if body: var q := N[i].abs(); q = q * q * q * q; q /= q.x + q.y + q.z; U.append(Vector2(q.x, q.y)); U2.append(Vector2(ly[i], ex[i]))
				else: U.append(Vector2(uv[i * 2], uv[i * 2 + 1])); U2.append(Vector2(-1.0 if uv[i * 2] > -.5 else (-2.0 if uv[i * 2] > -1.5 else -3.0), w[i]))
			var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_TEX_UV2] = U2; a[Mesh.ARRAY_CUSTOM0] = C; a[Mesh.ARRAY_CUSTOM1] = p if body else ex; a[Mesh.ARRAY_INDEX] = t
			if body:
				var bn := PackedInt32Array(); for x in g.call("bones"): bn.append(int(x))
				a[Mesh.ARRAY_BONES] = bn; a[Mesh.ARRAY_WEIGHTS] = g.call("weights"); a = _slim(a, 11000)
			var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", FL)
			if part != "eye": im.generate_lods(60, 25, [])
			var m := im.get_mesh(); ResourceSaver.save(m, D + k.rsplit("_", true, 1)[0] + "_" + part + ".res", ResourceSaver.FLAG_COMPRESS); info += "  %s %dv %dt %dlod" % [part, a[Mesh.ARRAY_VERTEX].size(), a[Mesh.ARRAY_INDEX].size() / 3, im.get_surface_lod_count(0)]
		print(info)
	quit()
## replace the dense surface by the simplified one closest to `goal` triangles and drop unused vertices
func _slim(a: Array, goal: int) -> Array:
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", FL); im.generate_lods(60, 25, []); var best: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for l in im.get_surface_lod_count(0): var q := im.get_surface_lod_indices(0, l); if q.size() / 3 > goal * .72: if q.size() < best.size(): best = q
	var map := {}; var idx := PackedInt32Array(); for i in best: if not map.has(i): map[i] = map.size()
	for i in best: idx.append(map[i])
	var o := a.duplicate(); o[Mesh.ARRAY_INDEX] = idx; var c: int = a[Mesh.ARRAY_VERTEX].size()
	for s in a.size():
		if a[s] == null or s == Mesh.ARRAY_INDEX: continue
		var n: int = a[s].size() / c; var r = a[s].duplicate(); r.resize(map.size() * n); var j := 0
		var src = a[s]
		for i in map:
			for x in n: r[j * n + x] = src[i * n + x]
			j += 1
		o[s] = r
	return o
