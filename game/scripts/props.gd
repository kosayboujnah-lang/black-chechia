class_name Props
extends Geo
## Grid plan -> architecture, plus a library of Tunisian furniture and street props.

const PLASTER := 0; const OCHRE := 1; const STONE := 2; const COBBLE := 3; const WOOD := 4; const DOOR := 5; const SHUTTER := 6
const ZELLIJ := 7; const CHECK := 8; const CEMENT := 9; const RUG := 10; const CLOTH := 11; const METAL := 12; const BEAMS := 13
const BRICK := 14; const LATTICE := 15; const PAPER := 16; const CHAR := 17; const BOARD := 18; const LEAF := 19; const FELT := 20
const PANES := 21; const PLAIN := 22; const EARTH := 23
const BLUE := Color(.16, .4, .72); const DKBLUE := Color(.1, .24, .46); const BROWN := Color(.5, .33, .2); const DARK := Color(.16, .13, .11)
const CREAM := Color(.95, .9, .8); const RED := Color(.68, .12, .1); const GREEN := Color(.18, .42, .28); const GOLD := Color(.85, .62, .25)
const SKY := 99.0

var cell := 1.0
var rows: PackedStringArray = []
var leg := {}
var lamps := []      # {p, c, e, r}
var marks := {}      # name -> Transform3D
var doors := []      # {id, xf, w, h, kind, tint}
var texts := []      # {t, xf, s, c, o}
var things := []     # generic dynamic spawns {kind, id, xf, ...}
var sun := Vector3.ZERO; var sun_c := Color.BLACK
var rng := RandomNumberGenerator.new()

func build() -> void:
	pass

func top_h(_x: int, _z: int) -> float:
	return 6.0

func ch(x: int, z: int) -> String:
	if z < 0 or z >= rows.size() or x < 0 or x >= rows[z].length(): return "#"
	return rows[z][x]

func lg(c: String) -> Dictionary:
	return leg.get(c, leg.get(" ", {}))

func open(x: int, z: int) -> bool:
	return ch(x, z) != "#"

func ctr(x: float, z: float, y := 0.0) -> Vector3:
	return Vector3((x + .5) * cell, y, (z + .5) * cell)

func find(c: String) -> Vector2i:
	for z in rows.size():
		var x := rows[z].find(c)
		if x >= 0: return Vector2i(x, z)
	push_error("cell not found " + c); return Vector2i.ZERO

func wall_h(x: int, z: int) -> float:
	return top_h(x, z)

func plan() -> void:
	raw = false; solid = true
	var D := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	for z in rows.size():
		for x in rows[z].length():
			if not open(x, z): continue
			var L := lg(ch(x, z)); var f: float = L.get("f", 0.0); var c: float = L.get("c", SKY)
			if L.has("r"): region = L.r
			mat(L.get("fl", COBBLE), L.get("ft", Color.WHITE), L.get("fs", 2.0))
			quad(Vector3(x * cell, f, (z + 1) * cell), Vector3(cell, 0, 0), Vector3(0, 0, -cell), Vector2(x * cell / tile, z * cell / tile * -1))
			if c < SKY:
				mat(L.get("cl", PLASTER), L.get("ct", Color.WHITE), L.get("cs", 2.0))
				quad(Vector3(x * cell, c, z * cell), Vector3(cell, 0, 0), Vector3(0, 0, cell))
			for d in 4:
				var n: Vector2i = Vector2i(x, z) + D[d]; var segs := []
				var hi := c
				if open(n.x, n.y):
					var M := lg(ch(n.x, n.y)); var nf: float = M.get("f", 0.0); var nc: float = M.get("c", SKY)
					if nf > f: segs.append([f, nf])
					if nc < c: segs.append([nc, c if c < SKY else top_h(n.x, n.y)])
				else:
					if hi >= SKY: hi = wall_h(n.x, n.y)
					segs.append([f, hi])
				for s in segs:
					_wall(x, z, d, s[0], s[1], L)
	region = ""

func _wall(x: int, z: int, d: int, y0: float, y1: float, L: Dictionary) -> void:
	var o: Vector3; var u: Vector3
	match d:
		0: o = Vector3(x, 0, z); u = Vector3(1, 0, 0)
		1: o = Vector3(x + 1, 0, z); u = Vector3(0, 0, 1)
		2: o = Vector3(x + 1, 0, z + 1); u = Vector3(-1, 0, 0)
		3: o = Vector3(x, 0, z + 1); u = Vector3(0, 0, -1)
	o *= cell; u *= cell
	var along := o.dot(u.normalized().abs()) * signf(u.x + u.z)
	var dh: float = L.get("d", 0.0)
	var wt: Color = L.get("wt", Color.WHITE)
	if dh > y0:
		mat(L.get("dl", ZELLIJ), L.get("dt", Color.WHITE), L.get("ds", .8))
		var e := minf(dh, y1)
		quad(o + Vector3(0, y0, 0), u, Vector3(0, e - y0, 0), Vector2(along / tile, y0 / tile)); y0 = e
	if y1 > y0 + .001:
		mat(L.get("w", PLASTER), wt, L.get("ws", 2.5))
		quad(o + Vector3(0, y0, 0), u, Vector3(0, y1 - y0, 0), Vector2(along / tile, y0 / tile))

## Rigid placement in plan space, following the warp.
func put(p: Vector3, yaw := 0.0) -> void:
	var a := warp(p); var b := warp(p + Vector3(.2, 0, 0)) - a
	xf = Transform3D(Basis(Vector3.UP, yaw + atan2(-b.z, b.x)), a); raw = true; solid = false

## Place on the wall of cell (x,z) facing direction d (0=N wall,1=E,2=S,3=W); +Z leaves the wall.
func wall(x: float, z: float, d: int, side := 0.0) -> void:
	var c := ctr(x, z)
	var off: Vector3 = [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0)][d] * cell * .5
	var r: Vector3 = [Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 0, -1)][d]
	put(c + off + r * side, [0.0, -PI / 2, PI, PI / 2][d])

func mark(id: String, p := Vector3.ZERO, yaw := 0.0) -> void:
	marks[id] = xf * Transform3D(Basis(Vector3.UP, yaw), p)

func lamp(p: Vector3, c := Color(1, .72, .4), e := 1.0, r := 6.0) -> void:
	lamps.append({p = pt(p), c = c, e = e, r = r})

func text(s: String, p: Vector3, size := .3, c := Color.WHITE, yaw := 0.0, pitch := 0.0) -> void:
	texts.append({t = s, xf = xf * Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0)), p), s = size, c = c})

func thing(kind: String, id: String, p := Vector3.ZERO, yaw := 0.0, extra := {}) -> void:
	var e := extra.duplicate(); e.kind = kind; e.id = id; e.xf = xf * Transform3D(Basis(Vector3.UP, yaw), p); things.append(e)

# ---------- openings ----------
func arch(w: float, h: float, depth := .3, t := Color.WHITE, l := STONE) -> void:
	## horseshoe-ish stone surround standing proud of the wall
	mat(l, t, 1.2); var r := w * .5; var n := 10; var th := .2
	box(Vector3(-r - th * .5, 0, depth * .2), Vector3(th, h - r, depth * .4)); box(Vector3(r + th * .5, 0, depth * .2), Vector3(th, h - r, depth * .4))
	for i in n:
		var a := PI * i / n; var b := PI * (i + 1) / n
		var p := Vector3(cos(a) * r, h - r + sin(a) * r, 0); var q := Vector3(cos(b) * r, h - r + sin(b) * r, 0)
		var P := Vector3(cos(a) * (r + th), h - r + sin(a) * (r + th), 0); var Q := Vector3(cos(b) * (r + th), h - r + sin(b) * (r + th), 0)
		var z := Vector3(0, 0, depth * .4)
		quad(p + z, P - p, q - p); quad(P + z, -z, Q - P)

func door_flat(t := BLUE, w := 1.5, h := 2.5, number := "") -> void:
	## decorative closed studded door
	arch(w + .1, h + .35, .3)
	mat(DOOR, t, 0)
	quad(Vector3(-w * .5, 0, .03), Vector3(w * .5, 0, 0), Vector3(0, h, 0)); quad(Vector3(0, 0, .03), Vector3(w * .5, 0, 0), Vector3(0, h, 0))
	mat(PLAIN, t * .5, 0); quad(Vector3(-.02, 0, .035), Vector3(.04, 0, 0), Vector3(0, h, 0))
	mat(PLAIN, t * .7, 0)
	quad(Vector3(-w * .5, h, .03), Vector3(w, 0, 0), Vector3(0, .3, 0))
	mat(METAL, Color(.5, .42, .3), .5)
	for s in [-.14, .14]: ball(Vector3(s, 1.15, .06), Vector3(.05, .05, .03), 8, 4)
	mat(STONE, Color.WHITE, 1); box(Vector3(0, 0, .15), Vector3(w + .5, .1, .3))
	if number != "": plate(number, Vector3(w * .5 + .38, 1.9, .03))

func plate(s: String, p: Vector3) -> void:
	mat(PLAIN, Color(.12, .25, .5), 0); box(p - Vector3(0, .1, 0), Vector3(.26, .2, .02)); text(s, p + Vector3(0, 0, .015), .13)

func window(y := 1.6, w := .9, h := 1.2, t := BLUE, lit := 0.0, grille := true) -> void:
	mat(PANES, Color(1, .8, .5) if lit > 0 else Color(.12, .14, .18), 0, lit); quad(Vector3(-w * .5, y, .02), Vector3(w, 0, 0), Vector3(0, h, 0))
	mat(WOOD, t, .6); var f := .07
	box(Vector3(-w * .5, y, .04), Vector3(f, h, .1)); box(Vector3(w * .5, y, .04), Vector3(f, h, .1))
	box(Vector3(0, y - f, .06), Vector3(w + .3, f, .16)); box(Vector3(0, y + h, .04), Vector3(w + .1, f, .1))
	if grille:
		mat(METAL, t * .8, .5)
		for i in 5: box(Vector3(lerpf(-w * .5, w * .5, (i + .5) / 5), y, .13), Vector3(.018, h, .018))
		for i in 3: box(Vector3(0, y + h * (i + .5) / 3, .13), Vector3(w, .018, .018))
	if lit > 0: lamp(Vector3(0, y + h * .5, .4), Color(1, .72, .42), lit * .7, 4)

func mashrabiya(y := 3.0, t := BLUE) -> void:
	## projecting wooden balcony window (gannaria)
	mat(LATTICE, t, .8); box(Vector3(0, y, .3), Vector3(1.4, 1.5, .6), true)
	mat(WOOD, t * .8, .6); box(Vector3(0, y - .12, .32), Vector3(1.6, .12, .7), true); box(Vector3(0, y + 1.5, .34), Vector3(1.7, .1, .78), true)
	for s in [-.55, .55]: tube(Vector3(s, y - .6, 0), Vector3(s, y - .12, .5), .05, 5)

func shutter(sign_t := "", w := 2.2, h := 2.4, t := Color(.35, .5, .68)) -> void:
	mat(SHUTTER, t, 1.6); quad(Vector3(-w * .5, 0, .04), Vector3(w, 0, 0), Vector3(0, h, 0))
	mat(WOOD, t * .7, .8); box(Vector3(-w * .5 - .06, 0, .06), Vector3(.12, h, .12)); box(Vector3(w * .5 + .06, 0, .06), Vector3(.12, h, .12)); box(Vector3(0, h, .1), Vector3(w + .3, .16, .2))
	if sign_t != "": board(sign_t, Vector3(0, h + .55, .1), w)

func board(s: String, p: Vector3, w := 2.0, bg := Color(.14, .3, .24), fg := Color(1, .9, .62)) -> void:
	mat(WOOD, bg, 1); box(p - Vector3(0, .24, 0), Vector3(w, .48, .06)); mat(WOOD, GOLD * .8, 1)
	box(p + Vector3(0, .24, .01), Vector3(w + .06, .04, .08)); box(p + Vector3(0, -.28, .01), Vector3(w + .06, .04, .08))
	text(s, p + Vector3(0, 0, .045), .34, fg)

func awning(w := 2.4, d := 1.3, y := 2.75, a := Color(.75, .2, .16), b := CREAM) -> void:
	for i in 6:
		mat(CLOTH, a if i % 2 == 0 else b, 1); var x := -w * .5 + w * i / 6
		quad2(Vector3(x, y - .35, d), Vector3(w / 6, 0, 0), Vector3(0, .35, -d)); quad2(Vector3(x, y - .5, d), Vector3(w / 6, 0, 0), Vector3(0, .15, 0))

func shop(sign_t: String, goods: String, w := 2.6, h := 2.4, a := Color(.75, .2, .16)) -> void:
	## lit niche drawn in front of the wall: counter + shelves
	mat(WOOD, Color(.34, .24, .16), 1); quad(Vector3(-w * .5, 0, .03), Vector3(w, 0, 0), Vector3(0, h, 0))
	mat(STONE, Color.WHITE, 1); box(Vector3(-w * .5 - .1, 0, .15), Vector3(.2, h, .3)); box(Vector3(w * .5 + .1, 0, .15), Vector3(.2, h, .3)); box(Vector3(0, h, .15), Vector3(w + .4, .2, .3), true)
	for y in [.9, 1.4, 1.9]:
		mat(WOOD, BROWN, .8); box(Vector3(0, y, .14), Vector3(w, .03, .24), true)
		var x := -w * .5 + .15
		while x < w * .5 - .1:
			at(Vector3(x, y + .03, .15), 0, good.bind(goods)); x += .17 + rng.randf() * .06
	mat(WOOD, BROWN, .9); box(Vector3(0, 0, .75), Vector3(w * .9, .85, .4)); col(Vector3(0, 0, .5), Vector3(w, 1.2, .95))
	mat(ZELLIJ, Color.WHITE, .8); quad(Vector3(-w * .45, .05, .955), Vector3(w * .9, 0, 0), Vector3(0, .72, 0))
	for i in 4: at(Vector3(-w * .33 + i * w * .22, .85, .75), 0, good.bind(goods))
	awning(w + .3, 1.35, h + .45, a); board(sign_t, Vector3(0, h + .8, .1), w)
	lamp(Vector3(0, h - .1, .9), Color(1, .75, .42), 1.1, 6); bulb(Vector3(0, h - .15, .9))

func bulb(p: Vector3) -> void:
	mat(PLAIN, Color(1, .85, .55), 0, 1.5); ball(p, Vector3(.05, .07, .05), 6, 4)
	mat(PLAIN, Color(.1, .1, .1), 0); tube(p + Vector3(0, .06, 0), p + Vector3(0, .4, 0), .008, 4)

func good(kind: String) -> void:
	var r := rng.randf()
	match kind:
		"spice":
			mat(CLOTH, CREAM * .8, 1); cyl(Vector3.ZERO, .07, .14, 8, .08); mat(EARTH, [Color(1, .5, .1) * 1.6, Color(1.6, .3, .15), Color(1.5, 1.2, .3), Color(.7, .9, .3)][int(r * 4)], .4); cyl(Vector3(0, .13, 0), .07, .07, 8, .005)
		"cloth":
			mat(CLOTH, Color.from_hsv(r, .5, .75), .5); box(Vector3.ZERO, Vector3(.16, .06 + r * .22, .18))
		"chechia":
			for i in 1 + int(r * 3): at(Vector3(0, i * .05, 0), 0, chechia.bind(RED))
		"copper":
			mat(METAL, Color(1.3, .7, .35), .5); lathe(Vector3.ZERO, [[.05, 0], [.08, .06], [.05, .14], [.03, .18], [.05, .2]], 8)
		"pot":
			mat(ZELLIJ if r > .5 else PLAIN, Color.WHITE if r > .5 else BLUE, .3); lathe(Vector3.ZERO, [[.04, 0], [.08, .08], [.06, .16], [.03, .2], [.04, .22]], 8)
		_:
			mat(PAPER if r > .5 else PLAIN, Color.from_hsv(r, .45, .8), .3); box(Vector3.ZERO, Vector3(.1, .12 + r * .12, .1))

func chechia(c := Color(.045, .042, .05), s := 1.0) -> void:
	mat(FELT, c, .3)
	lathe(Vector3.ZERO, [[.098 * s, 0], [.102 * s, .012 * s], [.1 * s, .05 * s], [.094 * s, .088 * s], [.08 * s, .1 * s], [.03 * s, .104 * s]], 18)
	mat(FELT, c * .8, .3); cyl(Vector3(0, .1 * s, 0), .006 * s, .016 * s, 5)

# ---------- street ----------
func pot_plant(h := 1.0, t := Color(.8, .45, .3)) -> void:
	mat(PLAIN, t, 0); lathe(Vector3.ZERO, [[.14, 0], [.2, .22], [.23, .34], [.21, .36]], 10)
	mat(LEAF, Color(1, 1.1, .9), .7); ball(Vector3(0, .3 + h * .4, 0), Vector3(.32, h * .42, .32), 9, 6); ball(Vector3(.12, .4 + h * .6, .06), Vector3(.22, h * .25, .24), 7, 5)
	col(Vector3.ZERO, Vector3(.4, .8, .4))

func bougain(w := 2.0, y := 3.0) -> void:
	for i in 9:
		mat(LEAF, Color(1.6, .35, 1.1) if i % 3 else Color(.8, 1, .7), .5)
		ball(Vector3(rng.randf_range(-w, w) * .5, y - rng.randf() * 1.3, .12), Vector3(.35, .3, .2), 7, 4)

func street_lamp(y := 3.2, on := 1.0) -> void:
	mat(METAL, Color(.18, .18, .2), 1); tube(Vector3(0, y, 0), Vector3(0, y + .1, .5), .025, 5)
	mat(METAL, Color(.15, .15, .17), 1); lathe(Vector3(0, y - .12, .55), [[.05, .28], [.17, .22], [.15, .2]], 6); lathe(Vector3(0, y - .26, .55), [[.03, 0], [.08, .02]], 6)
	mat(PLAIN, Color(1, .78, .42), 0, on * 1.3); lathe(Vector3(0, y - .24, .55), [[.07, 0], [.13, .32]], 6)
	if on > 0: lamp(Vector3(0, y - .3, .6), Color(1, .68, .34), 1.8 * on, 8.5)

func cable(a: Vector3, b: Vector3, sag := .4) -> void:
	mat(PLAIN, Color(.05, .05, .05), 0); var p := a
	for i in 6:
		var t := (i + 1) / 6.0; var q := a.lerp(b, t) - Vector3(0, sag * 4 * t * (1 - t), 0); tube(p, q, .012, 3); p = q

func laundry(a: Vector3, b: Vector3) -> void:
	cable(a, b, .2)
	for i in 5:
		var t := (i + 1) / 6.5; var q := a.lerp(b, t) - Vector3(0, .8 * t * (1 - t), 0); var d := (b - a).normalized() * rng.randf_range(.4, .7)
		mat(CLOTH, Color.from_hsv(rng.randf(), .35, .85), 1); quad2(q - Vector3(0, rng.randf_range(.6, .95), 0), d, Vector3(0, .9, 0))

func crate(s := .5, t := Color(.8, .6, .4)) -> void:
	mat(WOOD, t, .5); box(Vector3.ZERO, Vector3(s, s * .7, s)); col(Vector3.ZERO, Vector3(s, s * .7, s))

func bench(w := 1.4) -> void:
	mat(STONE, Color(1.05, 1, .95), .9); box(Vector3.ZERO, Vector3(w, .42, .45)); col(Vector3.ZERO, Vector3(w, .42, .45))

func fountain() -> void:
	mat(STONE, Color.WHITE, 1); loft([[0, 1.3, 1.3], [.55, 1.3, 1.3], [.6, 1.38, 1.38], [.66, 1.38, 1.38], [.66, 1.1, 1.1], [.4, 1.05, 1.05]], 8, false)
	mat(ZELLIJ, Color.WHITE, .7); loft([[.05, 1.32, 1.32], [.5, 1.32, 1.32]], 8, false)
	mat(PLAIN, Color(.1, .22, .26), 0); cyl(Vector3(0, .38, 0), 1.08, .1, 8)
	mat(STONE, Color.WHITE, 1); lathe(Vector3(0, .4, 0), [[.18, 0], [.1, .3], [.1, .7], [.4, .85], [.42, .9]], 10)
	col(Vector3.ZERO, Vector3(2.3, 1.2, 2.3))

func cafe_table(t := Color(.55, .35, .2)) -> void:
	mat(METAL, Color(.2, .2, .2), 1); cyl(Vector3.ZERO, .2, .03, 10); cyl(Vector3(0, .03, 0), .025, .68, 6)
	mat(WOOD, t, .6); cyl(Vector3(0, .7, 0), .34, .035, 14); col(Vector3.ZERO, Vector3(.5, .75, .5))
	for i in 2: at(Vector3(-.12 + i * .22, .735, .04 - i * .1), 0, tea_glass)

func tea_glass() -> void:
	mat(PLAIN, Color(.45, .2, .06), 0); cyl(Vector3.ZERO, .022, .07, 7, .03); mat(PLAIN, CREAM, 0); cyl(Vector3(0, -.004, 0), .045, .006, 8)

func chair(t := Color(.2, .38, .62), l := WOOD) -> void:
	mat(l, t, .5)
	for x in [-.17, .17]:
		for z in [-.17, .17]: box(Vector3(x, 0, z), Vector3(.035, .45 if z > 0 else .92, .035))
	box(Vector3(0, .43, 0), Vector3(.41, .035, .41), true); box(Vector3(0, .78, -.17), Vector3(.36, .1, .025), true); box(Vector3(0, .6, -.17), Vector3(.36, .07, .025), true)
	col(Vector3.ZERO, Vector3(.4, .9, .4))

func palm(h := 5.0) -> void:
	mat(WOOD, Color(.6, .48, .36), .4); loft([[0, .22, .22], [h * .5, .15, .15, .12, 0], [h, .14, .14, .2, .05]], 8)
	for i in 11:
		var a := TAU * i / 11; var p := Vector3(.2, h, .05); var d := Vector3(cos(a), 0, sin(a)); var s := d.cross(Vector3.UP) * .28
		mat(LEAF, Color(.9, 1, .7), .6)
		var q := p + d * 1.1 + Vector3(0, .45, 0); var r := q + d * 1.1 - Vector3(0, .7, 0)
		quad2(p - s * .3, s * .6, q - p); quad2(q - s, s * 2, r - q)
	col(Vector3.ZERO, Vector3(.4, 3, .4))

# ---------- home ----------
func table(w := 1.2, d := .7, h := .74, t := BROWN) -> void:
	mat(WOOD, t, .8); box(Vector3(0, h - .04, 0), Vector3(w, .04, d), true)
	for x in [-1, 1]:
		for z in [-1, 1]: box(Vector3(x * (w * .5 - .05), 0, z * (d * .5 - .05)), Vector3(.055, h - .04, .055))
	mat(WOOD, t * .85, .8); box(Vector3(0, h - .13, 0), Vector3(w - .08, .09, d - .08))
	col(Vector3.ZERO, Vector3(w, h, d))

func meida() -> void: ## low round table
	mat(WOOD, BROWN, .7); cyl(Vector3(0, .3, 0), .5, .04, 18); cyl(Vector3.ZERO, .3, .3, 10, .26); col(Vector3.ZERO, Vector3(.85, .34, .85))

func bed(t := Color(.7, .75, .85)) -> void:
	mat(WOOD, BROWN * .8, .9); box(Vector3.ZERO, Vector3(1.4, .32, 2)); box(Vector3(0, 0, -1.02), Vector3(1.5, 1.15, .07)); box(Vector3(0, 0, 1.02), Vector3(1.5, .55, .07))
	mat(CLOTH, CREAM, .8); loft([[.32, .69, .98], [.36, .7, .99], [.5, .69, .98], [.53, .62, .92]], 20, true, 1.0)
	mat(RUG, t, 1.1); loft([[.5, .705, .66, 0, .32], [.56, .69, .65, 0, .32], [.575, .6, .6, 0, .32]], 20, true, 1.0)
	mat(CLOTH, Color(1, 1, 1), .5)
	for x in [-.33, .33]: loft([[.52, .24, .15, x, -.72], [.58, .29, .2, x, -.72], [.64, .26, .17, x, -.72], [.67, .15, .08, x, -.72]], 12, true, .5)
	col(Vector3.ZERO, Vector3(1.45, .6, 2.1))

func sedari(w := 2.4, t := Color(.62, .2, .18)) -> void: ## Tunisian banquette
	mat(WOOD, BROWN, .8); box(Vector3(0, 0, 0), Vector3(w, .24, .75))
	mat(CLOTH, t, .7); box(Vector3(0, .24, 0), Vector3(w, .2, .78))
	mat(RUG, Color.WHITE, 1.4); quad(Vector3(-w * .5, .445, .39), Vector3(w, 0, 0), Vector3(0, 0, -.5)); quad(Vector3(-w * .5, .24, .392), Vector3(w, 0, 0), Vector3(0, .205, 0))
	var n := int(w / .6)
	for i in n:
		mat(CLOTH, t if i % 2 else CREAM * .9, .5); at(Vector3(-w * .5 + w * (i + .5) / n, .44, -.27), 0, func(): loft([[0, .2, .06], [.08, .26, .1], [.34, .26, .1], [.42, .2, .05]], 12, true, .6), -.18)
	col(Vector3.ZERO, Vector3(w, .5, .8))

func wardrobe(t := Color(.42, .27, .17)) -> void:
	mat(WOOD, t, 1); box(Vector3.ZERO, Vector3(1.3, 2.05, .55)); box(Vector3(0, 2.05, 0), Vector3(1.4, .1, .62))
	mat(WOOD, t * .75, .7)
	for s in [-.32, .32]: box(Vector3(s, .12, .28), Vector3(.58, 1.82, .03))
	mat(METAL, GOLD, .3); for s in [-.05, .05]: ball(Vector3(s, 1.05, .31), Vector3(.02, .035, .02), 6, 4)
	col(Vector3.ZERO, Vector3(1.35, 2.1, .6))

func dresser(t := BROWN) -> void:
	mat(WOOD, t, .8); box(Vector3.ZERO, Vector3(1.1, .85, .45)); mat(WOOD, t * .75, .8)
	for i in 3: box(Vector3(0, .06 + i * .26, .23), Vector3(1, .22, .02)); 
	mat(METAL, GOLD, .3)
	for i in 3: box(Vector3(0, .16 + i * .26, .25), Vector3(.14, .02, .02))
	col(Vector3.ZERO, Vector3(1.1, .9, .5))

func tv_stand() -> void:
	mat(WOOD, BROWN * .7, .8); box(Vector3.ZERO, Vector3(1.1, .5, .45)); mat(PLAIN, Color(.09, .09, .1), 0); box(Vector3(0, .5, 0), Vector3(.72, .56, .42)); box(Vector3(0, .53, -.24), Vector3(.5, .4, .16))
	mat(METAL, Color(.6, .6, .6), .3); tube(Vector3(0, 1.06, -.1), Vector3(-.3, 1.5, -.1), .006, 4); tube(Vector3(0, 1.06, -.1), Vector3(.25, 1.55, -.1), .006, 4)
	col(Vector3.ZERO, Vector3(1.1, 1.1, .5))

func kitchen_counter(w := 2.4) -> void:
	mat(PLASTER, Color.WHITE, 2); box(Vector3.ZERO, Vector3(w, .82, .6)); mat(WOOD, Color(.45, .6, .7), .6)
	var n := int(w / .6)
	for i in n: box(Vector3(-w * .5 + w * (i + .5) / n, .1, .3), Vector3(w / n - .05, .66, .02))
	mat(CHECK, Color(1.1, 1.1, 1.1), 1.5); box(Vector3(0, .82, .01), Vector3(w + .04, .05, .64), true); col(Vector3.ZERO, Vector3(w, .87, .62))

func sink(x := 0.0) -> void:
	mat(PLAIN, Color(.8, .82, .84), 0); box(Vector3(x, .87, .02), Vector3(.5, .012, .4)); mat(PLAIN, Color(.3, .32, .34), 0); box(Vector3(x, .882, .02), Vector3(.4, .004, .3))
	mat(METAL, Color(1.4, 1.4, 1.45), .3); tube(Vector3(x, .87, -.2), Vector3(x, 1.1, -.2), .014, 6); tube(Vector3(x, 1.1, -.2), Vector3(x, 1.08, -.04), .012, 6)

func stove() -> void:
	mat(PLAIN, Color(.85, .85, .82), 0); box(Vector3.ZERO, Vector3(.6, .86, .58)); mat(PLAIN, Color(.08, .08, .09), 0); box(Vector3(0, .15, .29), Vector3(.48, .4, .015)); box(Vector3(0, .86, 0), Vector3(.56, .02, .52))
	for x in [-.14, .14]:
		for z in [-.12, .12]: mat(METAL, Color(.25, .25, .25), .3); cyl(Vector3(x, .88, z), .075, .02, 10)
	mat(PLAIN, Color(.2, .2, .2), 0)
	for i in 4: ball(Vector3(-.2 + i * .13, .72, .3), Vector3(.022, .022, .02), 6, 4)
	col(Vector3.ZERO, Vector3(.6, .9, .6))

func fridge() -> void:
	mat(PLAIN, Color(.82, .84, .82), 0); box(Vector3.ZERO, Vector3(.65, 1.65, .62)); mat(PLAIN, Color(.7, .72, .7), 0); box(Vector3(0, 1.12, .315), Vector3(.62, .015, .01)); mat(METAL, Color(1.2, 1.2, 1.2), .3); box(Vector3(-.25, .7, .33), Vector3(.03, .35, .03)); col(Vector3.ZERO, Vector3(.65, 1.65, .65))

func toilet() -> void:
	mat(PLAIN, Color(.88, .88, .86), 0); loft([[0, .13, .2], [.2, .12, .18], [.38, .2, .26], [.41, .2, .26]], 14); box(Vector3(0, .36, -.3), Vector3(.38, .4, .17)); col(Vector3(0, 0, -.1), Vector3(.4, .75, .6))

func bathtub() -> void:
	mat(PLAIN, Color(.86, .86, .84), 0); loft([[0, .33, .7], [.1, .36, .76], [.55, .4, .82], [.56, .33, .74], [.15, .28, .66]], 20, true, .55); col(Vector3.ZERO, Vector3(.8, .56, 1.6))

func basin() -> void:
	mat(PLAIN, Color(.88, .88, .86), 0); cyl(Vector3.ZERO, .09, .7, 10, .07); loft([[.68, .1, .1], [.76, .26, .2], [.84, .28, .22], [.84, .22, .16], [.78, .15, .1]], 14, false)
	mat(METAL, Color(1.4, 1.4, 1.4), .3); tube(Vector3(0, .84, -.17), Vector3(0, .98, -.06), .013, 6); col(Vector3.ZERO, Vector3(.5, .85, .4))

func mirror(p: Vector3, w := .6, h := .8) -> void:
	mat(WOOD, GOLD * .7, .4); box(p - Vector3(0, h * .5 + .04, 0), Vector3(w + .08, h + .08, .03)); mat(PLAIN, Color(.2, .24, .28), 0); quad(p + Vector3(-w * .5, -h * .5, .02), Vector3(w, 0, 0), Vector3(0, h, 0))

func kanoun() -> void: ## terracotta brazier
	mat(PLAIN, Color(.6, .32, .2), 0); lathe(Vector3.ZERO, [[.13, 0], [.16, .04], [.1, .1], [.2, .2], [.22, .26], [.18, .26], [.1, .2]], 14, false); for i in 3:
		var a := TAU * i / 3; box(Vector3(cos(a) * .2, .25, sin(a) * .2), Vector3(.05, .05, .05))
	col(Vector3.ZERO, Vector3(.4, .3, .4))

func rug(w := 2.4, d := 1.6, t := Color.WHITE) -> void:
	mat(RUG, t, 1.2); box(Vector3(0, .002, 0), Vector3(w, .012, d)); mat(CLOTH, CREAM, .2)
	for s in [-1, 1]: box(Vector3(s * (w * .5 + .04), .002, 0), Vector3(.08, .006, d))

func frame(p: Vector3, w := .4, h := .5, l := PAPER, t := Color(.6, .5, .4)) -> void:
	mat(WOOD, DARK * 2, .4); box(p - Vector3(0, h * .5 + .03, 0), Vector3(w + .06, h + .06, .025)); mat(l, t, 0); quad(p + Vector3(-w * .5, -h * .5, .016), Vector3(w, 0, 0), Vector3(0, h, 0))

func curtain(p: Vector3, w := .5, h := 2.0, t := Color(.6, .2, .2)) -> void:
	mat(CLOTH, t, .6)
	for i in 6: tube(p + Vector3(w * (i + .5) / 6, 0, .03 * (i % 2)), p + Vector3(w * (i + .5) / 6, h, .03 * (i % 2)), w / 9, 5)

func shelf(w := 1.4, n := 4, h := 1.9, goods := "") -> void:
	mat(WOOD, BROWN * .8, .8); for s in [-1, 1]: box(Vector3(s * w * .5, 0, 0), Vector3(.04, h, .35))
	for i in n + 1:
		mat(WOOD, BROWN * .8, .8); box(Vector3(0, i * h / n, 0), Vector3(w, .03, .35), true)
		if goods != "" and i < n:
			var x := -w * .5 + .14
			while x < w * .5 - .1: at(Vector3(x, i * h / n + .03, 0), 0, good.bind(goods)); x += .24
	col(Vector3.ZERO, Vector3(w, h, .4))

func desk() -> void: ## old school desk with bench
	mat(WOOD, Color(.62, .42, .26), .6); at(Vector3(0, .68, .05), 0, func(): box(Vector3.ZERO, Vector3(1.1, .035, .42), true), .12)
	for s in [-.5, .5]: box(Vector3(s, 0, .05), Vector3(.05, .68, .36)); box(Vector3(s, 0, -.45), Vector3(.05, .4, .25))
	box(Vector3(0, .4, -.45), Vector3(1.1, .035, .27), true); col(Vector3(0, 0, 0), Vector3(1.1, .72, .45)); col(Vector3(0, 0, -.45), Vector3(1.1, .42, .27))

func vat(t := Color(.25, .04, .03)) -> void: ## dye vat
	mat(BRICK, Color.WHITE, .8); cyl(Vector3.ZERO, .75, .7, 14, .7); mat(METAL, Color(1.1, .6, .35), .6); lathe(Vector3(0, .6, 0), [[.62, 0], [.66, .3], [.6, .3], [.56, .05]], 16, false); mat(PLAIN, t, 0); cyl(Vector3(0, .6, 0), .58, .16, 16); col(Vector3.ZERO, Vector3(1.3, .9, 1.3))

func hat_block(c := RED) -> void: ## wooden mould with a chechia
	mat(WOOD, BROWN, .4); lathe(Vector3.ZERO, [[.1, 0], [.05, .04], [.05, .16], [.09, .2], [.09, .28]], 10); at(Vector3(0, .24, 0), 0, chechia.bind(c))

func jar(h := .8, t := Color(.75, .5, .34)) -> void:
	mat(PLAIN, t, 0); lathe(Vector3.ZERO, [[h * .16, 0], [h * .34, h * .35], [h * .3, h * .65], [h * .13, h * .85], [h * .17, h]], 12); col(Vector3.ZERO, Vector3(h * .55, h, h * .55))

func beam_burnt(l := 3.0) -> void:
	mat(CHAR, Color(1.4, 1.2, 1.1), .8); box(Vector3.ZERO, Vector3(l, .16, .18), true)

func paper(p: Vector3, yaw := 0.0, w := .2, t := Color.WHITE) -> void:
	at(p, yaw, func(): mat(PAPER, t, 0); quad(Vector3(-w * .5, .004, w * .7), Vector3(w, 0, 0), Vector3(0, 0, -w * 1.4)))
