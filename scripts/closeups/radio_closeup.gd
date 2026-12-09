extends Control

signal closed

const FREQ_MIN := 88.0
const FREQ_MAX := 108.0

@onready var art: TextureRect = $Art
@onready var needle: TextureRect = $Needle
@onready var freq_label: Label = $FreqLabel
@onready var station_label: Label = $StationLabel
@onready var power_btn: Button = $PowerButton
@onready var back_btn: Button = $BackButton
@onready var hits: Control = $Hits

var dragging: bool = false
var scale_img: Vector2 = Vector2.ONE
var needle_track: Rect2 = Rect2(978, 372, 527, 118)
var hotspots: Dictionary = {}


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	power_btn.pressed.connect(_toggle_power)
	back_btn.pressed.connect(close)
	art.texture = ArtIo.closeup_tex("radio_closeup")
	var needle_tex := ArtIo.load_tex([
		"res://art/closeups/radio_needle.png",
		"res://art/sprites/radio_needle.png",
	])
	if needle_tex:
		needle.texture = needle_tex
		needle.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		needle.stretch_mode = TextureRect.STRETCH_KEEP
		needle.size = needle_tex.get_size()
		needle.pivot_offset = Vector2(needle_tex.get_width() * 0.5, 0)
	needle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hotspots = ArtIo.read_hotspots("radio_closeup", "")
	if hotspots.has("needle_track"):
		needle_track = ArtIo.box_to_rect(hotspots["needle_track"])
	_layout_from_art()
	_build_hit_zones()
	_refresh()
	resized.connect(_layout_from_art)


func _layout_from_art() -> void:
	if art.texture == null:
		return
	var tex_sz := art.texture.get_size()
	scale_img = art.size / tex_sz
	if scale_img.x <= 0.0:
		scale_img = Vector2.ONE
	_refresh()
	_position_hits()


func _img_to_local(r: Rect2) -> Rect2:
	return Rect2(r.position * scale_img, r.size * scale_img)


func _build_hit_zones() -> void:
	for child in hits.get_children():
		child.queue_free()
	_make_hit("needle_track", _on_tune_input)
	_make_hit("tuning_dial_window", _on_tune_input)
	_make_hit("tuning_knob", _on_tune_input)
	_make_hit("volume_knob", _on_power_input)
	_position_hits()


func _make_hit(id: String, cb: Callable) -> void:
	if not hotspots.has(id):
		return
	var c := ColorRect.new()
	c.name = id
	c.color = Color(1, 1, 1, 0)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.gui_input.connect(cb)
	c.mouse_entered.connect(func(): Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND))
	c.mouse_exited.connect(func(): Input.set_default_cursor_shape(Input.CURSOR_ARROW))
	hits.add_child(c)


func _position_hits() -> void:
	for child in hits.get_children():
		if hotspots.has(child.name):
			var r := _img_to_local(ArtIo.box_to_rect(hotspots[child.name]))
			child.position = r.position
			child.size = r.size


func open_view() -> void:
	visible = true
	GameState.closeup = "radio"
	AudioManager.set_radio_muffled(false)
	AudioManager.play_sfx("radio_click")
	EventBus.closeup_opened.emit("radio")
	await get_tree().process_frame
	_layout_from_art()
	_refresh()


func close() -> void:
	if not visible:
		return
	visible = false
	GameState.closeup = ""
	AudioManager.set_radio_muffled(true)
	EventBus.closeup_closed.emit("radio")
	closed.emit()


func _toggle_power() -> void:
	AudioManager.set_radio_power(not GameState.radio_on)
	_refresh()


func _on_power_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_toggle_power()


func _on_tune_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			dragging = mb.pressed
			if mb.pressed:
				_tune_from_global(mb.global_position)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_set_freq(GameState.radio_freq + 0.1)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_set_freq(GameState.radio_freq - 0.1)
	elif event is InputEventMouseMotion and dragging:
		_tune_from_global((event as InputEventMouseMotion).global_position)


func _tune_from_global(gp: Vector2) -> void:
	var track := _img_to_local(needle_track)
	var local_x := gp.x - hits.global_position.x - track.position.x
	var t := clampf(local_x / maxf(track.size.x, 1.0), 0.0, 1.0)
	_set_freq(lerp(FREQ_MIN, FREQ_MAX, t))


func _set_freq(freq: float) -> void:
	GameState.radio_freq = clampf(snappedf(freq, 0.1), FREQ_MIN, FREQ_MAX)
	var pair: Dictionary = BroadcastManager.station_at(GameState.radio_freq)
	BroadcastManager.set_clarity(float(pair.get("clarity", 0.0)), str(pair.get("id", "")))
	_refresh()


func tune_to(freq: float) -> void:
	_set_freq(freq)


func _refresh() -> void:
	freq_label.text = "%.1f MHz" % GameState.radio_freq
	var pair: Dictionary = BroadcastManager.station_at(GameState.radio_freq)
	var sid := str(pair.get("id", ""))
	var clarity := float(pair.get("clarity", 0.0))
	var nice := _station_name(sid)
	if GameState.radio_on and clarity >= 0.62:
		station_label.text = nice
	elif GameState.radio_on:
		station_label.text = "static"
	else:
		station_label.text = "off"
	power_btn.text = "ON" if GameState.radio_on else "OFF"
	var t := inverse_lerp(FREQ_MIN, FREQ_MAX, GameState.radio_freq)
	var track := _img_to_local(needle_track)
	var nx := track.position.x + t * track.size.x - needle.size.x * 0.5
	needle.position = Vector2(nx, track.position.y)
	needle.size.y = maxf(track.size.y, needle.size.y)


func _station_name(sid: String) -> String:
	var list: Array = GameState.stations.get("stations", [])
	for st in list:
		if str(st.get("id", "")) == sid:
			return str(st.get("name", sid))
	return sid


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed):
		close()
		get_viewport().set_input_as_handled()
