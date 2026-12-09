extends Control

@onready var speaker_label: Label = $Panel/VBox/Speaker
@onready var line_label: Label = $Panel/VBox/Line
@onready var panel: PanelContainer = $Panel


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	EventBus.broadcast_line.connect(_on_line)
	_on_line("", "", "", "")


func _on_line(text: String, speaker_id: String, _broadcast_id: String, _line_id: String) -> void:
	if text.strip_edges() == "":
		panel.visible = false
		return
	panel.visible = true
	var sp: Dictionary = GameState.speakers.get(speaker_id, {})
	var name := str(sp.get("name", speaker_id.capitalize()))
	if speaker_id == "" or text.begins_with("["):
		speaker_label.text = "RADIO"
	else:
		speaker_label.text = name
	line_label.text = text
