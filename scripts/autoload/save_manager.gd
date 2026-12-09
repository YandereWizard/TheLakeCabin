extends Node

const SAVE_PATH := "user://save.json"
const VERSION := 1


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> bool:
	var payload := {
		"version": VERSION,
		"time": TimeManager.to_dict(),
		"game": GameState.to_dict(),
		"inventory": InventoryManager.to_dict(),
		"resources": ResourceManager.to_dict(),
		"story": StoryManager.to_dict(),
		"broadcast": BroadcastManager.to_dict(),
	}
	if not JsonIo.write_user(SAVE_PATH, payload):
		return false
	EventBus.game_saved.emit()
	return true


func load_game() -> bool:
	if not has_save():
		return false
	var data: Variant = JsonIo.read(SAVE_PATH)
	if data is Dictionary:
		_apply(data)
		return true
	return false


func _apply(data: Dictionary) -> void:
	GameState.from_dict(data.get("game", {}))
	TimeManager.from_dict(data.get("time", {}))
	InventoryManager.from_dict(data.get("inventory", {}))
	ResourceManager.from_dict(data.get("resources", {}))
	StoryManager.from_dict(data.get("story", {}))
	BroadcastManager.from_dict(data.get("broadcast", {}))
	EventBus.time_changed.emit(TimeManager.day, TimeManager.slot)
	EventBus.room_changed.emit(GameState.current_room)
	EventBus.resources_changed.emit()
	EventBus.inventory_changed.emit()


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)
