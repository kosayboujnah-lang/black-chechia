extends Node
## Global state: settings, save, texts, evidence.
signal lang_changed
signal settings_changed

const VERSION := "1.1.0"
const LANGS := ["tn", "ar", "fr", "en"]
const LANG_NAMES := ["دارجة تونسية", "العربية الفصحى", "Français", "English"]
const EVIDENCE := 15
const CORE := [10, 11, 12, 13, 14]
const DEF_KEYS := {"fwd": KEY_W, "bck": KEY_S, "lft": KEY_A, "rgt": KEY_D, "run": KEY_SHIFT, "crouch": KEY_C, "use": KEY_E, "torch": KEY_F, "bag": KEY_TAB, "pause": KEY_ESCAPE}
var set := {"quality": 1, "scale": 1.0, "fps": 60, "sens": 1.0, "music": .7, "sfx": .9, "lang": 0, "subs": 1, "scares": false, "shake": true, "flash": false, "keys": DEF_KEYS.duplicate(), "look": {}, "v": 1}
var save := {"chapter": 1, "step": 0, "max": 1, "ev": [], "items": [], "flags": {}, "endings": [], "started": false}
var ui_t := {}; var lines := {}
var touch := false
var bot := false          # autoplay used by the automated story test
var film := false         # bot that plays at a human pace with the full interface on screen (review + trailer)
var quick := false        # bot without film: skip every wait
var bot_ending := 1
var bot_fast := 1.0
var player: Node = null
var level: Node = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for l in _rows("res://data/ui.txt"): ui_t[l[0]] = l.slice(1)
	for l in _rows("res://data/lines.txt"): lines[l[0]] = {who = l[1], t = l.slice(2)}
	touch = DisplayServer.is_touchscreen_available() and (OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"))
	if touch: set.quality = 0
	_load(); if OS.has_feature("web") and int(set.keys.crouch) == KEY_CTRL: set.keys.crouch = KEY_C # Ctrl+W closes the browser tab
	apply()

func _rows(p: String) -> Array:
	var r := []
	for l in FileAccess.get_file_as_string(p).split("\n"):
		l = l.strip_edges()
		if l != "" and l[0] != "#": r.append(l.split("|"))
	return r

func t(k: String) -> String:
	if not ui_t.has(k): return k
	var s: String = ui_t[k][set.lang].replace("\\n", "\n")
	if "{" in s:
		for a in DEF_KEYS: s = s.replace("{%s}" % a, OS.get_keycode_string(set.keys[a]))
	return s

func rtl() -> bool: return set.lang < 2

func _load() -> void:
	if OS.get_cmdline_user_args().has("--fresh"): return
	for p in [["user://settings.json", set], ["user://save.json", save]]:
		if FileAccess.file_exists(p[0]):
			var d = JSON.parse_string(FileAccess.get_file_as_string(p[0]))
			if d is Dictionary:
				for k in d:
					if p[1].has(k) and (typeof(d[k]) == typeof(p[1][k]) or (d[k] is float and p[1][k] is int)):
						p[1][k] = int(d[k]) if p[1][k] is int else d[k]
	for a in DEF_KEYS: set.keys[a] = int(set.keys.get(a, DEF_KEYS[a]))
	save.ev = save.ev.map(func(x): return int(x)); save.endings = save.endings.map(func(x): return int(x))
	set.lang = clampi(set.lang, 0, 3); set.quality = clampi(set.quality, 0, 2); save.chapter = clampi(save.chapter, 1, 6)

func _write(p: String, d: Dictionary) -> void:
	if bot: return
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))

func save_settings() -> void: _write("user://settings.json", set)

func checkpoint(ch: int, step: int) -> void:
	save.chapter = ch; save.step = step; save.max = maxi(save.max, ch); save.started = true
	_write("user://save.json", save)

func new_game() -> void:
	save.chapter = 1; save.step = 0; save.items = []; save.flags = {}; save.started = true; _write("user://save.json", save)

func apply() -> void:
	Engine.max_fps = int(set.fps)
	for b in [["Music", set.music], ["Sfx", set.sfx]]:
		var i := AudioServer.get_bus_index(b[0])
		if i < 0: AudioServer.add_bus(); i = AudioServer.bus_count - 1; AudioServer.set_bus_name(i, b[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(.0001, b[1])))
	RenderingServer.global_shader_parameter_set("normal_on", 1.0 if set.quality > 0 else 0.0)
	var vp := get_viewport()
	vp.scaling_3d_scale = set.scale * [.7, 1.0, 1.0][set.quality]
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_4X][set.quality]
	settings_changed.emit()

func has_ev(i: int) -> bool: return i in save.ev
func add_ev(i: int) -> void:
	if not has_ev(i): save.ev.append(i); _write("user://save.json", save)
func core_count() -> int: return CORE.filter(has_ev).size()
func flag(k: String, v = null):
	if v != null: save.flags[k] = v
	return save.flags.get(k, false)
func item(k: String, on := true) -> void:
	if on and not k in save.items: save.items.append(k)
	elif not on: save.items.erase(k)
func has_item(k: String) -> bool: return k in save.items

func key_down(a: String) -> bool: return Input.is_physical_key_pressed(set.keys[a])
func is_key(e: InputEvent, a: String) -> bool:
	return e is InputEventKey and e.pressed and not e.echo and (e.physical_keycode == set.keys[a] or e.keycode == set.keys[a])
