extends Node

const INDEX_PATH := "res://data/broadcasts/index.json"

var programs: Array = []
var by_key: Dictionary = {}
var current: Dictionary = {}
var line_index: int = 0
var line_timer: float = 0.0
var playing: bool = false
var locked_station: String = ""
var clarity: float = 0.0


func _ready() -> void:
	_load_programs()


func _load_programs() -> void:
	programs.clear()
	by_key.clear()
	var index: Variant = JsonIo.read(INDEX_PATH)
	if index is Array:
		for id in index:
			var path := "res://data/broadcasts/%s.json" % str(id)
			var prog: Variant = JsonIo.read(path)
			if prog is Dictionary and prog.has("id"):
				programs.append(prog)
	_rebuild_index()


func _rebuild_index() -> void:
	by_key.clear()
	for prog in programs:
		var station := str(prog.get("station", ""))
		var day := int(prog.get("day", 1))
		var slots: Array = prog.get("slots", [])
		for s in slots:
			var key := _key(station, day, str(s))
			if not by_key.has(key):
				by_key[key] = []
			by_key[key].append(prog)


func _key(station: String, day: int, slot_id: String) -> String:
	return "%s|%d|%s" % [station, day, slot_id]


func reset_playback() -> void:
	current = {}
	line_index = 0
	line_timer = 0.0
	playing = false
	locked_station = ""
	_sync_from_radio()


func on_time_changed() -> void:
	if locked_station != "":
		_start_program_for(locked_station, true)


func set_clarity(value: float, station_id: String) -> void:
	clarity = value
	var prev := locked_station
	if GameState.radio_on and value >= 0.62 and station_id != "":
		locked_station = station_id
	elif value < 0.45:
		locked_station = ""
	EventBus.radio_clarity_changed.emit(clarity, locked_station)
	if locked_station != prev:
		if locked_station == "":
			playing = false
			current = {}
			AudioManager.set_static_level(1.0)
			EventBus.broadcast_line.emit("", "", "", "")
		else:
			_start_program_for(locked_station, false)
	AudioManager.set_static_level(clampf(1.0 - clarity, 0.0, 1.0))


func _process(delta: float) -> void:
	if not GameState.radio_on or not playing or current.is_empty():
		return
	if GameState.closeup != "" and GameState.closeup != "radio":
		pass
	line_timer -= delta
	if line_timer <= 0.0:
		_advance_line()


func _start_program_for(station_id: String, force: bool) -> void:
	var prog := _pick_program(station_id)
	if prog.is_empty():
		current = {
			"id": "bed_%s" % station_id.to_lower(),
			"station": station_id,
			"lines": [{
				"id": "bed",
				"speaker": "announcer",
				"text": _bed_text(station_id),
				"duration": 8.0,
				"voice_note": "Diegetic bed, no VO."
			}]
		}
	else:
		current = prog
	if force or str(current.get("id", "")) != str(prog.get("id", current.get("id", ""))):
		pass
	line_index = -1
	playing = true
	_advance_line()


func _pick_program(station_id: String) -> Dictionary:
	var key := _key(station_id, TimeManager.day, TimeManager.slot_id())
	var list: Array = by_key.get(key, [])
	if list.is_empty() and TimeManager.day > 1:
		key = _key(station_id, 1, TimeManager.slot_id())
		list = by_key.get(key, [])
	if list.is_empty():
		return {}
	return list[0]


func _advance_line() -> void:
	line_index += 1
	var lines: Array = current.get("lines", [])
	if line_index >= lines.size():
		var bid := str(current.get("id", ""))
		playing = false
		EventBus.broadcast_ended.emit(bid)
		line_index = -1
		line_timer = 1.6
		playing = true
		return
	var line: Dictionary = lines[line_index]
	var text := str(line.get("text", ""))
	var speaker := str(line.get("speaker", ""))
	var lid := str(line.get("id", "%02d" % line_index))
	var dur := float(line.get("duration", 4.5))
	line_timer = maxf(dur, 1.2)
	EventBus.broadcast_line.emit(text, speaker, str(current.get("id", "")), lid)
	AudioManager.play_broadcast_line(str(current.get("id", "")), lid, speaker, dur)
	if speaker in ["mike", "diane", "jan", "tom", "ruth", "roy"]:
		StoryManager.nudge("awareness", 0.15)


func _bed_text(station_id: String) -> String:
	match station_id:
		"WXMN":
			return "[A worn fiddle waltz on The Pine. No one talks over it.]"
		"WLKE":
			return "[Northland News holds a quiet tone between bulletins.]"
		"NOAA":
			return "[Weather radio. A second of silence. Then the cycle starts again.]"
		"KWLT":
			return "[A country instrumental. The Holt’s automation has no opinions.]"
		"LATELINE":
			return "[Late Line bed. A phone light that isn’t ringing.]"
		"EAS":
			return "[A legal tone, waiting.]"
		"SKIP":
			return "[Breathing that might be static.]"
		_:
			return "[Dead air, almost.]"


func sync_from_radio() -> void:
	var pair: Dictionary = station_at(GameState.radio_freq)
	set_clarity(float(pair.get("clarity", 0.0)), str(pair.get("id", "")))


func _sync_from_radio() -> void:
	sync_from_radio()


func station_at(freq: float) -> Dictionary:
	var best := ""
	var best_c := 0.0
	var table: Dictionary = GameState.stations
	var list: Array = table.get("stations", [])
	for st in list:
		var f := float(st.get("freq", 0))
		var window := float(st.get("window", 0.15))
		var dist := absf(freq - f)
		var c := clampf(1.0 - dist / window, 0.0, 1.0)
		if c > best_c:
			best_c = c
			best = str(st.get("id", ""))
	return {"id": best, "clarity": best_c}


func to_dict() -> Dictionary:
	return {
		"line_index": line_index,
		"broadcast_id": str(current.get("id", "")),
		"locked_station": locked_station,
	}


func from_dict(data: Dictionary) -> void:
	locked_station = str(data.get("locked_station", ""))
	_sync_from_radio()
	if locked_station != "":
		_start_program_for(locked_station, true)
		var want := int(data.get("line_index", 0))
		line_index = max(want - 1, -1)
		_advance_line()
