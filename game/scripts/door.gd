class_name Door
extends Node3D
var id := ""; var is_open := false; var locked := false; var leaf: Node3D; var body: StaticBody3D; var w := 1.0; var h := 2.2; var hidden := false
var on_use: Callable  # overrides toggling when set
var it: Interact; var wallmesh: MeshInstance3D; var L: Level
func setup(l: Level, d: Dictionary) -> void:
	L = l; id = d.id; transform = d.xf; w = d.w; h = d.h
	leaf = Node3D.new(); leaf.position = Vector3(-w * .5 + .03, 0, 0); add_child(leaf)
	var P := Props.new(); P.raw = true; P.sub = 9; var t: Color = d.tint
	P.mat(d.kind, t, 0 if d.kind == Props.DOOR else 1.0); P.box(Vector3(w * .5 - .03, .02, 0), Vector3(w - .08, h - .06, .055))
	if d.kind == Props.WOOD:
		P.mat(Props.WOOD, t * .78, .7)
		for z in [-.032, .032]: P.box(Vector3(w * .5 - .03, .18, z), Vector3(w - .36, .75, .02)); P.box(Vector3(w * .5 - .03, 1.1, z), Vector3(w - .36, .9, .02))
	P.mat(Props.METAL, Props.GOLD, .3)
	for z in [-.06, .06]: P.ball(Vector3(w - .16, 1.05, z), Vector3(.032, .032, .032), 8, 5)
	var mi := Prop.new(); mi.mesh = P.single(); mi.material_override = Level.dyn_mat(); mi.off = Vector3(w * .5, 0, .55); mi.both = true; leaf.add_child(mi)
	body = StaticBody3D.new(); var cs := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(w, h, .1); cs.shape = b; cs.position = Vector3(w * .5, h * .5, 0); body.add_child(cs); leaf.add_child(body)
	it = Interact.make(self, Vector3(0, 1.1, 0), "p_open", use, 2.0)
func use() -> void:
	if on_use.is_valid(): on_use.call(); return
	if locked: Snd.at("locked", global_position + Vector3.UP); UI.toast(G.t("p_locked")); return
	toggle()
func toggle(v = null, time := .75) -> void:
	var o: bool = not is_open if v == null else v
	if o == is_open: return
	is_open = o; it.key = "p_close" if o else "p_open"
	Snd.at("door_open" if o else "door_close", global_position + Vector3.UP)
	var side := 1.0
	if G.player: side = signf(to_local(G.player.global_position).z); if side == 0: side = 1
	for c in body.get_children(): c.disabled = o
	create_tween().tween_property(leaf, "rotation:y", 1.65 * side if o else 0.0, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
func vanish(v: bool) -> void:
	## dream doors: replaced by a blank wall
	hidden = v; leaf.visible = not v; it.enabled = not v
	if v and not wallmesh:
		var P := Props.new(); P.raw = true; P.sub = 9; P.mat(Props.PLASTER, Color.WHITE, 2.5); P.box(Vector3.ZERO, Vector3(w + .02, h + .02, .5)); wallmesh = Prop.new(); wallmesh.mesh = P.single(); wallmesh.material_override = Level.dyn_mat(); wallmesh.off = Vector3(0, 0, .8); wallmesh.both = true; add_child(wallmesh); wallmesh.reprobe()
	if wallmesh: wallmesh.visible = v
	for c in body.get_children(): c.disabled = false
