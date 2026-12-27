extends Props
## الحارة — medina quarter used at dusk (alive) and at night (empty). variant: "day" | "night"
var variant := "day"
var used := {}
const MAP := [
"##############################",
"##############################",
"####.....####pppppppp#########",
"####.###.####pppppppp##.....##",
"####.###.vvvvpppppppp..###..##",
"##...###.####pppppppp##.##.###",
"##.#####.####pppppppp##.##.###",
"##.####..####ppp.######.##..##",
"##....v..######..#####..###.##",
"#####.v.#######..####..####.##",
"#####...#######..vvv..#####.##",
"######.#########.####.#####.##",
"###....######....####.####..##",
"###.########..######..####.###",
"###.########.#######.#####.###",
"###...v.......ssssssss....v..#",
"#####.##.####.ssssssss.###..##",
"#####.##.####.#####.##.#######",
"#####.##.vv..######.##.#######",
"#####....##.#######....#######",
"########.##.##########.#######",
"########....##########.#######",
"##########.###########.#######",
"##########.########....#######",
"##########...#####..##########",
"############.......###########",
"##############.###############",
"##############.###############",
"##############.###############",
"##############################"]

func warp(p: Vector3) -> Vector3:
	return p + Vector3(sin(p.z * .16 + 1.0) * .9 + sin(p.z * .37) * .25, 0, sin(p.x * .14 + .5) * .9 + sin(p.x * .41) * .2)

func top_h(x: int, z: int) -> float:
	var b := Vector2(floorf(x / 5.0), floorf(z / 4.0))
	return 5.2 + fposmod(sin(b.x * 12.9 + b.y * 78.2) * 437.5, 1.0) * 2.8

func F(x: int, z: int, d: int, side := 0.0) -> void:
	var D: Vector2i = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)][d]
	if not open(x, z) or open(x + D.x, z + D.y): push_error("bad wall %d,%d,%d" % [x, z, d])
	used["%d,%d,%d" % [x, z, d]] = true; wall(x, z, d, side)

func build() -> void:
	cell = 1.5; sub = 1.0; rows = PackedStringArray(MAP); rng.seed = 7
	var day := variant == "day"
	if day: sun = Vector3(-.8, .42, .35).normalized(); sun_c = Color(1.5, .78, .38)
	else: sun = Vector3(.35, .8, -.4).normalized(); sun_c = Color(.1, .13, .2)
	leg = {".": {fl = COBBLE, w = PLASTER, d = 1.1, dl = PLASTER, dt = Color(.72, .78, .88), ds = 2.5},
		"p": {fl = STONE, fs = 1.8, w = PLASTER, d = 1.0, dl = STONE, ds = 1.6},
		"v": {fl = COBBLE, c = 3.5, cl = BRICK, w = PLASTER, d = 1.2, dl = STONE, ds = 1.6},
		"s": {fl = COBBLE, c = 4.6, cl = BEAMS, w = OCHRE, d = .9, dl = STONE, ds = 1.6}}
	plan()
	# --- fixed landmarks ---
	F(14, 28, 2); arch(2.0, 4.2, .5); mark("start", Vector3(0, 0, .9), 0); mat(WOOD, DKBLUE, 1); quad(Vector3(-1, 0, .02), Vector3(2, 0, 0), Vector3(0, 4, 0)); text("باب الحومة", Vector3(0, 4.6, .05), .4, Color(.9, .85, .7))
	# first thing the player sees: the quarter's street sign, a studded door, a lamp and flowers
	F(14, 25, 0); arch(1.5, 2.9, .35); door_flat(BLUE, 1.2, 2.3, "2"); board("نهج الشوّاشين", Vector3(0, 3.15, .1), 1.4, Color(.1, .2, .38), CREAM); street_lamp(3.9, 1.0); at(Vector3(-.62, 0, .3), 0, pot_plant.bind(.9))
	F(14, 27, 3); mashrabiya(2.7); F(14, 26, 1); window(1.3, .9, 1.3, BLUE, 1.0 if day else 0.0); F(12, 25, 3); door_flat(GREEN, 1.1, 2.2, "4"); F(13, 25, 0); bougain(1.6, 2.7)
	F(15, 15, 0); _shop(day, "حمّاص وعطّار فرج", "goods", "faraj")
	F(17, 15, 0); _shop(day, "نحاس وفخّار", "copper", "")
	F(19, 15, 0); _shop(day, "قماش وسفساري", "cloth", "")
	F(15, 16, 2)
	if day: shop("بهارات", "spice", 2.2)
	else: shutter("بهارات")
	F(21, 16, 2, .2); shutter("", 2.2, 2.4, Color(.22, .2, .2)); board("شواشي ......", Vector3(0, 2.95, .1), 2.2, Color(.13, .1, .09), Color(.5, .45, .38)); plate("17", Vector3(1.0, 1.7, .08)); mark("shop17", Vector3(0, 0, .9), PI)
	mat(CHAR, Color(1.3, 1.2, 1.1), 1); quad(Vector3(-1.2, 2.4, .03), Vector3(2.4, 0, 0), Vector3(0, 1.4, 0)); mark("ev1", Vector3(-.35, .02, .35))
	F(5, 17, 3); door_flat(BLUE, 1.4, 2.4, "9"); mark("zohra_door", Vector3(0, 0, .8), 0); mark("zohra", Vector3(1.0, 0, .7), 0); at(Vector3(-1.05, 0, .3), 0, pot_plant); at(Vector3(1.6, 0, .3), 0, pot_plant.bind(.7))
	F(4, 2, 0); door_flat(BLUE, 1.5, 2.5, "23"); mark("home_door", Vector3(0, 0, .75), 0); at(Vector3(-1.2, 0, .32), 0, pot_plant.bind(1.2)); street_lamp(3.3, 1.0)
	F(4, 3, 3); mashrabiya(3.1)
	# café on the square
	F(13, 6, 3); F(13, 5, 3); wall(13, 6, 3); door_flat(GREEN, 1.6, 2.4); wall(13, 5, 3, -.4); window(.9, 1.6, 1.4, GREEN, .8 if day else 0.0); wall(13, 6, 3); board("قهوة الهادي", Vector3(0, 3.75, .1), 2.6); awning(4.2, 1.7, 3.15, GREEN); mark("hadi", Vector3(-.4, 0, 1.0), 0)
	put(ctr(15, 6.8)); cafe_table(); at(Vector3(.6, 0, 0), -PI / 2, chair); at(Vector3(-.6, 0, .1), PI / 2, chair); mark("sit1", Vector3(.6, 0, 0), -PI / 2)
	put(ctr(15, 5)); cafe_table(); at(Vector3(.6, 0, 0), -PI / 2, chair); at(Vector3(0, 0, -.65), 0, chair); mark("sit2", Vector3(.6, 0, 0), -PI / 2); mark("sit3", Vector3(0, 0, -.65), 0)
	F(13, 7, 3); mark("ev2", Vector3(0, 1.55, .04)); lamp(Vector3(0, 2.5, .5), Color(1, .7, .4), 1.2 if day else .3, 5)
	put(ctr(17.5, 4.5)); fountain(); mark("fountain", Vector3(0, 0, 2.0))
	put(ctr(19.6, 2.6)); palm(5.4); put(ctr(19.6, 6.2)); palm(4.6)
	F(18, 6, 2); bench(1.6); mark("bench", Vector3(0, 0, 1.0), 0); F(17, 2, 0); mosque_free_arch()
	# clock over the square (public clock)
	F(20, 5, 1); mat(STONE, Color.WHITE, 1); box(Vector3(0, 3.2, .1), Vector3(1.3, 1.3, .25), true); mark("clock", Vector3(0, 3.85, .25)); thing("clock", "sq_clock", Vector3(0, 3.85, .24), 0, {s = 1.0})
	# meeting alley: sabat between home branch and square
	put(ctr(10.5, 4)); mark("man_meet", Vector3.ZERO, PI / 2); put(ctr(8, 5)); mark("man_from"); put(ctr(20.5, 4)); mark("man_exit"); put(ctr(23, 9)); mark("man_gone")
	# wandering anchors
	for w in [["w1", 11, 24], ["w2", 11, 20], ["w3", 8, 19], ["w4", 13, 16], ["w5", 18, 16], ["w6", 22, 18], ["w7", 17, 9], ["w8", 16, 5], ["w9", 23, 4], ["w10", 27, 8], ["w11", 27, 15], ["w12", 4, 15], ["w13", 6, 12], ["w14", 8, 7], ["w15", 3, 7], ["w16", 12, 14], ["w17", 25, 15], ["w18", 20, 23]]:
		put(ctr(w[1], w[2])); mark(w[0])
	for w in [["cat1", 8, 16], ["cat2", 27, 15], ["cat3", 12, 18]]: put(ctr(w[1], w[2]) + Vector3(.3, 0, .2)); mark(w[0], Vector3.ZERO, rng.randf() * TAU)
	# anomaly anchors (chapter 4)
	F(15, 10, 3); mark("an_pot", Vector3(0, 0, .35));
	F(24, 15, 2); mark("an_photo", Vector3(0, 1.5, .03)); F(11, 19, 1); mark("an_door", Vector3(0, 0, .02))
	F(27, 9, 1); mark("an_sign", Vector3(0, 2.4, .06))
	F(20, 23, 2); mark("an_cat", Vector3(0, 0, .5))
	_dress(day)
	# skyline beyond the roofs
	for m in [[9.5, 11.5, 15.0], [24.5, 21.0, 12.0]]:
		put(ctr(m[0], m[1])); mat(OCHRE, Color(1.05, .98, .85), 3); box(Vector3.ZERO, Vector3(2.6, m[2], 2.6)); mat(ZELLIJ, Color.WHITE, 1.2); box(Vector3(0, m[2] - 1.4, 0), Vector3(2.66, .8, 2.66)); mat(STONE, Color.WHITE, 2); box(Vector3(0, m[2], 0), Vector3(3.2, .4, 3.2), true); mat(OCHRE, Color.WHITE, 2); box(Vector3(0, m[2] + .4, 0), Vector3(1.4, 2.2, 1.4)); mat(PLAIN, GREEN, 0); loft([[m[2] + 2.6, .9, .9], [m[2] + 4.0, .02, .02]], 4)
	for m in [[2.0, 9.5, 7.5], [17.0, 12.5, 8.5], [28.5, 11.5, 7.0], [16.0, 20.5, 8.0]]:
		put(ctr(m[0], m[1])); mat(PLASTER, Color.WHITE, 3); box(Vector3.ZERO, Vector3(3.4, m[2], 3.4)); loft([[m[2], 1.6, 1.6], [m[2] + .8, 1.5, 1.5], [m[2] + 1.5, 1.05, 1.05], [m[2] + 1.9, .1, .1]], 12)
	# overhead life
	raw = true; solid = false; detail = false
	for c in [[14, 24, 0], [16, 8, 0], [8, 6, 0], [22, 19, 0], [3, 13, 0], [27, 8, 0], [11, 20, 0], [5, 17, 0], [22, 15, 1]]:
		put(ctr(c[0], c[1]), 0.0 if c[2] == 0 else PI / 2)
		var a := Vector3(-.75, 4.6, 0); var b := Vector3(.75, 4.5, .3)
		if day and rng.randf() > .3: laundry(a * Vector3(1, .9, 1), b * Vector3(1, .9, 1))
		cable(Vector3(-.75, 4.9, -1), Vector3(.75, 4.7, 1.2), .3)
	for c in [[10, 22], [2, 6], [20, 13], [23, 6], [6, 11]]: # buttress arches over alleys
		put(ctr(c[0], c[1])); mat(PLASTER, Color.WHITE, 2)
		for i in 6:
			var t := PI * i / 6; var u := PI * (i + 1) / 6
			quad2(Vector3(cos(t) * .75, 3 + sin(t) * .7, .3), Vector3(cos(u) - cos(t), 0, 0) * .75 + Vector3(0, (sin(u) - sin(t)) * .7, 0), Vector3(0, 0, -.6))
		box(Vector3(0, 3.7, 0), Vector3(1.5, .5, .6), true)

func mosque_free_arch() -> void: ## neutral monumental arch on the square
	arch(2.4, 3.8, .5); mat(ZELLIJ, Color.WHITE, .9); quad(Vector3(-1.2, 0, .02), Vector3(2.4, 0, 0), Vector3(0, 1.6, 0)); mat(DOOR, BROWN, 0); quad(Vector3(-.9, 0, .04), Vector3(.9, 0, 0), Vector3(0, 2.7, 0)); quad(Vector3(0, 0, .04), Vector3(.9, 0, 0), Vector3(0, 2.7, 0)); mark("plaza_arch", Vector3(0, 0, 1))

func _shop(day: bool, s: String, g: String, m: String) -> void:
	if day: shop(s, g, 2.5)
	else: shutter(s, 2.4)
	if m != "": mark(m, Vector3(0, 0, .42), 0); mark(m + "_front", Vector3(0, 0, 1.6), PI)

func _dress(day: bool) -> void:
	var D := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	var n := 0; var L := 0
	for z in rows.size():
		for x in rows[z].length():
			if not open(x, z): continue
			var c := ch(x, z)
			for d in 4:
				if open(x + D[d].x, z + D[d].y) or used.has("%d,%d,%d" % [x, z, d]): continue
				n += 1; wall(x, z, d)
				var narrow := not open(x - D[d].x, z - D[d].y) # opposite wall one cell away
				var r := rng.randf(); L += 1; detail = false
				if L > 8 and c != "v":
					L = 0; street_lamp(3.1, 1.0 if day else (.75 if rng.randf() > .45 else 0.0)); continue
				if c == "v":
					if L > 5: L = 0; lamp(Vector3(0, 2.6, .5), Color(1, .66, .32), 1.0 if day else .5, 6); bulb(Vector3(0, 2.7, .4))
					continue
				if r < .1: door_flat([BLUE, DKBLUE, Color(.2, .5, .5), BROWN, Color(.55, .75, .85)][rng.randi() % 5], 1.05, 2.3, str(rng.randi_range(2, 60)) if rng.randf() > .5 else "")
				elif r < .3: window(rng.randf_range(1.7, 2.0), .7, 1.0, [BLUE, DKBLUE, GREEN, BLUE][rng.randi() % 4], (.8 if rng.randf() > .45 else 0.0) if day else (.35 if rng.randf() > .93 else 0.0))
				elif r < .38 and c != "s": mashrabiya(3.1, [BLUE, GREEN, BROWN][rng.randi() % 3])
				elif r < .46 and not narrow: shutter("", 1.3, 2.1, [Color(.3, .48, .7), Color(.3, .45, .4), Color(.5, .5, .5)][rng.randi() % 3])
				elif r < .54: detail = true; at(Vector3(rng.randf_range(-.4, .4), 0, .26), 0, pot_plant.bind(rng.randf_range(.5, 1.1)))
				elif r < .58: detail = true; at(Vector3(.3, 0, .3), .2, crate); at(Vector3(.3, .35, .3), .5, crate.bind(.4))
				elif r < .64 and c != "s": bougain(1.4, 3.6)
				elif r < .72: detail = true; mat(METAL, Color(.6, .6, .6), 1); tube(Vector3(.6, 0, .06), Vector3(.6, top_h(x + D[d].x, z + D[d].y), .06), .04, 5)
				elif r < .76: detail = true; at(Vector3(0, 0, .32), 0, jar.bind(rng.randf_range(.5, .9)))
				elif r < .82: mat(BRICK, Color(1, .95, .9), 1); quad(Vector3(-.4, .4 + r, .012), Vector3(.7, 0, 0), Vector3(0, .5, 0))
	detail = false
