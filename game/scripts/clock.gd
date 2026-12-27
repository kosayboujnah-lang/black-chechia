class_name Clock
extends Node3D
var hh: Node3D; var mm: Node3D; var minutes := 1085.0; var rate := 0.0
func build(L: Level) -> void:
	var g := global_transform
	var f := L.prop(func(P): P.mat(Props.WOOD, Props.BROWN * .7, .4); P.at(Vector3.ZERO, 0, func(): P.loft([[0, .5, .5], [.06, .5, .5], [.07, .45, .45]], 24), PI / 2); P.mat(Props.PAPER, Color(1.1, 1.05, .95), 3); P.at(Vector3(0, 0, .055), 0, func(): P.cyl(Vector3.ZERO, .44, .02, 24), PI / 2); P.mat(Props.PLAIN, Color(.08, .06, .05), 0); for i in 12: var a := TAU * i / 12; P.at(Vector3(sin(a) * .38, cos(a) * .38, .078), 0, func(): P.box(Vector3(0, -.03, 0), Vector3(.022, .06 if i % 3 else .09, .006)), 0, -a), g)
	f.reparent(self)
	for k in 2:
		var h := L.prop(func(P): P.mat(Props.PLAIN, Color(.05, .04, .04), 0); P.box(Vector3(0, -.04, 0), Vector3(.034 if k == 0 else .022, .27 if k == 0 else .38, .008)), g * Transform3D(Basis.IDENTITY, Vector3(0, 0, .085 + k * .012)))
		h.reparent(self); if k == 0: hh = h
		else: mm = h
	show_time(minutes)
func show_time(m: float) -> void:
	minutes = fposmod(m, 1440); hh.rotation.z = -TAU * minutes / 720.0; mm.rotation.z = -TAU * fmod(minutes, 60) / 60.0
func _process(d: float) -> void:
	if rate != 0: show_time(minutes + rate * d)
