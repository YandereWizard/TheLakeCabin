extends Control

@onready var continue_btn: Button = $Center/VBox/Continue
@onready var new_btn: Button = $Center/VBox/NewGame
@onready var settings_btn: Button = $Center/VBox/Settings
@onready var settings_panel: VBoxContainer = $Center/VBox/SettingsPanel
@onready var quit_btn: Button = $Center/VBox/Quit
@onready var subtitle: Label = $Center/VBox/Subtitle


func _ready() -> void:
	continue_btn.disabled = not SaveManager.has_save()
	continue_btn.pressed.connect(_on_continue)
	new_btn.pressed.connect(_on_new)
	settings_btn.pressed.connect(_toggle_settings)
	quit_btn.pressed.connect(func(): get_tree().quit())
	AudioManager.set_radio_muffled(true)
	AudioManager.set_cooking(0, false, false, 0, false, false)
	if GameState.radio_on:
		BroadcastManager.sync_from_radio()
	subtitle.text = "Black Spruce Lake, Minnesota. The radio still works."
	if settings_panel:
		settings_panel.visible = false
		settings_panel.refresh()


func _toggle_settings() -> void:
	if settings_panel == null:
		return
	settings_panel.visible = not settings_panel.visible
	if settings_panel.visible:
		settings_panel.refresh()


func _on_continue() -> void:
	if SaveManager.load_game():
		get_tree().change_scene_to_file("res://scenes/game/Game.tscn")


func _on_new() -> void:
	GameState.new_game()
	get_tree().change_scene_to_file("res://scenes/game/Game.tscn")
