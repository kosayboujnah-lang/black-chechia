extends SceneTree
func _initialize() -> void:
	await process_frame
	var n := 0
	for d in ["scripts", "ui", "levels", "characters", "tests"]:
		for f in DirAccess.get_files_at("res://" + d):
			if f.ends_with(".gd"):
				var s: GDScript = load("res://%s/%s" % [d, f]); n += 1
				if s == null or not s.can_instantiate(): print("BAD ", d, "/", f)
	print("PARSE done ", n); quit()
