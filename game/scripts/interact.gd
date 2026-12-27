class_name Interact
extends Node3D
static var all: Array[Interact] = []
var key := "p_use"; var cb: Callable; var enabled := true; var radius := 2.1; var suffix := ""; var one_shot := false
static func make(parent: Node, p: Vector3, k: String, f: Callable, r := 2.1) -> Interact:
	var i := Interact.new(); i.position = p; i.key = k; i.cb = f; i.radius = r; parent.add_child(i); return i
func _enter_tree() -> void: all.append(self)
func _exit_tree() -> void: all.erase(self)
func label() -> String: return (G.t(key) + " " + suffix).strip_edges()
func fire() -> void:
	if not enabled: return
	if one_shot: enabled = false
	if cb.is_valid(): cb.call()
