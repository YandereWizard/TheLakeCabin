extends Node

var hunger: float = 58.0
var warmth: float = 74.0
var morale: float = 68.0


func reset_to_new_game() -> void:
	hunger = 58.0
	warmth = 74.0
	morale = 68.0
	EventBus.resources_changed.emit()


func tick_slot() -> void:
	var hunger_d := 8.0
	var warmth_d := 5.0
	var morale_d := 2.0
	if TimeManager.slot == TimeManager.Slot.NIGHT:
		warmth_d += 4.0
		morale_d += 1.0
	if TimeManager.day >= 4:
		warmth_d += 2.0
	if TimeManager.day >= 7:
		morale_d += 1.5
		warmth_d += 2.0
	adjust_hunger(-hunger_d)
	adjust_warmth(-warmth_d)
	adjust_morale(-morale_d)


func on_sleep() -> void:
	adjust_warmth(12.0)
	adjust_hunger(-4.0)
	adjust_morale(3.0)


func adjust_hunger(delta: float) -> void:
	hunger = clampf(hunger + delta, 0.0, 100.0)
	EventBus.resources_changed.emit()


func adjust_warmth(delta: float) -> void:
	warmth = clampf(warmth + delta, 0.0, 100.0)
	EventBus.resources_changed.emit()


func adjust_morale(delta: float) -> void:
	morale = clampf(morale + delta, 0.0, 100.0)
	EventBus.resources_changed.emit()


func apply_meal(recipe: Dictionary, quality: String) -> void:
	var h := float(recipe.get("hunger", 20))
	var m := float(recipe.get("morale", 4))
	var w := float(recipe.get("warmth", 0))
	match quality:
		"cooked":
			pass
		"burnt":
			h *= 0.3
			m = minf(m, -6.0)
			w *= 0.4
		"raw":
			h *= 0.15
			m = -8.0
		"bitter":
			h *= 0.4
			m = 2.0
			w *= 0.7
	adjust_hunger(h)
	adjust_morale(m)
	adjust_warmth(w)
	if quality == "cooked":
		StoryManager.nudge("preparation", 3.0)
	elif quality == "burnt":
		StoryManager.nudge("preparation", -1.0)


func to_dict() -> Dictionary:
	return {"hunger": hunger, "warmth": warmth, "morale": morale}


func from_dict(data: Dictionary) -> void:
	hunger = float(data.get("hunger", 58))
	warmth = float(data.get("warmth", 74))
	morale = float(data.get("morale", 68))
	EventBus.resources_changed.emit()
