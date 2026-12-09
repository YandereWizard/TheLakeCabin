extends Control

@onready var time_label: Label = $TopBar/TimeLabel
@onready var weather_label: Label = $TopBar/WeatherLabel
@onready var hunger_bar: ProgressBar = $Meters/Hunger
@onready var warmth_bar: ProgressBar = $Meters/Warmth
@onready var morale_bar: ProgressBar = $Meters/Morale
@onready var examine_label: Label = $ExamineLabel
@onready var hint_label: Label = $HintLabel

var examine_timer: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	EventBus.time_changed.connect(_on_time)
	EventBus.resources_changed.connect(_on_res)
	EventBus.examine_requested.connect(show_examine)
	_on_time(TimeManager.day, TimeManager.slot)
	_on_res()
	hint_label.text = "Move the mouse to the edges to look. Click highlighted things. Esc pauses."


func _process(delta: float) -> void:
	if examine_timer > 0.0:
		examine_timer -= delta
		if examine_timer <= 0.0:
			examine_label.text = ""


func _on_time(_day: int, _slot: int) -> void:
	time_label.text = "Day %d  ·  %s" % [TimeManager.day, TimeManager.slot_label()]
	weather_label.text = GameState.weather.capitalize()


func _on_res() -> void:
	hunger_bar.value = ResourceManager.hunger
	warmth_bar.value = ResourceManager.warmth
	morale_bar.value = ResourceManager.morale


func show_examine(text: String) -> void:
	examine_label.text = text
	examine_timer = 5.5
