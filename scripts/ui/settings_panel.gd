extends VBoxContainer

const LABELS := {
	"Master": "Master",
	"Music": "Music",
	"Ambience": "Ambience",
	"SFX": "SFX",
	"Radio": "Radio",
	"Voice": "Voice",
}

var _sliders: Dictionary = {}
var _busy: bool = false


func _ready() -> void:
	add_theme_constant_override("separation", 6)
	var title := Label.new()
	title.text = "Volume"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	add_child(title)
	for bus in AudioManager.SLIDER_BUSES:
		_add_row(bus)
	refresh()


func _add_row(bus: String) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(280, 28)
	var lab := Label.new()
	lab.text = str(LABELS.get(bus, bus))
	lab.custom_minimum_size = Vector2(90, 0)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(v: float): _on_changed(bus, v))
	row.add_child(lab)
	row.add_child(slider)
	add_child(row)
	_sliders[bus] = slider


func _on_changed(bus: String, value: float) -> void:
	if _busy:
		return
	AudioManager.set_bus_linear(bus, value)


func refresh() -> void:
	_busy = true
	for bus in _sliders.keys():
		var sl: HSlider = _sliders[bus]
		sl.value = float(AudioManager.volumes.get(bus, 1.0))
	_busy = false
