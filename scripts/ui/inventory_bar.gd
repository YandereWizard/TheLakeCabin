extends Control

@onready var row: HBoxContainer = $Row

var slot_buttons: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in InventoryManager.MAX_SLOTS:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(100, 76)
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.expand_icon = true
		var captured := i
		btn.pressed.connect(func(): _on_slot(captured))
		row.add_child(btn)
		slot_buttons.append(btn)
	EventBus.inventory_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	for i in slot_buttons.size():
		var btn: Button = slot_buttons[i]
		var slot: Dictionary = InventoryManager.item_at(i)
		if slot.is_empty():
			btn.text = "—"
			btn.icon = null
			btn.disabled = true
		else:
			var id := str(slot["id"])
			var item: Dictionary = GameState.items.get(id, {})
			btn.text = "×%d" % int(slot["count"])
			btn.icon = ArtIo.item_tex(id)
			btn.tooltip_text = str(item.get("name", id))
			btn.disabled = false


func _on_slot(index: int) -> void:
	var slot: Dictionary = InventoryManager.item_at(index)
	if slot.is_empty():
		return
	var id := str(slot["id"])
	var item: Dictionary = GameState.items.get(id, {})
	EventBus.examine_requested.emit(str(item.get("examine", "A useful thing.")))
