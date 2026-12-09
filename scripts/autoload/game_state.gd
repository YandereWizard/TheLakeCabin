extends Node

const ROOMS_PATH := "res://data/rooms.json"
const ITEMS_PATH := "res://data/items.json"
const RECIPES_PATH := "res://data/recipes.json"
const STATIONS_PATH := "res://data/stations.json"
const SPEAKERS_PATH := "res://data/speakers.json"
const EXAMINES_PATH := "res://data/examines.json"

var rooms: Dictionary = {}
var items: Dictionary = {}
var recipes: Dictionary = {}
var stations: Dictionary = {}
var speakers: Dictionary = {}
var examines: Dictionary = {}

var current_room: String = "living_room"
var radio_on: bool = true
var radio_freq: float = 92.3
var object_state: Dictionary = {}
var weather: String = "overcast"
var pan_offsets: Dictionary = {}
var closeup: String = ""
var started: bool = false


func _ready() -> void:
	_load_tables()


func _load_tables() -> void:
	rooms = JsonIo.read(ROOMS_PATH)
	items = JsonIo.read(ITEMS_PATH)
	recipes = JsonIo.read(RECIPES_PATH)
	stations = JsonIo.read(STATIONS_PATH)
	speakers = JsonIo.read(SPEAKERS_PATH)
	examines = JsonIo.read(EXAMINES_PATH)


func new_game() -> void:
	started = true
	current_room = "living_room"
	radio_on = true
	radio_freq = 92.3
	closeup = ""
	weather = "overcast"
	object_state = {
		"kitchen/fridge": "closed",
		"living_room/radio": "on",
	}
	pan_offsets.clear()
	TimeManager.reset()
	InventoryManager.reset_to_new_game()
	ResourceManager.reset_to_new_game()
	StoryManager.reset_to_new_game()
	BroadcastManager.reset_playback()
	EventBus.room_changed.emit(current_room)
	EventBus.time_changed.emit(TimeManager.day, TimeManager.slot)


func lighting_pass() -> String:
	# Late outbreak paintings from Day 8 onward (reachable in a long playtest).
	if TimeManager.day >= 8:
		return "late"
	if TimeManager.is_nightish():
		return "night"
	return "day"


func set_object(key: String, value: String) -> void:
	object_state[key] = value
	EventBus.object_state_changed.emit()


func get_object(key: String, default_value: String = "") -> String:
	return str(object_state.get(key, default_value))


func examine_text(room_id: String, hotspot: String) -> String:
	var key := "%s/%s" % [room_id, hotspot]
	var entry: Variant = examines.get(key, {})
	if entry is String:
		return entry
	if entry is Dictionary:
		var day_key := "day:%d" % TimeManager.day
		if entry.has(day_key):
			return str(entry[day_key])
		var slot_key := "%s:%s" % [day_key, TimeManager.slot_id()]
		if entry.has(slot_key):
			return str(entry[slot_key])
		return str(entry.get("default", "Nothing to add."))
	return "You look. The cabin looks back."


func to_dict() -> Dictionary:
	return {
		"current_room": current_room,
		"radio_on": radio_on,
		"radio_freq": radio_freq,
		"object_state": object_state.duplicate(true),
		"weather": weather,
		"pan_offsets": pan_offsets.duplicate(true),
	}


func from_dict(data: Dictionary) -> void:
	started = true
	current_room = str(data.get("current_room", "living_room"))
	radio_on = bool(data.get("radio_on", true))
	radio_freq = float(data.get("radio_freq", 92.3))
	object_state = data.get("object_state", {})
	weather = str(data.get("weather", "overcast"))
	pan_offsets = data.get("pan_offsets", {})
	closeup = ""
