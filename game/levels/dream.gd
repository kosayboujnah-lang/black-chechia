extends "res://levels/house.gd"
## الحلم الأوّل: الدار كيما يتفكّرها المخّ، موش كيما هي.
const DMAP := [
"###########################",
"#bbbbbb#zzzzzz#############",
"#bbbbbbWzzzzzz#############",
"#bbbbbb#zzzzzz#############",
"#bbbbbb#zzzzzz#############",
"####3######################",
"#cccccccccccccccccccc7eeeee",
"#cccccccccccccccccccc#eeeee",
"####4######6#########eeeeee",
"#ssssssss#kkkkkk#####eeeeee",
"#ssssssss#kkkkkk#####eeeeee",
"#ssssssss#kkkkkk###########",
"#ssssssss#kkkkkk###########",
"###########################"]

func build() -> void:
	cell = 1.0; sub = .55; rows = PackedStringArray(DMAP); rng.seed = 9; sun_c = Color.BLACK
	var dr := {fl = CHECK, c = 2.25, w = PLASTER}
	var bd := {r = "bed", fl = CEMENT, c = 3.2, cl = BEAMS, w = PLASTER, wt = Color(.82, .88, .95), d = .9, dl = PLASTER, dt = Color(.45, .58, .7), ds = 2.5}
	leg = {"b": bd, "z": bd.merged({r = "mirror"}, true), "W": {r = "mirror", f = .85, c = 2.2, fl = WOOD, ft = BLUE, w = PLASTER},
		"c": {r = "corr", fl = CHECK, c = 3.0, w = PLASTER, d = 1.3, dl = ZELLIJ, ds = .8}, "s": {r = "salon", fl = CEMENT, c = 3.2, cl = BEAMS, w = PLASTER, wt = Color(1, .94, .82), d = 1.0, dl = PLASTER, dt = Color(.62, .42, .32), ds = 2.5},
		"k": {r = "kit", fl = CEMENT, c = 3.0, w = PLASTER, d = 1.5, dl = ZELLIJ, ds = .8}, "e": {r = "end", fl = WOOD, ft = BROWN, c = 4.2, cl = CHAR, w = CHAR, wt = Color(1.3, 1.2, 1.1)},
		"3": dr.merged({r = "bed"}), "4": dr.merged({r = "salon"}), "6": dr.merged({r = "kit"}), "7": dr.merged({r = "end"})}
	plan()
	for c in ["3", "4", "6", "7"]:
		var p := find(c); put(ctr(p.x, p.y), PI / 2 if c == "7" else 0.0); doors.append({id = "d" + c, xf = xf, w = 1.0, h = 2.25, kind = WOOD, tint = Color(.42, .52, .6)})
	for r in [["bed", 0.0], ["mirror", 7.0]]:
		region = r[0]; var o: float = r[1]
		put(ctr(1.4 + o, 2.0)); bed(); mark("bed" + r[0], Vector3(0, .55, -.2)); if o == 0: mark("wake", Vector3(1.25, 0, .3), -PI / 2)
		wall(4 + o, 1, 0); dresser(); mirror(Vector3(0, 1.45, .02)); put(ctr(4 + o, 3.2)); rug(2.2, 1.5); wall(2.75 + o, 1, 0); at(Vector3(0, 0, .25), 0, table.bind(.45, .4, .5))
		put(ctr(3.5 + o, 2.5)); ceil_lamp(3.2, r[0], 1.2 if o == 0 else .5)
	wall(6, 4, 1); wardrobe_at(); mark("ev5", Vector3(-.95, .9, .04)); wall(6, 2, 1); mark("win_f", Vector3(0, 0, .6), PI)
	region = "mirror"; put(ctr(8.4, 2)); mark("sleeper", Vector3(0, .56, 0)); put(ctr(10.4, 3.4)); kanoun(); mark("m_kanoun", Vector3(0, .26, 0)); lamp(Vector3(0, .5, 0), Color(1, .3, .08), 1.2, 4)
	wall(13, 2, 1); thing("clock", "m_clock", Vector3(0, 1.75, .06), 0, {s = .9}); lamp(Vector3(0, 2.4, .6), Color(.6, .75, 1), .9, 3)
	region = "corr"
	for i in 7: put(ctr(2 + i * 3, 6.5)); ceil_lamp(3.0, "corr%d" % i, .75)
	for i in 6: wall(3 + i * 3, 6, 0, .7); frame(Vector3(0, 1.75, .02), .36, .46, CHAR if i > 3 else PAPER)
	wall(7, 6, 0); thing("clock", "big_clock", Vector3(0, 1.85, .08), 0, {s = .8}); mark("clock", Vector3(0, 1.6, .1)); mark("clock_f", Vector3(0, 0, .9), 0)
	put(ctr(7.5, 6.5)); mark("loop_a"); put(ctr(18.5, 6.5)); mark("loop_b"); wall(9, 7, 2); mark("scrawl", Vector3(0, 1.55, .03)); put(ctr(20, 6)); mark("end_door")
	region = "salon"; put(ctr(4, 10.5)); rug(3.4, 2.2); ceil_lamp(3.2, "salon", 1.4); wall(1, 10.5, 3); at(Vector3(0, 0, .42), 0, sedari.bind(2.6))
	for i in 4: wall(2 + i * 1.7, 12, 2); mark("fr%d" % i, Vector3(0, 1.6, .03)); mark("fr%d_f" % i, Vector3(0, 0, .8), 0)
	wall(8, 10.5, 1); at(Vector3(0, 0, .3), 0, tv_stand); mark("tv", Vector3(0, .78, .512)); lamp(Vector3(0, .9, .9), Color(.5, .65, 1), .7, 3)
	region = "kit"; put(ctr(12.5, 10.5)); table(1.6, .9); mark("ktable", Vector3(0, .75, 0)); ceil_lamp(3.0, "kit", 1.3); wall(11.5, 12, 2); kitchen_counter(2.4); sink(.4); mark("ktap", Vector3(.4, 1.0, .3)); wall(15, 12, 1); at(Vector3(0, 0, .36), 0, fridge)
	for q in [["kc0", 10.4, 9.4, .7], ["kc1", 14.6, 9.3, -.8], ["kc2", 14.7, 11.2, -1.8]]: put(ctr(q[1], q[2])); mark(q[0], Vector3.ZERO, q[3])
	region = "end"; put(ctr(24, 8)); mark("chair"); mat(EARTH, Color(.5, .5, .5), 1); rug(2, 2, Color(.4, .35, .35)); lamp(Vector3(0, 3.0, 0), Color(1, .85, .65), 2.0, 6); mark("chair_f", Vector3(-1.3, 0, 0), PI / 2)
	for i in 4: put(ctr(22.5 + i, 10)); at(Vector3(0, 0, .2), 0, beam_burnt.bind(1.0), 0.0, .9)
	region = ""
