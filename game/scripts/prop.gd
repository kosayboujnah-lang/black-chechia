class_name Prop
extends MeshInstance3D
func _ready() -> void: add_to_group("probed"); reprobe()
func reprobe() -> void:
	if not is_inside_tree() or not is_instance_valid(G.level): return
	var c: Color = G.level.probe(global_position); material_override.set_shader_parameter("probe", Vector3(c.r, c.g, c.b))
func glow(v: float) -> void: material_override.set_shader_parameter("glow", v)
