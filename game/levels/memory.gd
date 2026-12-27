extends Props
## الذكريات. variant: hub | school | cafe | souk | square | forge (= الدكّان ليلة الحريق)
var variant := "hub"

func top_h(_x: int, _z: int) -> float:
	return 5.5

func build() -> void:
	cell = 1.0; sub = .6; rng.seed = 21; sun_c = Color.BLACK
	call(variant)
	region = ""

func hub() -> void:
	## behind shop 17: a round of doors that should not fit in there
	rows = PackedStringArray(["###########", "####a#b####", "###ooooo###", "##ooooooo##", "#eooooooob#".replace("b", "c"), "##ooooooo##", "###ooooo###", "####ooo####", "####ood####", "####ooo####", "#####s#####", "###########"])
	leg = {"o": {r = "hub", fl = CHECK, c = 4.6, cl = CHAR, w = OCHRE, wt = Color(.8, .75, .7), d = 1.6, dl = ZELLIJ, ds = .8}}
	for c in "abcdes": leg[c] = {r = "hub", fl = CHECK, c = 2.4, w = STONE, ws = 1.4}
	plan(); region = "hub"
	var yaw := {"a": 0.0, "b": 0.0, "c": PI / 2, "d": PI / 2, "e": PI / 2}
	for c in yaw: var p := find(c); put(ctr(p.x, p.y), yaw[c]); doors.append({id = "m_" + c, xf = xf, w = 1.0, h = 2.4, kind = DOOR, tint = [Color(.3, .5, .35), Color(.45, .3, .2), BLUE, Color(.6, .5, .25), Color(.55, .15, .12)]["abcde".find(c)]})
	put(ctr(5, 4)); rug(3, 3, Color(.7, .6, .6)); lamp(Vector3(0, 3.6, 0), Color(1, .8, .55), 2.6, 9); ceil(4.6); mark("hub"); var q := find("s"); put(ctr(q.x, q.y)); mark("start", Vector3(0, 0, 0), PI); put(ctr(5, 8)); lamp(Vector3(0, 2.6, 0), Color(.6, .7, 1), .8, 5)
	for i in 5:
		var c: String = "abcde"[i]; var w := find(c); var D: Vector2i = {"a": Vector2i(0, 1), "b": Vector2i(0, 1), "c": Vector2i(-1, 0), "d": Vector2i(-1, 0), "e": Vector2i(1, 0)}[c]
		put(ctr(w.x + D.x, w.y + D.y)); mark("sym_" + c, Vector3(-D.x * .52, 2.75, -D.y * .52), {"a": 0.0, "b": 0.0, "c": -PI / 2, "d": -PI / 2, "e": PI / 2}[c])

func ceil(y: float) -> void:
	mat(METAL, GOLD, .4); tube(Vector3(0, y - .55, 0), Vector3(0, y, 0), .012, 4); mat(PLAIN, Color(1, .82, .55), 0, 1.0); lathe(Vector3(0, y - .8, 0), [[.03, 0], [.13, .08], [.15, .16], [.08, .25]], 10)

func room(w: int, h: int, d: int = -1) -> void:
	var r := ["#".repeat(w + 2)]
	for i in h: r.append("#" + "a".repeat(w) + "#")
	r.append("#".repeat(w + 2))
	if d >= 0: r[h + 1] = "#".repeat(d) + "s" + "#".repeat(w + 1 - d); r.append("#".repeat(d) + "s" + "#".repeat(w + 1 - d)); r.append("#".repeat(w + 2))
	rows = PackedStringArray(r)

func exit_door() -> void:
	var q := find("s"); put(ctr(q.x, q.y)); doors.append({id = "exit", xf = xf, w = 1.0, h = 2.3, kind = DOOR, tint = BLUE}); put(ctr(q.x, q.y - 1)); mark("start", Vector3(0, 0, 0), PI)

func school() -> void:
	room(9, 8, 2); leg = {"a": {r = "sc", fl = CEMENT, ft = Color(.8, .85, .85), c = 3.8, cl = BEAMS, w = PLASTER, wt = Color(.95, .93, .8), d = 1.3, dl = PLASTER, dt = Color(.38, .52, .45), ds = 2.5}, "s": {r = "sc", fl = CEMENT, c = 2.3}}
	plan(); region = "sc"; exit_door()
	wall(5, 1, 0); mat(WOOD, BROWN, .8); box(Vector3(0, .95, .02), Vector3(3.8, 1.5, .05)); mat(BOARD, Color.WHITE, 2); quad(Vector3(-1.8, 1.05, .05), Vector3(3.6, 0, 0), Vector3(0, 1.3, 0)); mark("board", Vector3(0, 1.7, .07)); mark("board_f", Vector3(0, 0, 1.4), 0)
	put(ctr(8, 2)); table(1.4, .7, .78); mark("teacher", Vector3(0, .8, 0)); at(Vector3(0, 0, -.6), 0, chair.bind(BROWN))
	for x in 3:
		for z in 3: put(ctr(2.2 + x * 2.6, 4.2 + z * 1.55), PI); desk(); if rng.randf() > .4: paper(Vector3(rng.randf_range(-.3, .3), .75, .05), .3)
	for i in 2: put(ctr(8.6, 6.8)); at(Vector3(-.4 + i * .3, 0, .3 * (i % 2)), i, chair.bind(BROWN))
	wall(9, 4.6, 1); at(Vector3(0, 0, .3), 0, wardrobe.bind(Color(.4, .5, .45))); mark("locker", Vector3(0, 1.1, .62)); mark("locker_f", Vector3(0, 0, 1.2), 0)
	for i in 2: wall(1, 3 + i * 3, 3); window(1.3, 1.2, 1.7, GREEN, 0); lamp(Vector3(0, 2.1, .8), Color(.55, .7, 1), 1.3, 7)
	wall(2.2, 1, 0); frame(Vector3(0, 1.9, .02), .7, .5, PAPER, Color(.7, .85, .8)); mark("map", Vector3(0, 1.9, .05)); put(ctr(5, 4)); ceil(3.8); lamp(Vector3(0, 2.7, 0), Color(1, .8, .55), .9, 7); wall(9, 7.6, 1); thing("clock", "sc_clock", Vector3(0, 2.6, .06), 0, {s = .5})
	put(ctr(2.2 + 2 * 2.6, 4.2 + 2 * 1.55), PI); mark("my_desk", Vector3(0, .76, .05)); put(ctr(7, 2.6)); mark("man", Vector3.ZERO, 0); put(ctr(2.2, 4.2), PI); mark("desk0", Vector3(0, .76, .05))

func cafe() -> void:
	room(9, 9, 5); leg = {"a": {r = "cf", fl = CEMENT, c = 3.6, cl = PLASTER, ct = Color(.6, .5, .4), w = PLASTER, wt = Color(.85, .75, .58), d = 1.3, dl = ZELLIJ, ds = .8}, "s": {r = "cf", fl = STONE, c = 2.3}}
	plan(); region = "cf"; exit_door()
	for q in [[2.4, 3.2], [2.4, 6.4], [7.6, 6.6], [5, 5]]:
		put(ctr(q[0], q[1])); cafe_table()
		for i in 3: at(Vector3(0, 0, 0), i * 2.1, func(): at(Vector3(0, 0, -.68), 0, chair.bind(BROWN)))
	put(ctr(6.8, 2.2)); mat(WOOD, Color(.4, .26, .16), 1); box(Vector3.ZERO, Vector3(3.6, 1.05, .6)); mat(CHECK, Color.WHITE, 1); box(Vector3(0, 1.05, 0), Vector3(3.7, .05, .7), true); col(Vector3.ZERO, Vector3(3.6, 1.1, .6)); mark("bar", Vector3(0, 1.1, 0)); for i in 5: at(Vector3(-1.5 + i * .16, 1.1, .1), 0, tea_glass)
	mark("radio", Vector3(.9, 1.1, 0)); mark("radio_f", Vector3(.9, 0, 1.1), 0); mat(METAL, Color(1.3, .75, .4), .5); at(Vector3(-1.3, 1.1, -.1), 0, func(): lathe(Vector3.ZERO, [[.15, 0], [.17, .3], [.12, .45], [.04, .55]], 12))
	wall(7, 1, 0); shelf(3, 4, 2.2, "pot"); wall(9, 5, 1); mark("fuse", Vector3(0, 1.6, .05)); mark("fuse_f", Vector3(0, 0, .8), 0); mat(METAL, Color(.7, .7, .7), .5); box(Vector3(0, 1.4, .06), Vector3(.35, .45, .12)); wall(1, 4.8, 3); frame(Vector3(0, 1.8, .02), .8, .55, PAPER, Color(.6, .5, .4)); mark("photo", Vector3(0, 1.8, .05)); mark("photo_f", Vector3(0, 0, .8), 0)
	wall(1, 8, 3); window(1.1, 1.2, 1.6, GREEN, 0); lamp(Vector3(0, 2, .8), Color(.5, .62, 1), 1.2, 7); put(ctr(5, 5)); ceil(3.6); lamp(Vector3(0, 2.6, 0), Color(1, .75, .45), 1.6, 8); mark("man", Vector3(-2.2, 0, 2.2), PI / 2); put(ctr(2.4, 6.4)); mark("cards", Vector3(.05, .75, .05)); put(ctr(7.6, 6.6)); mark("cassette", Vector3(0, .75, .1))
	wall(3, 1, 0); door_flat(BROWN, 1.0, 2.1); at(Vector3(1.0, 0, .3), .3, crate); put(ctr(8.8, 8.6)); for i in 3: at(Vector3(0, i * .35, 0), i * .3, crate)

func _shop_room(burnt: bool) -> void:
	room(9, 7, 5); leg = {"a": {r = "wk", fl = STONE, fs = 1.5, c = 3.9, cl = BRICK if not burnt else CHAR, w = STONE if not burnt else CHAR, wt = Color.WHITE if not burnt else Color(1.5, 1.35, 1.25), ws = 1.6}, "s": {r = "wk", fl = STONE, c = 2.3}}
	plan(); region = "wk"; exit_door()
	put(ctr(2.3, 2.3)); vat(Color(.35, .03, .03) if not burnt else Color(.03, .02, .03)); mark("vat", Vector3(0, .95, 0)); put(ctr(5, 1.7)); table(1.9, .7, .8); mark("bench", Vector3(0, .82, 0))
	put(ctr(8.3, 2.4)); table(.8, 1.5, .8); mark("press", Vector3(0, .82, 0)); put(ctr(1.7, 5.6)); mat(WOOD, BROWN, .8); box(Vector3.ZERO, Vector3(.9, .5, .9)); mat(PLAIN, Color(.6, .7, .75), 0); box(Vector3(0, .5, 0), Vector3(.76, .02, .76)); col(Vector3.ZERO, Vector3(.9, .55, .9)); mark("felt", Vector3(0, .55, 0))
	put(ctr(8.4, 5.6)); sedari(1.1, Color(.4, .3, .25)); mark("knit", Vector3(0, .5, .1)); put(ctr(5, 4.2)); mark("mid", Vector3.ZERO, 0); mark("man", Vector3(0, 0, -.4), 0)

func souk() -> void:
	_shop_room(false)
	wall(3.8, 1, 0, 0); shelf(1.8, 4, 2.4); wall(6.6, 1, 0); shelf(1.6, 4, 2.4)
	for s in [3.8, 6.6]: wall(s, 1, 0); for i in 4: for j in 5: at(Vector3(-.65 + j * .32, i * .6 + .05, 0), 0, chechia.bind(RED))
	wall(1, 4, 3); frame(Vector3(0, 1.8, .02), .6, .8, PAPER); mark("steps", Vector3(0, 1.8, .05)); mark("steps_f", Vector3(0, 0, .8), 0); put(ctr(5, 3.6)); ceil(3.9); lamp(Vector3(0, 2.9, 0), Color(1, .74, .42), 2.2, 9)
	put(ctr(5, 1.7)); for i in 3: at(Vector3(-.7 + i * .22, .82, .1), 0, hat_block.bind(RED)); wall(9, 4, 1); at(Vector3(0, 0, .2), 0, shelf.bind(1, 3, 1.7, "x")); mark("ledger", Vector3(0, .62, .5))

func forge() -> void:
	_shop_room(true)
	for q in [[3.4, 3.2, .5], [7, 4.4, -.7], [6.4, 2.6, 1.2]]: put(ctr(q[0], q[1]), q[2]); beam_burnt(2.4)
	put(ctr(4, 5.6), .4); at(Vector3(0, .5, 0), 0, beam_burnt.bind(3.4), 0, .5)
	for q in [[1.6, 1.6], [8.6, 1.5], [8.6, 7], [1.5, 7], [6.2, 1.4], [3.9, 1.4]]: put(ctr(q[0], q[1])); mark("fire%d" % [marks.keys().filter(func(k): return k.begins_with("fire")).size()]); lamp(Vector3(0, .8, 0), Color(1, .38, .08), 1.5, 5)
	put(ctr(8.4, 6.6)); mark("child", Vector3.ZERO, -2.4); for i in 4: put(ctr(3 + i, 7)); mat(FELT, DARK, .4); ball(Vector3(0, .02, .2), Vector3(.12, .04, .1), 7, 4)

func square() -> void:
	rows = PackedStringArray(["#############", "###ppppppp###", "##ppppppppp##", "#ppppppppppp#", "#ppppppppppp#", "#ppppppppppp#", "#ppppppppppp#", "#ppppppppppp#", "##ppppppppp##", "###ppppppp###", "#####sss#####", "#####sss#####", "#############"])
	sun = Vector3(-.5, .6, .5).normalized(); sun_c = Color(.35, .42, .6); leg = {"p": {fl = STONE, fs = 1.8, w = PLASTER, d = 1.0, dl = STONE, ds = 1.6}, "s": {fl = COBBLE, c = 3.4, cl = BRICK, w = STONE}}
	cell = 1.4; sub = .9; plan(); put(ctr(6, 11)); mark("start", Vector3.ZERO, PI); wall(6, 11, 2); doors.append({id = "exit", xf = xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, .12)), w = 1.3, h = 2.4, kind = DOOR, tint = BLUE})
	put(ctr(6, 5)); fountain(); mark("fountain", Vector3(0, 0, 1.7), 0); mark("man", Vector3(0, 0, -2.6), 0)
	for i in 3: put(ctr(3 + i * 3, 3.2)); mat(STONE, Color.WHITE, 1); lathe(Vector3.ZERO, [[.32, 0], [.32, .1], [.22, .16], [.2, .85], [.3, .92], [.3, 1.0]], 8); col(Vector3.ZERO, Vector3(.5, 1, .5)); mark("post%d" % i, Vector3(0, 1.0, 0)); mark("post%d_f" % i, Vector3(0, 0, 1.0), 0)
	wall(6, 1, 0); mat(PLASTER, Color(1.1, 1.1, 1.1), 2); box(Vector3(0, .4, .03), Vector3(6.4, 3.0, .06)); mark("shadow_wall", Vector3(0, .5, .1)); mark("plaque", Vector3(4.0, 1.5, .06))
	for q in [[2, 7, 3], [10, 7, 1]]: wall(q[0] - (1 if q[2] == 3 else -1), q[1], q[2]); door_flat([GREEN, DKBLUE][int(q[2] == 1)], 1.3, 2.4)
	for q in [[1, 4, 3], [11, 4, 1]]: wall(q[0], q[1], q[2]); street_lamp(3.2, 1.0)
	for q in [[2.2, 8], [9.8, 8]]: put(ctr(q[0], q[1])); palm(4.8)
	wall(1, 6, 3); window(1.7, .8, 1.1, BLUE, 0); wall(11, 6, 1); mashrabiya()
