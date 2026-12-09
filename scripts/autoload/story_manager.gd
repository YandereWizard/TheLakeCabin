extends Node

var flags: Dictionary = {}
var hidden: Dictionary = {}


func reset_to_new_game() -> void:
	flags.clear()
	hidden = {
		"preparation": 12.0,
		"trust": 40.0,
		"humanity": 50.0,
		"awareness": 8.0,
		"isolation": 20.0,
	}


func set_flag(flag: String, value: Variant = true) -> void:
	flags[flag] = value


func has_flag(flag: String) -> bool:
	return bool(flags.get(flag, false))


func nudge(stat: String, amount: float) -> void:
	if not hidden.has(stat):
		hidden[stat] = 0.0
	hidden[stat] = clampf(float(hidden[stat]) + amount, 0.0, 100.0)


func get_hidden(stat: String) -> float:
	return float(hidden.get(stat, 0.0))


func to_dict() -> Dictionary:
	return {"flags": flags.duplicate(true), "hidden": hidden.duplicate(true)}


func from_dict(data: Dictionary) -> void:
	flags = data.get("flags", {})
	hidden = data.get("hidden", {})
