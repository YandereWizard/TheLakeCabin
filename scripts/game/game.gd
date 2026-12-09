extends Node

@onready var room_host: Node2D = $World/RoomHost
@onready var room_view: Node2D = $World/RoomHost/RoomView
@onready var radio_closeup: Control = $CloseupLayer/RadioCloseup
@onready var cooking_closeup: Control = $CloseupLayer/CookingCloseup
@onready var hud: Control = $HUDLayer/HUD
@onready var pause_menu: Control = $PauseLayer/PauseMenu
@onready var fade_rect: ColorRect = $FadeLayer/Fade
@onready var sleep_btn: Button = $HUDLayer/SleepButton

var busy: bool = false
var last_examine: String = ""


func _ready() -> void:
	if not GameState.started:
		GameState.new_game()
	fade_rect.modulate.a = 1.0
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sleep_btn.pressed.connect(_on_sleep_pressed)
	room_view.hotspot_activated.connect(_on_hotspot)
	EventBus.time_changed.connect(_on_time)
	_refresh_sleep_btn()
	room_view.setup(GameState.current_room)
	AudioManager.set_radio_muffled(GameState.closeup != "radio")
	BroadcastManager.sync_from_radio()
	call_deferred("_fade_in")


func _fade_in() -> void:
	await _fade(0.0, 0.45)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.physical_keycode:
			KEY_ESCAPE:
				if GameState.closeup != "":
					_close_any_closeup()
				elif pause_menu.visible:
					pause_menu._resume()
				else:
					pause_menu.open_menu()
				get_viewport().set_input_as_handled()
			KEY_F5:
				SaveManager.save_game()
				EventBus.examine_requested.emit("Saved.")
			KEY_F9:
				if SaveManager.load_game():
					get_tree().reload_current_scene()


func _on_time(_d: int, _s: int) -> void:
	_refresh_sleep_btn()
	if GameState.closeup == "":
		room_view.setup(GameState.current_room)


func _refresh_sleep_btn() -> void:
	sleep_btn.visible = TimeManager.can_sleep() and GameState.closeup == ""
	if TimeManager.slot == TimeManager.Slot.AFTERNOON:
		sleep_btn.text = "Turn in early"
	else:
		sleep_btn.text = "Go to bed"


func _on_hotspot(id: String) -> void:
	if busy:
		return
	var actions: Dictionary = GameState.rooms.get(GameState.current_room, {}).get("actions", {})
	var act: Dictionary = actions.get(id, {})
	var kind := str(act.get("type", "examine"))
	match kind:
		"goto":
			await goto_room(str(act.get("target", "")))
		"closeup":
			open_closeup(str(act.get("target", "")))
		"sleep":
			_on_sleep_pressed()
		"toggle":
			_toggle_object(str(act.get("key", "%s/%s" % [GameState.current_room, id])), id)
		_:
			_examine(id)


func _examine(id: String) -> void:
	last_examine = GameState.examine_text(GameState.current_room, id)
	EventBus.examine_requested.emit(last_examine)
	if id == "window_lake" or id == "window_woods":
		StoryManager.nudge("awareness", 0.6)


func _toggle_object(key: String, _hotspot: String) -> void:
	var cur := GameState.get_object(key, "closed")
	var nxt := "open" if cur == "closed" else "closed"
	GameState.set_object(key, nxt)
	AudioManager.play_sfx("fridge")
	_examine(_hotspot if _hotspot != "" else key)


func _on_sleep_pressed() -> void:
	if busy:
		return
	if not TimeManager.can_sleep():
		EventBus.examine_requested.emit("Too early. The day still has a job for you.")
		return
	busy = true
	AudioManager.play_sfx("sleep")
	await _fade(1.0, 0.5)
	TimeManager.sleep()
	room_view.setup(GameState.current_room)
	await _fade(0.0, 0.6)
	busy = false
	EventBus.examine_requested.emit("Morning. The lake is still there.")


func goto_room(room_id: String) -> void:
	if room_id == "" or room_id == GameState.current_room:
		return
	if not GameState.rooms.has(room_id):
		EventBus.examine_requested.emit("That part of the cabin isn't in this build.")
		return
	busy = true
	AudioManager.play_sfx("fade_soft")
	await _fade(1.0, 0.28)
	GameState.current_room = room_id
	room_view.setup(room_id)
	EventBus.room_changed.emit(room_id)
	await _fade(0.0, 0.32)
	busy = false


func open_closeup(id: String) -> void:
	match id:
		"radio":
			radio_closeup.open_view()
		"cooking":
			cooking_closeup.open_view()
		_:
			EventBus.examine_requested.emit("Not in this build.")
	_refresh_sleep_btn()


func _close_any_closeup() -> void:
	if radio_closeup.visible:
		radio_closeup.close()
	if cooking_closeup.visible:
		cooking_closeup.close()
	_refresh_sleep_btn()


func _fade(alpha: float, dur: float) -> void:
	if fade_rect == null:
		return
	if DisplayServer.get_name() == "headless":
		fade_rect.modulate.a = alpha
		return
	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", alpha, dur)
	await tw.finished
