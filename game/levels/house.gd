extends Props
## دار ياسين. variant: "now" (chapters 2, 6) | "old" (1999 memory, chapter 5)
var variant := "now"
const MAP := [
"###################",
"#bbbbbb#kkkkk#tttt#",
"#bbbbbb#kkkkk#tttt#",
"#bbbbbb#kkkkk#tttt#",
"#bbbbbb#kkkkk#tttt#",
"####3#####1####2###",
"#ooooooooooooooooo#",
"#ooooooooooooooooo#",
"#ooooooooooooooooo#",
"####4########5#####",
"#ssssssss#eeeee####",
"#ssssssss#eeeee####",
"#ssssssss####e#####",
"#ssssssss####e#####",
"##w##w#######6#####",
"xxxxxxxxxxxxxxxxxxx",
"xxxxxxxxxxxxxxxxxxx",
"#####xx############",
"#####xx############",
"#####xx############",
"#####xx############",
"#####xx############",
"#####xx############",
"#####xx############",
"#####xx############",
"#####xx############"]

func top_h(_x: int, _z: int) -> float:
	return 6.0

func build() -> void:
	cell = 1.0; sub = .55; rows = PackedStringArray(MAP); rng.seed = 5; var old := variant == "old"
	sun = Vector3(.2, .8, .5).normalized(); sun_c = Color(.12, .15, .24) if not old else Color(1.2, 1.0, .7)
	var dr := {fl = CHECK, c = 2.25, cl = PLASTER, w = PLASTER}
	leg = {"b": {r = "bed", fl = CEMENT, c = 3.2, cl = BEAMS, w = PLASTER, wt = Color(.82, .88, .95), d = .9, dl = PLASTER, dt = Color(.45, .58, .7), ds = 2.5},
		"k": {r = "kit", fl = CEMENT, c = 3.0, w = PLASTER, wt = Color(.98, .95, .85), d = 1.5, dl = ZELLIJ, ds = .8},
		"t": {r = "bath", fl = CHECK, fs = 1.2, c = 2.8, w = PLASTER, d = 1.7, dl = PLAIN, dt = Color(.68, .82, .84)},
		"o": {r = "hall", fl = CHECK, c = 3.8, cl = PLASTER, w = PLASTER, d = 1.3, dl = ZELLIJ, ds = .8},
		"s": {r = "salon", fl = CEMENT, c = 3.2, cl = BEAMS, w = PLASTER, wt = Color(1, .94, .82), d = 1.0, dl = PLASTER, dt = Color(.62, .42, .32), ds = 2.5},
		"e": {r = "skifa", fl = STONE, fs = 1.4, c = 3.0, cl = BRICK, w = PLASTER, d = 1.3, dl = ZELLIJ, ds = .8},
		"1": dr.merged({r = "kit"}), "2": dr.merged({r = "bath"}), "3": dr.merged({r = "bed"}), "4": dr.merged({r = "salon"}), "5": dr.merged({r = "skifa"}), "6": dr.merged({r = "skifa", fl = STONE}),
		"w": {r = "salon", f = .85, c = 2.3, fl = WOOD, ft = BLUE, cl = PLASTER, w = PLASTER}, "x": {r = "street", fl = COBBLE, w = PLASTER, d = 1.1, dl = PLASTER, dt = Color(.7, .77, .88), ds = 2.5}}
	plan()
	for i in 6:
		var c := str(i + 1); var p := find(c); put(ctr(p.x, p.y))
		doors.append({id = "d" + c, xf = xf, w = 1.0, h = 2.25, kind = DOOR if i == 5 else WOOD, tint = BLUE if i == 5 else (Color(.42, .52, .6) if not old else Color(.4, .6, .5))})
		region = ["kit", "bath", "bed", "salon", "skifa", "street"][i]
		for s in [-1, 1]: # trims
			mat(WOOD, BROWN * .9, .8); box(Vector3(s * .47, 0, s * 0), Vector3(.06, 2.25, .9)); box(Vector3(0, 2.2, 0), Vector3(1, .05, .9), true)
	# bedroom
	region = "bed"; put(ctr(1.4, 2.0), PI / 2 * 0); bed(); mark("bed", Vector3(0, .55, -.2)); mark("wake", Vector3(1.25, 0, .3), PI / 2)
	wall(6, 2, 1); wardrobe_at(); mark("wardrobe", Vector3(0, 0, 1.0), 0)
	wall(4, 1, 0); dresser(); mirror(Vector3(0, 1.45, .02)); mark("ev3", Vector3(.25, .87, .28)); frame(Vector3(.75, 1.6, .02), .3, .38)
	wall(2.75, 1, 0); at(Vector3(0, 0, .25), 0, table.bind(.45, .4, .5)); thing("clock", "bed_clock", Vector3(0, .58, .25), 0, {s = .16}); lamp(Vector3(0, .95, .3), Color(1, .7, .42), .5, 3)
	put(ctr(4, 3.2)); rug(2.2, 1.5); wall(3, 4, 2, .6); at(Vector3(0, 0, .35), 0, chair.bind(BROWN)); mark("bed_chair", Vector3(0, .47, .35))
	put(ctr(3.5, 2.5)); ceil_lamp(3.2, "bed", 1.5); wall(5, 4, 2, 0); switch_at("sw_bed")
	# kitchen
	region = "kit"; wall(9, 1, 0, 0); kitchen_counter(2.4); sink(-.6); mark("tap", Vector3(-.6, 1.0, .3)); mark("prep", Vector3(.6, .88, .32)); mark("counter_f", Vector3(.6, 0, 1.0), 0)
	wall(11, 1, 0, 0); at(Vector3(-.1, 0, .32), 0, stove); mark("stove", Vector3(-.1, .92, .32)); wall(12, 1, 1, .1); at(Vector3(0, 0, .36), 0, fridge); mark("fridge", Vector3(0, 1.0, .7), 0)
	put(ctr(10, 3.4)); table(1.1, .7); at(Vector3(-.8, 0, 0), PI / 2, chair); at(Vector3(.8, 0, 0), -PI / 2, chair); mark("eat", Vector3(0, .76, 0)); wall(8, 2, 3); at(Vector3(-.3, 1.1, .16), 0, shelf.bind(1.3, 2, .9, "pot"))
	put(ctr(10, 2.5)); ceil_lamp(3.0, "kit", 1.4); wall(11, 4, 2); switch_at("sw_kit")
	# bathroom
	region = "bath"; wall(17, 2, 1); at(Vector3(0, 0, .45), 0, bathtub); mark("tub", Vector3(0, .5, .5)); wall(15.6, 1, 0); at(Vector3(0, 0, .25), 0, basin); mirror(Vector3(0, 1.5, .02), .5, .65); mark("basin", Vector3(0, .95, .3)); wall(14, 3, 3); at(Vector3(0, 0, .4), 0, toilet)
	put(ctr(15.5, 2.5)); ceil_lamp(2.8, "bath", 1.1); wall(16, 4, 2); switch_at("sw_bath")
	# hall = covered patio (west ed-dar)
	region = "hall"
	for x in [6, 12]:
		for z in [6.05, 7.95]: put(ctr(x, z)); mat(STONE, Color(1.05, 1, .92), 1); lathe(Vector3.ZERO, [[.2, 0], [.2, .1], [.13, .16], [.11, 2.5], [.13, 2.55], [.2, 2.75], [.22, 2.85]], 12); mat(PLASTER, Color.WHITE, 1); box(Vector3(0, 2.85, 0), Vector3(.4, .95, .4)); col(Vector3.ZERO, Vector3(.3, 3, .3))
	put(ctr(9, 7)); rug(3.2, 1.8, Color(.9, .95, 1.1)); ceil_lamp(3.8, "hall", 1.9); mark("hall")
	wall(8.6, 6, 0); at(Vector3(0, 0, .25), 0, dresser); mark("keys", Vector3(-.2, .87, .25)); mark("keys_f", Vector3(0, 0, 1.0), 0); thing("clock", "hall_clock", Vector3(0, 1.9, .06), 0, {s = .5}); frame(Vector3(-.85, 1.7, .02)); mark("ev4", Vector3(.3, .87, .3))
	for q in [[1, 6], [17, 6], [17, 8], [2.6, 8]]: put(ctr(q[0], q[1])); pot_plant(1.0)
	put(ctr(3, 7)); ceil_lamp(3.8, "hall", 1.0); put(ctr(15, 7)); ceil_lamp(3.8, "hall", 1.0); wall(12, 8, 2); switch_at("sw_hall")
	wall(6, 8, 2); frame(Vector3(0, 1.7, .02), .5, .4); mark("photo_mom", Vector3(0, 1.7, .05)); wall(10, 8, 2, 0); at(Vector3(0, 0, .4), 0, sedari.bind(1.8, Color(.2, .35, .5)))
	# salon
	region = "salon"; wall(1, 12, 3); at(Vector3(0, 0, .42), 0, sedari.bind(3.0)); mark("sofa", Vector3(0, .45, .6), 0); wall(8, 11.4, 1); at(Vector3(0, 0, .3), 0, tv_stand); mark("tv", Vector3(0, .78, .512)); mark("tv_f", Vector3(0, 0, 2.6), 0)
	put(ctr(4, 11.5)); rug(3.4, 2.2); meida(); put(ctr(5.6, 12.7)); kanoun(); mark("kanoun", Vector3(0, .24, 0)); wall(3, 10, 0, -.3); at(Vector3(0, 0, .22), 0, shelf.bind(1.2, 4, 1.8, "x")); mark("shelf", Vector3(0, 1.0, .4))
	wall(2, 13, 2, 0); curtain(Vector3(-1.05, .4, .08), .45, 2.3); curtain(Vector3(.6, .4, .08), .45, 2.3); wall(5, 13, 2, 0); curtain(Vector3(-1.05, .4, .08), .45, 2.3); curtain(Vector3(.6, .4, .08), .45, 2.3)
	mark("window", Vector3(0, 1.4, -.5), 0); mark("window_f", Vector3(0, 0, .5), PI)
	wall(7, 10, 0); at(Vector3(0, 0, .3), 0, sewing); mark("sewing", Vector3(0, .95, .3)); frame(Vector3(0, 1.75, .02), .45, .55)
	put(ctr(4.5, 11.5)); ceil_lamp(3.2, "salon", 1.7); wall(6, 10, 0, .35); switch_at("sw_salon")
	for w in [2, 5]: put(ctr(w, 14)); mat(WOOD, BLUE, .6); box(Vector3(0, .85, 0), Vector3(1, .04, .08)); box(Vector3(0, 2.24, 0), Vector3(1, .05, .08)); mat(METAL, DKBLUE * 2, .5); for i in 4: box(Vector3(-.375 + i * .25, .88, .35), Vector3(.02, 1.4, .02))
	put(ctr(5, 14)); thing("casement", "casement", Vector3.ZERO)
	# skifa
	region = "skifa"; wall(10, 11, 3); at(Vector3(0, 0, .3), 0, bench.bind(1.5)); put(ctr(12, 10.6)); ceil_lamp(3.0, "skifa", 1.1); wall(14, 10, 1); at(Vector3(0, 0, .25), 0, jar.bind(.8)); wall(11, 10, 0); frame(Vector3(0, 1.7, .02), .4, .4); put(ctr(13, 13)); mark("front_in", Vector3(0, 0, -.2), PI); lamp(Vector3(0, 2.4, -.6), Color(1, .72, .42), .7, 4); mark("doorstep", Vector3(0, .02, 1.9)); mark("mat", Vector3(0, .02, 0))
	# the street outside
	region = "street"; wall(15, 16, 2); door_flat(DKBLUE, 1.2, 2.3); wall(11, 16, 2); window(1.7, .8, 1.1, BLUE, .7 if not old else 0.0); wall(2, 16, 2); door_flat(Color(.2, .5, .5), 1.2, 2.3); wall(9, 16, 2); at(Vector3(0, 0, .3), 0, pot_plant); wall(8, 16, 2); street_lamp(3.2, .8)
	wall(5, 25, 2, -.5); door_flat(BROWN, 1.3, 2.3); street_lamp(3.4, 1.5); put(ctr(5.5, 23.8)); mark("man_far", Vector3.ZERO, PI); wall(6, 20, 1); window(1.8, .8, 1.1, BLUE, 0); wall(5, 19, 3); mashrabiya(3.0); put(ctr(5.5, 16)); mark("street_mid"); put(ctr(16.5, 15.6)); mark("street_end")
	region = ""

func wardrobe_at() -> void: at(Vector3(0, 0, .3), 0, wardrobe)
func switch_at(id: String) -> void:
	mat(PLAIN, CREAM, 0); box(Vector3(.0, 1.2, .01), Vector3(.09, .13, .02)); box(Vector3(0, 1.24, .02), Vector3(.03, .05, .02)); mark(id, Vector3(0, 1.26, .03)); mark(id + "_f", Vector3(0, 0, .7), 0)
func ceil_lamp(y: float, id: String, e := 1.4) -> void:
	mat(METAL, GOLD, .4); tube(Vector3(0, y - .55, 0), Vector3(0, y, 0), .012, 4); mat(PLAIN, Color(1, .82, .55), 0, 1.0); lathe(Vector3(0, y - .8, 0), [[.03, 0], [.13, .08], [.15, .16], [.08, .25]], 10); mark("lamp_" + id, Vector3(0, y - .7, 0)); lamp(Vector3(0, y - .95, 0), Color(1, .72, .44), e, 7)
func sewing() -> void:
	table(.9, .45, .74); mat(PLAIN, Color(.06, .06, .07), 0); box(Vector3(0, .74, 0), Vector3(.42, .05, .18)); box(Vector3(.16, .79, 0), Vector3(.07, .22, .09)); box(Vector3(0, .97, 0), Vector3(.4, .07, .08)); box(Vector3(-.17, .83, 0), Vector3(.05, .16, .06)); mat(METAL, GOLD, .3); cyl(Vector3(.24, .86, 0), .03, .1, 10)
