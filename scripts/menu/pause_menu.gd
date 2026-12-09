extends Control

signal resume_requested
signal quit_to_menu

@onready var panel: VBoxContainer = $Center/Panel/VBox
@onready var status: Label = $Center/Panel/VBox/Status
@onready var settings_panel: VBoxContainer = $Center/Panel/VBox/SettingsPanel

var _settings_open: bool = false


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	_clear_vbox_buttons()
	_add_btn("Resume", _resume)
	_add_btn("Save", _save)
	_add_btn("Load", _load)
	_add_btn("Settings", _toggle_settings)
	_add_btn("Main Menu", _menu)
	_add_btn("Quit", _quit)
	if settings_panel:
		settings_panel.visible = false
		panel.move_child(settings_panel, panel.get_child_count() - 1)
	EventBus.game_saved.connect(func(): status.text = "Saved to the cabin ledger.")


func _clear_vbox_buttons() -> void:
	for child in panel.get_children():
		if child is Button:
			child.queue_free()


func _add_btn(caption: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(240, 36)
	b.pressed.connect(cb)
	panel.add_child(b)


func open_menu() -> void:
	visible = true
	status.text = "The lake can wait."
	_settings_open = false
	if settings_panel:
		settings_panel.visible = false
		settings_panel.refresh()
	get_tree().paused = true


func _toggle_settings() -> void:
	_settings_open = not _settings_open
	if settings_panel:
		settings_panel.visible = _settings_open
		if _settings_open:
			settings_panel.refresh()
	status.text = "Volume is remembered on this machine." if _settings_open else "The lake can wait."


func _resume() -> void:
	visible = false
	get_tree().paused = false
	resume_requested.emit()


func _save() -> void:
	if SaveManager.save_game():
		status.text = "Saved."
	else:
		status.text = "Could not save."


func _load() -> void:
	if SaveManager.load_game():
		get_tree().paused = false
		visible = false
		get_tree().reload_current_scene()
	else:
		status.text = "No save yet."


func _menu() -> void:
	get_tree().paused = false
	quit_to_menu.emit()
	get_tree().change_scene_to_file("res://scenes/main_menu/MainMenu.tscn")


func _quit() -> void:
	get_tree().quit()
