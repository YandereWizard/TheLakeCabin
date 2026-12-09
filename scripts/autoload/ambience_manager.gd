extends Node

const LAYERS_PATH := "res://data/ambience/layers.json"
const INDEX_PATH := "res://data/ambience/index.json"
const FADE_SEC := 1.15
const SRC_H := 1152.0

var loop_defs: Dictionary = {}
var oneshot_defs: Dictionary = {}
var rooms: Dictionary = {}

var active_room: String = ""
var active_slot: String = ""
var active_loops: Array = []
var active_oneshots: Array = []

var stove_pan: float = 0.0
var stove_gain_db: float = -80.0
var window_pan: float = 0.0

var _loop_players: Dictionary = {}
var _oneshot_pool: Array = []
var _oneshot_i: int = 0
var _shot_timers: Dictionary = {}
var _alive: bool = true
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_load_data()
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.name = "AmbienceOneshot%d" % i
		p.bus = "Ambience"
		add_child(p)
		_oneshot_pool.append(p)
	_refresh_profile(true)


func _load_data() -> void:
	var layers: Variant = JsonIo.read(LAYERS_PATH)
	if layers is Dictionary:
		loop_defs = (layers as Dictionary).get("loops", {})
		oneshot_defs = (layers as Dictionary).get("oneshots", {})
	var index: Variant = JsonIo.read(INDEX_PATH)
	if index is Array:
		for room_id in index:
			var path := "res://data/ambience/%s.json" % str(room_id)
			var data: Variant = JsonIo.read(path)
			if data is Dictionary:
				rooms[str(room_id)] = data


func _process(delta: float) -> void:
	if not _alive:
		return
	_refresh_profile(false)
	_update_spatial()
	_fade_loops(delta)
	_tick_oneshots(delta)


func _refresh_profile(force: bool) -> void:
	var room := _profile_room()
	var slot := _profile_slot(room)
	if not force and room == active_room and slot == active_slot:
		return
	active_room = room
	active_slot = slot
	var profile := _slot_profile(room, slot)
	var loops: Array = profile.get("loops", [])
	var shots: Array = profile.get("oneshots", [])
	active_loops = []
	for id in loops:
		active_loops.append(str(id))
		_ensure_loop(str(id))
	active_oneshots = []
	for id in shots:
		active_oneshots.append(str(id))
	_rebuild_oneshot_timers()


func _profile_room() -> String:
	if GameState == null or not GameState.started:
		return "_menu"
	if rooms.has(GameState.current_room):
		return GameState.current_room
	return "_default"


func _profile_slot(room: String) -> String:
	var table: Dictionary = rooms.get(room, {})
	var slots: Dictionary = table.get("slots", {})
	if room == "_menu":
		return "default" if slots.has("default") else _first_key(slots)
	if GameState != null and GameState.lighting_pass() == "late" and slots.has("late"):
		return "late"
	if TimeManager != null:
		var sid := TimeManager.slot_id()
		if slots.has(sid):
			return sid
	if slots.has("default"):
		return "default"
	return _first_key(slots)


func _first_key(d: Dictionary) -> String:
	for k in d.keys():
		return str(k)
	return "default"


func _slot_profile(room: String, slot: String) -> Dictionary:
	var table: Dictionary = rooms.get(room, {})
	var slots: Dictionary = table.get("slots", {})
	if slots.has(slot):
		return slots[slot]
	return {}


func _ensure_loop(id: String) -> void:
	if _loop_players.has(id):
		return
	var def: Dictionary = loop_defs.get(id, {})
	var path := str(def.get("stream", ""))
	var p := AudioStreamPlayer.new()
	p.name = "Loop_%s" % id
	p.bus = str(def.get("bus", "Ambience"))
	p.volume_db = -80.0
	if path != "" and ResourceLoader.exists(path):
		var stream: Resource = load(path)
		_make_looping(stream)
		p.stream = stream
	p.finished.connect(_restart_if_playing.bind(p))
	add_child(p)
	_loop_players[id] = {"player": p, "lin": 0.0}


func _make_looping(stream: Resource) -> void:
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD


func _restart_if_playing(player: AudioStreamPlayer) -> void:
	if not _alive or not is_instance_valid(player):
		return
	if player.volume_db > -70.0:
		player.play()


func _update_spatial() -> void:
	stove_pan = _hotspot_pan("living_room", "wood_stove")
	window_pan = _hotspot_pan(GameState.current_room if GameState and GameState.started else "living_room", "window")
	_set_panner("Stove", stove_pan)
	_set_panner("Window", window_pan)
	stove_gain_db = hotspot_gain_db("living_room", "wood_stove", 2.0, -6.0, -12.0)


func _set_panner(bus_name: String, pan: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	for i in AudioServer.get_bus_effect_count(idx):
		var fx := AudioServer.get_bus_effect(idx, i)
		if fx is AudioEffectPanner:
			(fx as AudioEffectPanner).pan = clampf(pan, -1.0, 1.0)
			return


func view_size() -> Vector2:
	var fallback := Vector2(
		float(ProjectSettings.get_setting("display/window/size/viewport_width", 1280)),
		float(ProjectSettings.get_setting("display/window/size/viewport_height", 720))
	)
	if is_inside_tree():
		var view := get_viewport()
		if view:
			var r := view.get_visible_rect().size
			if r.x >= 64.0 and r.y >= 64.0:
				return r
	return fallback


func hotspot_screen_x(room_id: String, hotspot_id: String) -> float:
	var vs := view_size()
	var scale := vs.y / SRC_H
	var table: Dictionary = ArtIo.read_hotspots(room_id, "day")
	var raw: Variant = table.get(hotspot_id, [])
	var box: Array = raw if raw is Array else []
	var rect := ArtIo.box_to_rect(box)
	if rect.size == Vector2.ZERO:
		return vs.x * 0.5
	var world_x := (rect.position.x + rect.size.x * 0.5) * scale
	var pan_x := float(GameState.pan_offsets.get(room_id, 0.0)) if GameState else 0.0
	return world_x + pan_x


func _hotspot_pan(room_id: String, hotspot_id: String) -> float:
	var vs := view_size()
	var sx := hotspot_screen_x(room_id, hotspot_id)
	return clampf((sx - vs.x * 0.5) / maxf(vs.x * 0.52, 1.0), -1.0, 1.0)


func hotspot_gain_db(room_id: String, hotspot_id: String, near_db: float, far_db: float, off_db: float) -> float:
	var vs := view_size()
	var view_w := vs.x
	var sx := hotspot_screen_x(room_id, hotspot_id)
	if GameState and GameState.started and GameState.current_room != room_id:
		return off_db - 8.0
	if sx < -80.0 or sx > view_w + 80.0:
		return off_db
	var t := clampf(absf(sx - view_w * 0.5) / (view_w * 0.5), 0.0, 1.0)
	return lerpf(near_db, far_db, t)


func _fade_loops(delta: float) -> void:
	var step := delta / FADE_SEC
	for id in _loop_players.keys():
		var rec: Dictionary = _loop_players[id]
		var player: AudioStreamPlayer = rec["player"]
		var def: Dictionary = loop_defs.get(id, {})
		var target := 0.0
		if id in active_loops:
			var base := db_to_linear(float(def.get("volume_db", -12.0)))
			var spatial: Dictionary = def.get("spatial", {})
			if not spatial.is_empty():
				var room := str(spatial.get("room", GameState.current_room if GameState else ""))
				var hs := str(spatial.get("hotspot", ""))
				var gdb := hotspot_gain_db(
					room,
					hs,
					float(spatial.get("near_db", 0.0)),
					float(spatial.get("far_db", -6.0)),
					float(spatial.get("offscreen_db", -12.0))
				)
				base *= db_to_linear(gdb)
			target = base
		var lin := float(rec.get("lin", 0.0))
		lin = move_toward(lin, target, step * maxf(target, 0.35))
		rec["lin"] = lin
		player.volume_db = linear_to_db(maxf(lin, 0.0001)) if lin > 0.0008 else -80.0
		if lin > 0.0008:
			if player.stream and not player.playing:
				player.play()
		elif player.playing and lin <= 0.0008 and target <= 0.0008:
			player.stop()


func _rebuild_oneshot_timers() -> void:
	_shot_timers.clear()
	for id in active_oneshots:
		var def: Dictionary = oneshot_defs.get(id, {})
		if def.is_empty():
			continue
		_shot_timers[id] = _rng.randf_range(float(def.get("min_s", 8.0)) * 0.35, float(def.get("max_s", 20.0)))


func _tick_oneshots(delta: float) -> void:
	if get_tree() and get_tree().paused:
		return
	for id in _shot_timers.keys():
		_shot_timers[id] = float(_shot_timers[id]) - delta
		if float(_shot_timers[id]) > 0.0:
			continue
		var def: Dictionary = oneshot_defs.get(id, {})
		_shot_timers[id] = _rng.randf_range(float(def.get("min_s", 8.0)), float(def.get("max_s", 20.0)))
		if _rng.randf() > float(def.get("chance", 1.0)):
			continue
		_play_oneshot(def)


func _play_oneshot(def: Dictionary) -> void:
	var pool: Array = def.get("pool", [])
	if pool.is_empty() or _oneshot_pool.is_empty():
		return
	var path := str(pool[_rng.randi_range(0, pool.size() - 1)])
	if not ResourceLoader.exists(path):
		return
	var p: AudioStreamPlayer = _oneshot_pool[_oneshot_i]
	_oneshot_i = (_oneshot_i + 1) % _oneshot_pool.size()
	p.stream = load(path)
	p.bus = str(def.get("bus", "Ambience"))
	p.volume_db = float(def.get("volume_db", -16.0))
	p.pitch_scale = _rng.randf_range(0.94, 1.06)
	p.play()


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE or what == NOTIFICATION_PREDELETE:
		shutdown()


func silence() -> void:
	_alive = false
	for rec in _loop_players.values():
		var p: AudioStreamPlayer = rec["player"]
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	for p in _oneshot_pool:
		if p != null and is_instance_valid(p):
			p.stop()
			p.stream = null
	for child in get_children():
		if child is AudioStreamPlayer:
			(child as AudioStreamPlayer).stop()
			(child as AudioStreamPlayer).stream = null


func shutdown() -> void:
	silence()
	if _loop_players.is_empty() and _oneshot_pool.is_empty():
		return
	for rec in _loop_players.values():
		var p: AudioStreamPlayer = rec["player"]
		if p != null and is_instance_valid(p):
			if p.get_parent() == self:
				remove_child(p)
			p.free()
	_loop_players.clear()
	for p in _oneshot_pool:
		if p != null and is_instance_valid(p):
			if p.get_parent() == self:
				remove_child(p)
			p.free()
	_oneshot_pool.clear()


func debug_snapshot() -> Dictionary:
	var playing: Array = []
	for id in _loop_players.keys():
		var rec: Dictionary = _loop_players[id]
		if float(rec.get("lin", 0.0)) > 0.002:
			playing.append(id)
	return {
		"room": active_room,
		"slot": active_slot,
		"loops": active_loops,
		"oneshots": active_oneshots,
		"playing": playing,
		"stove_pan": stove_pan,
		"stove_gain_db": stove_gain_db,
		"stove_screen_x": hotspot_screen_x("living_room", "wood_stove"),
		"window_pan": window_pan,
		"pan_offset": float(GameState.pan_offsets.get("living_room", 0.0)) if GameState else 0.0,
	}
