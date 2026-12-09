extends Node

enum Slot { MORNING, AFTERNOON, EVENING, NIGHT }

const SLOT_IDS := ["morning", "afternoon", "evening", "night"]
const SLOT_LABELS := ["Morning", "Afternoon", "Evening", "Night"]

var day: int = 1
var slot: int = Slot.MORNING


func reset() -> void:
	day = 1
	slot = Slot.MORNING


func slot_id() -> String:
	return SLOT_IDS[slot]


func slot_label() -> String:
	return SLOT_LABELS[slot]


func is_nightish() -> bool:
	return slot == Slot.EVENING or slot == Slot.NIGHT


func can_sleep() -> bool:
	return slot == Slot.AFTERNOON or slot == Slot.EVENING or slot == Slot.NIGHT


func consume_slot() -> void:
	if slot >= Slot.NIGHT:
		sleep()
		return
	slot += 1
	ResourceManager.tick_slot()
	_apply_weather()
	StoryManager.nudge("isolation", 0.4)
	EventBus.time_changed.emit(day, slot)
	BroadcastManager.on_time_changed()


func sleep() -> void:
	if slot == Slot.AFTERNOON:
		ResourceManager.adjust_morale(-8)
		StoryManager.nudge("awareness", -2.0)
		StoryManager.nudge("isolation", 2.0)
	elif slot == Slot.MORNING:
		ResourceManager.adjust_morale(-4)
	ResourceManager.on_sleep()
	day += 1
	slot = Slot.MORNING
	_apply_weather()
	EventBus.time_changed.emit(day, slot)
	BroadcastManager.on_time_changed()
	AudioManager.play_sfx("sleep")


func _apply_weather() -> void:
	if day <= 1:
		GameState.weather = "overcast"
	elif day == 2:
		GameState.weather = "cold wind"
	elif day <= 4:
		GameState.weather = "hard freeze"
	elif day <= 6:
		GameState.weather = "cruel clear"
	else:
		GameState.weather = "lake skin"


func to_dict() -> Dictionary:
	return {"day": day, "slot": slot}


func from_dict(data: Dictionary) -> void:
	day = int(data.get("day", 1))
	slot = int(data.get("slot", 0))
	_apply_weather()
