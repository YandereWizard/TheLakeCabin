extends Node2D

var panorama_width: float = 1738.0
var edge_px: float = 150.0
var edge_speed: float = 380.0
var smooth: float = 7.0
var target_x: float = 0.0
var enabled: bool = true


func setup(width: float) -> void:
	panorama_width = width
	target_x = clampf(position.x, -overflow(), 0.0)
	position.x = target_x


func view_width() -> float:
	return get_viewport_rect().size.x


func overflow() -> float:
	return maxf(panorama_width - view_width(), 0.0)


func set_offset(x: float) -> void:
	target_x = clampf(x, -overflow(), 0.0)
	position.x = target_x
	if GameState and GameState.current_room != "":
		GameState.pan_offsets[GameState.current_room] = position.x


func nudge(pixels: float) -> void:
	set_offset(target_x - pixels)


func normalized() -> float:
	if overflow() <= 0.0:
		return 0.0
	return clampf(-position.x / overflow(), 0.0, 1.0)


func _process(delta: float) -> void:
	if not enabled:
		return
	if GameState.closeup != "":
		return
	var mouse := get_viewport().get_mouse_position()
	var vw := view_width()
	var vx := 0.0
	if mouse.x < edge_px:
		vx = edge_speed * (1.0 - mouse.x / edge_px)
	elif mouse.x > vw - edge_px:
		var t := (mouse.x - (vw - edge_px)) / edge_px
		vx = -edge_speed * t
	target_x += vx * delta
	target_x = clampf(target_x, -overflow(), 0.0)
	position.x = lerp(position.x, target_x, 1.0 - exp(-smooth * delta))
	if GameState.current_room != "":
		GameState.pan_offsets[GameState.current_room] = position.x
