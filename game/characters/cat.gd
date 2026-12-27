class_name Cat
extends Node3D
var mats := []; var legs := []; var tail: Node3D; var headn: Node3D; var body: Node3D; var pts: PackedVector3Array = []; var pi := 0; var speed := 0.0; var run := 3.4; var t := randf() * 9; var phase := 0.0; var meow := 0.0; var calls := false; var sit := true
signal arrived
static func make(parent: Node, x: Transform3D, c := Color(.85, .5, .22)) -> Cat:
	var k := Cat.new(); k.transform = x; parent.add_child(k); k._build(c); return k
func _m(p: Node3D, f: Callable) -> void:
	var P := Props.new(); P.raw = true; P.sub = 9; f.call(P); var mi := Prop.new(); mi.mesh = P.single(); mi.material_override = Level.dyn_mat(); p.add_child(mi); mi.reprobe(); mats.append(mi)
func _build(c: Color) -> void:
	body = Node3D.new(); body.position.y = .2; add_child(body)
	_m(body, func(P): P.at(Vector3(0, 0, -.17), 0, func(): P.mat(Props.FELT, c, .2); P.loft([[0, .03, .04], [.03, .055, .065], [.14, .058, .07], [.27, .055, .065], [.34, .04, .045]], 12), PI / 2))
	for i in 4:
		var l := Node3D.new(); l.position = Vector3(-.035 if i % 2 else .035, -.01, .12 if i < 2 else -.12); body.add_child(l); legs.append(l); _m(l, func(P): P.mat(Props.FELT, c if i > 1 else c * 1.2, .2); P.loft([[-.19, .017, .024, 0, .006], [-.16, .014, .016], [0, .024, .03]], 7))
	headn = Node3D.new(); headn.position = Vector3(0, .07, .2); body.add_child(headn)
	_m(headn, func(P): P.mat(Props.FELT, c, .2); P.ball(Vector3.ZERO, Vector3(.052, .046, .048), 12, 8); P.mat(Props.FELT, c * 1.35, .2); P.ball(Vector3(0, -.014, .038), Vector3(.024, .017, .02), 8, 6); P.mat(Props.FELT, c * .8, .2); for s in [-1, 1]: P.loft([[.03, .019, .009, s * .03, 0], [.075, .002, .002, s * .036, 0]], 5); P.mat(Props.PLAIN, Color(.7, .8, .2), 0, .25); P.ball(Vector3(s * .021, .01, .038), Vector3(.0095, .0095, .008), 7, 5); P.mat(Props.PLAIN, Color(.02, .02, .02), 0); P.ball(Vector3(s * .022, .01, .0445), Vector3(.0028, .008, .003), 5, 4); P.ball(Vector3(0, -.005, .058), Vector3(.005, .004, .004), 5, 4))
	tail = Node3D.new(); tail.position = Vector3(0, .03, -.17); body.add_child(tail); _m(tail, func(P): P.mat(Props.FELT, c * .85, .2); P.loft([[0, .017, .017], [.12, .015, .015, 0, -.03], [.24, .013, .013, 0, -.02], [.29, .004, .004, 0, 0]], 7))
func go(p: Vector3) -> void: pts = G.level.path(global_position, p); pi = 0; sit = false; if pts.is_empty(): arrived.emit.call_deferred()
func _process(d: float) -> void:
	t += d; var g := 0.0
	if pi < pts.size():
		var to := pts[pi] - global_position; to.y = 0
		if to.length() < .22:
			pi += 1
			if pi >= pts.size(): pts = []; pi = 0; sit = true; arrived.emit()
		else: g = run; rotation.y = rotate_toward(rotation.y, atan2(to.x, to.z), d * 9); global_position += to.normalized() * minf(speed * d, to.length())
	speed = move_toward(speed, g, d * 9); phase += speed * d * 9
	for i in 4: legs[i].rotation.x = sin(phase + (0.0 if i in [0, 3] else PI)) * minf(.7, speed * .25)
	body.rotation.x = lerpf(body.rotation.x, -.38 if sit and speed < .1 else 0.0, d * 6); body.position.y = .2 - (.035 if sit and speed < .1 else 0.0)
	tail.rotation = Vector3(-.5 + sin(t * 1.2) * .12, 0, sin(t * 1.9) * .35); headn.rotation = Vector3(.3 if sit else 0.0, sin(t * .5) * .6, 0)
	if calls: meow -= d; if meow < 0: meow = randf_range(2.6, 4.5); Snd.at("meow", global_position, 6, randf_range(.92, 1.08), 40)
	if int(t * 4) != int((t - d) * 4) and speed > .1: for m in mats: m.reprobe()
