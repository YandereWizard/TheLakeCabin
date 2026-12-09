extends Area2D

signal pressed(id: String)
signal hovered(id: String, on: bool)

var hotspot_id: String = ""
var label_text: String = ""
var hover: bool = false
var _overlay: Polygon2D
var _caption: Label


func setup(id: String, rect: Rect2, caption: String) -> void:
	hotspot_id = id
	label_text = caption
	position = rect.position + rect.size * 0.5
	input_pickable = true
	collision_layer = 1
	collision_mask = 0
	monitorable = false
	monitoring = true
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var cs := CollisionShape2D.new()
	cs.shape = shape
	add_child(cs)
	var hw := rect.size.x * 0.5
	var hh := rect.size.y * 0.5
	_overlay = Polygon2D.new()
	_overlay.polygon = PackedVector2Array([
		Vector2(-hw, -hh), Vector2(hw, -hh), Vector2(hw, hh), Vector2(-hw, hh)
	])
	_overlay.color = Color(1, 0.86, 0.45, 0.0)
	_overlay.z_index = 2
	add_child(_overlay)
	_caption = Label.new()
	_caption.text = caption
	_caption.visible = false
	_caption.position = Vector2(-hw + 6, -hh + 4)
	_caption.add_theme_font_size_override("font_size", 14)
	_caption.add_theme_color_override("font_color", Color(1, 0.95, 0.82, 0.95))
	_caption.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03, 0.9))
	_caption.add_theme_constant_override("outline_size", 4)
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caption)
	mouse_entered.connect(_on_enter)
	mouse_exited.connect(_on_exit)
	input_event.connect(_on_input_event)


func _on_enter() -> void:
	hover = true
	_overlay.color = Color(1, 0.86, 0.45, 0.14)
	_caption.visible = true
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	hovered.emit(hotspot_id, true)
	AudioManager.play_sfx("ui_hover")


func _on_exit() -> void:
	hover = false
	_overlay.color = Color(1, 0.86, 0.45, 0.0)
	_caption.visible = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	hovered.emit(hotspot_id, false)


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			pressed.emit(hotspot_id)
