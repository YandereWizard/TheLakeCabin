extends Node

const MAX_SLOTS := 8
const MAX_STACK := 4

## Array of { "id": String, "count": int } or empty {}.
var slots: Array = []


func _ready() -> void:
	reset_to_new_game()


func reset_to_new_game() -> void:
	slots = []
	for i in MAX_SLOTS:
		slots.append({})
	add("eggs", 2)
	add("bacon", 1)
	add("beans", 1)
	add("potato", 1)
	add("walleye", 1)
	add("coffee_grounds", 2)
	add("matches", 1)
	EventBus.inventory_changed.emit()


func add(item_id: String, count: int = 1) -> bool:
	var remaining := count
	for slot in slots:
		if slot.get("id", "") == item_id:
			var space: int = MAX_STACK - int(slot.get("count", 0))
			var put: int = min(space, remaining)
			slot["count"] = int(slot["count"]) + put
			remaining -= put
			if remaining <= 0:
				EventBus.inventory_changed.emit()
				return true
	for i in slots.size():
		if slots[i].is_empty():
			var put: int = min(MAX_STACK, remaining)
			slots[i] = {"id": item_id, "count": put}
			remaining -= put
			if remaining <= 0:
				EventBus.inventory_changed.emit()
				return true
	EventBus.inventory_changed.emit()
	return remaining <= 0


func remove(item_id: String, count: int = 1) -> bool:
	if count_of(item_id) < count:
		return false
	var remaining := count
	for i in slots.size():
		var slot: Dictionary = slots[i]
		if slot.get("id", "") != item_id:
			continue
		var have: int = int(slot.get("count", 0))
		var take: int = min(have, remaining)
		have -= take
		remaining -= take
		if have <= 0:
			slots[i] = {}
		else:
			slot["count"] = have
			slots[i] = slot
		if remaining <= 0:
			break
	EventBus.inventory_changed.emit()
	return true


func count_of(item_id: String) -> int:
	var total := 0
	for slot in slots:
		if slot.get("id", "") == item_id:
			total += int(slot.get("count", 0))
	return total


func item_at(index: int) -> Dictionary:
	if index < 0 or index >= slots.size():
		return {}
	return slots[index]


func take_one_from_slot(index: int) -> String:
	var slot: Dictionary = item_at(index)
	if slot.is_empty():
		return ""
	var id := str(slot["id"])
	var count: int = int(slot["count"]) - 1
	if count <= 0:
		slots[index] = {}
	else:
		slot["count"] = count
		slots[index] = slot
	EventBus.inventory_changed.emit()
	return id


func to_dict() -> Dictionary:
	return {"slots": slots.duplicate(true)}


func from_dict(data: Dictionary) -> void:
	slots = data.get("slots", [])
	while slots.size() < MAX_SLOTS:
		slots.append({})
	EventBus.inventory_changed.emit()
