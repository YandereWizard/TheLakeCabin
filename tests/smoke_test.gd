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

	_check_buses()
	_check_audio_files()
	var amb0: Dictionary = AmbienceManager.debug_snapshot()
	if str(amb0.get("room", "")) != "living_room":
		_fail("ambience room %s" % str(amb0.get("room", "")))
	elif not "cabin_tone" in amb0.get("loops", []) or not "stove_crackle" in amb0.get("loops", []):
		_fail("living room missing cabin/stove loops: %s" % str(amb0.get("loops", [])))
	else:
		_ok("ambience living_room %s" % str(amb0.get("loops", [])))
	var pan_before := float(amb0.get("stove_screen_x", 0.0))
	var stereo_before := float(amb0.get("stove_pan", 0.0))
	if game.room_view:
		game.room_view.nudge_pan(400)
		await get_tree().process_frame
		await get_tree().process_frame
		_ok("pan")
		var amb_pan: Dictionary = AmbienceManager.debug_snapshot()
		var pan_after := float(amb_pan.get("stove_screen_x", pan_before))
		var stereo_after := float(amb_pan.get("stove_pan", stereo_before))
		if is_equal_approx(pan_after, pan_before) and is_equal_approx(stereo_after, stereo_before):
			_fail("stove spatial did not move (x=%.1f pan=%.3f offset=%.1f)" % [
				pan_before, stereo_before, float(amb_pan.get("pan_offset", 0.0))
			])
		else:
			_ok("stove spatial x %.1f -> %.1f pan %.2f -> %.2f" % [pan_before, pan_after, stereo_before, stereo_after])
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
	await get_tree().process_frame
	await get_tree().process_frame
	var mix_close := AudioManager.cooking_mix
	var prox_close := AudioManager.cooking_proximity
	if mix_close <= 0.02:
		_fail("cooking mix silent in closeup (%.3f)" % mix_close)
	elif prox_close < 0.9:
		_fail("cooking proximity in closeup %.3f" % prox_close)
	else:
		_ok("cooking closeup mix=%.3f prox=%.2f" % [mix_close, prox_close])
	game.cooking_closeup.close()
	await get_tree().process_frame
	await get_tree().process_frame
	var mix_kitchen := AudioManager.cooking_mix
	var prox_kitchen := AudioManager.cooking_proximity
	if prox_kitchen >= prox_close * 0.9:
		_fail("kitchen proximity not quieter than closeup (%.3f vs %.3f)" % [prox_kitchen, prox_close])
	elif mix_kitchen <= 0.0:
		_fail("kitchen cooking mix died after stepping back")
	else:
		_ok("cooking kitchen mix=%.3f prox=%.2f" % [mix_kitchen, prox_kitchen])
	await game.goto_room("living_room")
	await get_tree().process_frame
	await get_tree().process_frame
	var mix_living := AudioManager.cooking_mix
	var prox_living := AudioManager.cooking_proximity
	if prox_living >= prox_kitchen:
		_fail("living-room cooking not quieter than kitchen (%.3f vs %.3f)" % [prox_living, prox_kitchen])
	else:
		_ok("cooking living mix=%.3f prox=%.2f" % [mix_living, prox_living])
	await game.goto_room("kitchen")
	game.open_closeup("cooking")
	await get_tree().process_frame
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

	print("SMOKE: audio settings / night")
	AudioManager.set_bus_linear("SFX", 0.42)
	if not FileAccess.file_exists(AudioManager.SETTINGS_PATH):
		_fail("user://settings.json missing")
	else:
		_ok("settings file written")
	AudioManager.set_bus_linear("SFX", 1.0)
	var saved_slot := TimeManager.slot
	TimeManager.slot = TimeManager.Slot.NIGHT
	EventBus.time_changed.emit(TimeManager.day, TimeManager.slot)
	for i in 4:
		await get_tree().process_frame
	var night: Dictionary = AmbienceManager.debug_snapshot()
	if str(night.get("slot", "")) != "night":
		_fail("night ambience slot %s" % str(night.get("slot", "")))
	elif not "insects" in night.get("loops", []) and not "wind_night" in night.get("loops", []):
		_fail("night loops %s" % str(night.get("loops", [])))
	else:
		_ok("night ambience %s" % str(night.get("loops", [])))
	TimeManager.slot = saved_slot
	EventBus.time_changed.emit(TimeManager.day, TimeManager.slot)
	if game:
		game.queue_free()
		game = null
		await get_tree().process_frame
		await get_tree().process_frame
	AudioManager.silence()
	AmbienceManager.silence()
	for i in 8:
		await get_tree().process_frame
	AudioManager.shutdown()
	AmbienceManager.shutdown()
	for i in 8:
		await get_tree().process_frame


func _check_buses() -> void:
	for bus in ["Master", "Music", "Ambience", "SFX", "Radio", "Voice", "RadioMuffled", "VoiceMuffled", "Stove", "Window"]:
		if AudioServer.get_bus_index(bus) < 0:
			_fail("missing bus %s" % bus)
	_ok("audio buses present")


func _check_audio_files() -> void:
	for p in [
		"res://audio/ambient/loops/cabin_tone.ogg",
		"res://audio/ambient/loops/stove_crackle.ogg",
		"res://audio/ambient/loops/wind_night.ogg",
		"res://audio/ambient/loops/lake_lapping.ogg",
		"res://audio/ambient/loops/night_insects.ogg",
		"res://audio/sfx/cooking/sizzle.ogg",
		"res://audio/sfx/cooking/sizzle_burn.ogg",
		"res://audio/sfx/cooking/pot_boil.ogg",
		"res://audio/sfx/cooking/knob_click.ogg",
		"res://audio/sfx/cooking/gas_whoosh.ogg",
		"res://audio/sfx/cooking/drop_egg.ogg",
		"res://audio/sfx/cooking/plate_clink.ogg",
		"res://data/ambience/layers.json",
		"res://data/ambience/living_room.json",
		"res://data/ambience/kitchen.json",
	]:
		if not (ResourceLoader.exists(p) or FileAccess.file_exists(p)):
			_fail("missing audio %s" % p)
	_ok("audio files present")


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
