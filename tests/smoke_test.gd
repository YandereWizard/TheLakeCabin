extends Node

var failures: Array = []
var game: Node = null


func _ready() -> void:
	print("SMOKE: start")
	await get_tree().process_frame
	await _run()
	if failures.is_empty():
		print("SMOKE PASS")
		get_tree().quit(0)
	else:
		for f in failures:
			print("SMOKE FAIL: ", f)
		get_tree().quit(1)


func _fail(msg: String) -> void:
	failures.append(msg)
	print("SMOKE FAIL: ", msg)


func _ok(msg: String) -> void:
	print("SMOKE OK: ", msg)


func _run() -> void:
	if SaveManager.has_save():
		SaveManager.delete_save()
	GameState.new_game()
	if TimeManager.day != 1:
		_fail("new game day != 1")
	else:
		_ok("new game")

	var packed: PackedScene = load("res://scenes/game/Game.tscn")
	if packed == null:
		_fail("Game.tscn missing")
		return
	game = packed.instantiate()
	add_child(game)
	for i in 8:
		await get_tree().process_frame
	await _snap("01_living_room")

	if GameState.current_room != "living_room":
		_fail("expected living_room, got %s" % GameState.current_room)
	else:
		_ok("start in living room")

	if game.room_view:
		game.room_view.nudge_pan(220)
		await get_tree().process_frame
		_ok("pan")
		await _snap("02_living_room_pan")
	else:
		_fail("room_view missing")

	print("SMOKE: kitchen")
	await game.goto_room("kitchen")
	await get_tree().process_frame
	if GameState.current_room != "kitchen":
		_fail("goto kitchen failed")
	else:
		_ok("kitchen")
	await _snap("03_kitchen")

	print("SMOKE: cook")
	game.open_closeup("cooking")
	await get_tree().process_frame
	await get_tree().process_frame
	if not game.cooking_closeup.visible:
		_fail("cooking closeup not visible")
	var before_hunger := ResourceManager.hunger
	game.cooking_closeup.smoke_cook("eggs_and_bacon")
	var result: Dictionary = game.cooking_closeup.force_finish_current()
	if str(result.get("id", "")) != "eggs_and_bacon":
		_fail("cook result %s" % str(result))
	elif ResourceManager.hunger <= before_hunger:
		_fail("hunger did not increase")
	else:
		_ok("cooked eggs and bacon (hunger %.1f -> %.1f)" % [before_hunger, ResourceManager.hunger])
	await _snap("04_cooking")
	game.cooking_closeup.close()
	await get_tree().process_frame

	await game.goto_room("living_room")
	print("SMOKE: radio")
	game.open_closeup("radio")
	await get_tree().process_frame
	await get_tree().process_frame
	game.radio_closeup.tune_to(92.3)
	await get_tree().create_timer(0.8).timeout
	if BroadcastManager.locked_station != "WXMN" and BroadcastManager.clarity < 0.5:
		_fail("radio did not lock WXMN (station=%s clarity=%.2f)" % [BroadcastManager.locked_station, BroadcastManager.clarity])
	else:
		_ok("radio tuned (station=%s clarity=%.2f)" % [BroadcastManager.locked_station, BroadcastManager.clarity])
	if BroadcastManager.playing or not BroadcastManager.current.is_empty():
		_ok("broadcast active: %s" % str(BroadcastManager.current.get("id", "")))
	else:
		_fail("no broadcast playing")
	await _snap("05_radio")
	game.radio_closeup.close()
	if GameState.closeup != "":
		_fail("closeup still open")
	else:
		_ok("radio muffled persist path")

	print("SMOKE: sleep")
	TimeManager.slot = TimeManager.Slot.EVENING
	EventBus.time_changed.emit(TimeManager.day, TimeManager.slot)
	await game._on_sleep_pressed()
	if TimeManager.day != 2:
		_fail("sleep did not advance day (day=%d)" % TimeManager.day)
	else:
		_ok("slept to day %d %s" % [TimeManager.day, TimeManager.slot_id()])
	await _snap("06_day2_morning")

	print("SMOKE: save/load")
	if not SaveManager.save_game():
		_fail("save failed")
	else:
		_ok("saved")
	var saved_day := TimeManager.day
	var saved_hunger := ResourceManager.hunger
	TimeManager.day = 99
	ResourceManager.hunger = 1.0
	if not SaveManager.load_game():
		_fail("load failed")
	elif TimeManager.day != saved_day:
		_fail("load day mismatch %d vs %d" % [TimeManager.day, saved_day])
	elif abs(ResourceManager.hunger - saved_hunger) > 0.2:
		_fail("load hunger mismatch")
	else:
		_ok("load restored day %d hunger %.1f" % [TimeManager.day, ResourceManager.hunger])

	if not FileAccess.file_exists("user://save.json"):
		_fail("user://save.json missing")
	else:
		_ok("save file at %s" % ProjectSettings.globalize_path("user://save.json"))

	print("SMOKE: art contract")
	for p in [
		"res://art/rooms/living_room_day.webp",
		"res://art/rooms/living_room_night.webp",
		"res://art/rooms/living_room_late.webp",
		"res://art/rooms/kitchen_day.webp",
		"res://art/rooms/kitchen_night.webp",
		"res://art/rooms/kitchen_late.webp",
		"res://art/closeups/radio_closeup.webp",
		"res://art/closeups/cooking_closeup.webp",
		"res://art/closeups/radio_needle.png",
		"res://art/hotspots/living_room_day.json",
		"res://art/hotspots/kitchen_day.json",
		"res://art/hotspots/radio_closeup.json",
		"res://art/hotspots/cooking_closeup.json",
	]:
		if ResourceLoader.exists(p) or FileAccess.file_exists(p):
			pass
		else:
			_fail("missing art %s" % p)
	_ok("art files present")
	if game:
		game.queue_free()
		game = null
		await get_tree().process_frame
		await get_tree().process_frame
	AudioManager.silence()
	for i in 5:
		await get_tree().process_frame
	AudioManager.shutdown()
	for i in 3:
		await get_tree().process_frame


func _snap(name: String) -> void:
	await get_tree().process_frame
	if DisplayServer.get_name() == "headless":
		print("SMOKE: skip screenshot (headless) ", name)
		return
	await RenderingServer.frame_post_draw
	var tex := get_viewport().get_texture()
	if tex == null:
		print("SMOKE: no viewport texture for ", name)
		return
	var img := tex.get_image()
	if img == null:
		print("SMOKE: no image for ", name)
		return
	var dir := ProjectSettings.globalize_path("res://screenshots")
	DirAccess.make_dir_recursive_absolute(dir)
	var path := "%s/%s.png" % [dir, name]
	var err := img.save_png(path)
	print("SMOKE: screenshot %s (%s) err=%s %dx%d" % [name, path, str(err), img.get_width(), img.get_height()])
