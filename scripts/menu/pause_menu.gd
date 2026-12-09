extends Control

signal resume_requested
signal quit_to_menu

@onready var panel: VBoxContainer = $Center/Panel/VBox
@onready var status: Label = $Center/Panel/VBox/Status


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	_clear_vbox_buttons()
	_add_btn("Resume", _resume)
	_add_btn("Save", _save)
	_add_btn("Load", _load)
	_add_btn("Main Menu", _menu)
	_add_btn("Quit", _quit)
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
	get_tree().paused = true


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
