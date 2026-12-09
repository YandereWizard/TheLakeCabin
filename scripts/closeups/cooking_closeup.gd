extends Control

signal closed
signal cooked(recipe_id: String, quality: String)

const HEAT_RATES := [0.0, 0.5, 1.0, 1.75]

@onready var art: TextureRect = $Art
@onready var food_layer: Control = $FoodLayer
@onready var ghost: TextureRect = $Ghost
@onready var strip: HBoxContainer = $IngredientStrip
@onready var status_label: Label = $StatusLabel
@onready var plate_btn: Button = $PlateButton
@onready var back_btn: Button = $BackButton
@onready var skillet_heat_label: Label = $SkilletHeatLabel
@onready var pot_heat_label: Label = $PotHeatLabel
@onready var heat_skillet: HSlider = $HeatSkillet
@onready var heat_pot: HSlider = $HeatPot
@onready var zones: Control = $Zones

var skillet: Array = []
var pot: Array = []
var plate: Array = []
var dragging_id: String = ""
var dragging_from: String = ""
var last_result: Dictionary = {}
var _vis_stamp: String = ""
var hotspots: Dictionary = {}
var scale_img: Vector2 = Vector2.ONE
var zone_nodes: Dictionary = {}
var _prev_skillet_heat: int = 0
var _prev_pot_heat: int = 0


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	art.texture = ArtIo.closeup_tex("cooking_closeup")
	hotspots = ArtIo.read_hotspots("cooking_closeup", "")
	heat_skillet.min_value = 0
	heat_skillet.max_value = 3
	heat_skillet.step = 1
	heat_skillet.value = 0
	heat_pot.min_value = 0
	heat_pot.max_value = 3
	heat_pot.step = 1
	heat_pot.value = 0
	heat_skillet.value_changed.connect(_on_skillet_heat)
	heat_pot.value_changed.connect(_on_pot_heat)
	plate_btn.pressed.connect(_on_plate_pressed)
	back_btn.pressed.connect(close)
	ghost.visible = false
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_zones()
	_update_heat_labels()
	EventBus.inventory_changed.connect(_rebuild_strip)
	resized.connect(_layout_zones)


func _build_zones() -> void:
	for child in zones.get_children():
		child.queue_free()
	zone_nodes.clear()
	_add_zone("skillet", "burner_front_left", Color(1, 0.7, 0.2, 0.07))
	_add_zone("pot", "burner_front_right", Color(0.4, 0.6, 1, 0.07))
	_add_zone("plate", "cutting_board", Color(0.9, 0.9, 0.8, 0.08))
	_layout_zones()


func _add_zone(id: String, hotspot_id: String, color: Color) -> void:
	var c := ColorRect.new()
	c.name = id
	c.color = color
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_meta("hotspot", hotspot_id)
	zones.add_child(c)
	zone_nodes[id] = c
	var tag := Label.new()
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_theme_font_size_override("font_size", 14)
	tag.add_theme_color_override("font_color", Color(1, 0.95, 0.8, 0.85))
	tag.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	tag.add_theme_constant_override("outline_size", 3)
	tag.text = id.capitalize()
	c.add_child(tag)


func _layout_zones() -> void:
	if art.texture == null:
		return
	scale_img = art.size / art.texture.get_size()
	for id in zone_nodes.keys():
		var node: ColorRect = zone_nodes[id]
		var hid := str(node.get_meta("hotspot"))
		if not hotspots.has(hid):
			continue
		var r := _img_to_local(ArtIo.box_to_rect(hotspots[hid]))
		node.position = r.position
		node.size = r.size


func _img_to_local(r: Rect2) -> Rect2:
	return Rect2(r.position * scale_img, r.size * scale_img)


func open_view() -> void:
	visible = true
	GameState.closeup = "cooking"
	EventBus.closeup_opened.emit("cooking")
	status_label.text = "Front-left burner: skillet. Front-right: pot. Drag food, set heat, plate when golden."
	_rebuild_strip()
	await get_tree().process_frame
	_layout_zones()
	_vis_stamp = ""
	_refresh_food_visuals()


func close() -> void:
	if not visible:
		return
	dragging_id = ""
	ghost.visible = false
	visible = false
	GameState.closeup = ""
	_sync_cooking_audio()
	EventBus.closeup_closed.emit("cooking")
	closed.emit()


func _return_loose_ingredients() -> void:
	for rec in skillet + pot:
		InventoryManager.add(str(rec["id"]), 1)
	skillet.clear()
	pot.clear()
	plate.clear()
	_vis_stamp = ""
	_refresh_food_visuals()


func _process(delta: float) -> void:
	_cook_station(skillet, int(heat_skillet.value), delta)
	_cook_station(pot, int(heat_pot.value), delta)
	_sync_cooking_audio()
	if not visible:
		return
	if dragging_id != "":
		ghost.global_position = get_global_mouse_position() - ghost.size * 0.5
	_refresh_food_visuals()
	_update_status()


func _sync_cooking_audio() -> void:
	var sk_burn := false
	for rec in skillet:
		if _doneness(rec) == "burnt":
			sk_burn = true
	var pot_burn := false
	for rec in pot:
		if _doneness(rec) == "burnt":
			pot_burn = true
	AudioManager.set_cooking(
		int(heat_skillet.value),
		skillet.size() > 0,
		sk_burn,
		int(heat_pot.value),
		pot.size() > 0,
		pot_burn
	)


func _on_skillet_heat(v: float) -> void:
	_update_heat_labels()
	_ignite_if_needed("_prev_skillet_heat", int(v))


func _on_pot_heat(v: float) -> void:
	_update_heat_labels()
	_ignite_if_needed("_prev_pot_heat", int(v))


func _ignite_if_needed(prev_key: String, heat: int) -> void:
	var prev: int = int(get(prev_key))
	if heat == prev:
		return
	if visible:
		AudioManager.play_cook_sfx("knob_click", -6.0)
		if prev == 0 and heat > 0:
			AudioManager.play_cook_sfx("gas_whoosh", -4.0)
	set(prev_key, heat)


func _cook_station(station: Array, heat: int, delta: float) -> void:
	var rate: float = HEAT_RATES[clampi(heat, 0, 3)]
	if rate <= 0.0:
		return
	for rec in station:
		rec["progress"] = float(rec.get("progress", 0.0)) + delta * rate


func _doneness(rec: Dictionary) -> String:
	var cook_time := _cook_time(str(rec.get("id", "")))
	var r := float(rec.get("progress", 0.0)) / cook_time
	if r < 0.38:
		return "raw"
	if r < 0.82:
		return "cooking"
	if r < 1.28:
		return "cooked"
	return "burnt"


func _cook_time(item_id: String) -> float:
	return float(GameState.items.get(item_id, {}).get("cook_time", 6.0))


func _rebuild_strip() -> void:
	for child in strip.get_children():
		child.queue_free()
	for i in InventoryManager.MAX_SLOTS:
		var slot: Dictionary = InventoryManager.item_at(i)
		if slot.is_empty():
			continue
		var id := str(slot["id"])
		var item: Dictionary = GameState.items.get(id, {})
		if not bool(item.get("ingredient", false)):
			continue
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(132, 44)
		btn.text = "%s ×%d" % [item.get("name", id), int(slot["count"])]
		var tex := ArtIo.item_tex(id)
		if tex:
			btn.icon = tex
			btn.expand_icon = true
		var captured := id
		btn.button_down.connect(func(): _begin_drag(captured, "inventory"))
		strip.add_child(btn)


func _begin_drag(item_id: String, from: String) -> void:
	dragging_id = item_id
	dragging_from = from
	ghost.visible = true
	ghost.texture = ArtIo.item_tex(item_id)
	ghost.size = Vector2(72, 72)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed and dragging_id != "":
			_drop_at(get_global_mouse_position())
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			if dragging_id != "":
				dragging_id = ""
				ghost.visible = false
			else:
				close()


func _drop_at(global_pos: Vector2) -> void:
	var id := dragging_id
	dragging_id = ""
	ghost.visible = false
	if _zone_hit("skillet", global_pos):
		_add_to("skillet", id)
	elif _zone_hit("pot", global_pos):
		_add_to("pot", id)
	elif _zone_hit("plate", global_pos):
		_on_plate_pressed()


func _zone_hit(id: String, global_pos: Vector2) -> bool:
	if not zone_nodes.has(id):
		return false
	var n: ColorRect = zone_nodes[id]
	return n.get_global_rect().has_point(global_pos)


func _add_to(station_name: String, item_id: String) -> bool:
	if InventoryManager.count_of(item_id) <= 0:
		status_label.text = "You don't have that."
		return false
	InventoryManager.remove(item_id, 1)
	var rec := {"id": item_id, "progress": 0.0}
	if station_name == "skillet":
		skillet.append(rec)
	else:
		pot.append(rec)
	AudioManager.play_ingredient_drop(item_id)
	_vis_stamp = ""
	_rebuild_strip()
	_sync_cooking_audio()
	return true


func _on_plate_pressed() -> void:
	var used: Array = []
	var station := "skillet"
	if skillet.size() > 0:
		used = skillet
		station = "skillet"
	elif pot.size() > 0:
		used = pot
		station = "pot"
	else:
		status_label.text = "Nothing on the heat."
		return
	var ids: Array = []
	var qualities: Array = []
	for rec in used:
		ids.append(str(rec["id"]))
		qualities.append(_doneness(rec))
	ids.sort()
	var match_id := _match_recipe(ids, station)
	var quality := "cooked"
	if "burnt" in qualities:
		quality = "burnt"
	elif "raw" in qualities or "cooking" in qualities:
		status_label.text = "Not yet. Watch the color — golden, not pale."
		return
	if match_id == "coffee" and quality == "burnt":
		quality = "bitter"
	if match_id == "":
		status_label.text = "That isn't a meal. Into the scrap bowl."
		if station == "skillet":
			skillet.clear()
		else:
			pot.clear()
		ResourceManager.adjust_morale(-3)
		_vis_stamp = ""
		_refresh_food_visuals()
		_rebuild_strip()
		return
	var recipe: Dictionary = GameState.recipes.get(match_id, {})
	ResourceManager.apply_meal(recipe, quality)
	TimeManager.consume_slot()
	if station == "skillet":
		skillet.clear()
	else:
		pot.clear()
	plate = used.duplicate(true)
	last_result = {"id": match_id, "quality": quality}
	AudioManager.play_cook_sfx("plate_clink", -3.0)
	var qlabel := "good"
	if quality == "burnt":
		qlabel = "burnt"
	elif quality == "bitter":
		qlabel = "bitter"
	status_label.text = "%s — %s. %s" % [recipe.get("name", match_id), qlabel, recipe.get("smell", "")]
	EventBus.meal_finished.emit(match_id, quality)
	cooked.emit(match_id, quality)
	_vis_stamp = ""
	_rebuild_strip()
	_refresh_food_visuals()


func _match_recipe(sorted_ids: Array, station: String) -> String:
	for rid in GameState.recipes.keys():
		var rec: Dictionary = GameState.recipes[rid]
		if str(rec.get("station", "")) != station:
			continue
		var need: Array = rec.get("ingredients", []).duplicate()
		need.sort()
		if need == sorted_ids:
			return str(rid)
	return ""


func _refresh_food_visuals() -> void:
	var stamp := "%s|%s|%s" % [str(skillet), str(pot), str(plate)]
	for rec in skillet + pot + plate:
		stamp += _doneness(rec)
	if stamp == _vis_stamp:
		return
	while food_layer.get_child_count() > 0:
		food_layer.get_child(0).free()
	_vis_stamp = stamp
	_spawn_group(skillet, "skillet")
	_spawn_group(pot, "pot")
	_spawn_group(plate, "plate")


func _spawn_group(group: Array, zone_id: String) -> void:
	if not zone_nodes.has(zone_id):
		return
	var zone: ColorRect = zone_nodes[zone_id]
	if zone_id == "skillet" and group.size() > 0:
		_stamp_tool("skillet", zone)
	if zone_id == "pot" and group.size() > 0:
		_stamp_tool("pot", zone)
	var i := 0
	for rec in group:
		var spr := TextureRect.new()
		spr.texture = ArtIo.item_tex(str(rec["id"]))
		spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		spr.size = Vector2(72, 72)
		spr.modulate = _color_for(rec)
		spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		food_layer.add_child(spr)
		spr.global_position = zone.global_position + Vector2(zone.size.x * 0.5 - 36 + i * 18, zone.size.y * 0.5 - 36)
		i += 1


func _stamp_tool(kind: String, zone: ColorRect) -> void:
	var spr := TextureRect.new()
	spr.texture = ArtIo.item_tex(kind)
	spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	spr.size = zone.size * 0.85
	spr.modulate = Color(1, 1, 1, 0.92)
	spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	food_layer.add_child(spr)
	spr.global_position = zone.global_position + zone.size * 0.075


func _color_for(rec: Dictionary) -> Color:
	var item: Dictionary = GameState.items.get(str(rec.get("id", "")), {})
	var colors: Dictionary = item.get("colors", {})
	var d := _doneness(rec)
	var raw_c := Color.html(str(colors.get("raw", "#ffffff")))
	var cooked_c := Color.html(str(colors.get("cooked", "#e0c070")))
	var burnt_c := Color.html(str(colors.get("burnt", "#2a1a10")))
	match d:
		"raw":
			return raw_c
		"cooking":
			return raw_c.lerp(cooked_c, 0.5)
		"cooked":
			return cooked_c
		_:
			return burnt_c


func _update_heat_labels() -> void:
	skillet_heat_label.text = "Skillet: " + _heat_word(int(heat_skillet.value))
	pot_heat_label.text = "Pot: " + _heat_word(int(heat_pot.value))


func _heat_word(h: int) -> String:
	match h:
		0:
			return "off"
		1:
			return "low"
		2:
			return "medium"
		3:
			return "high"
		_:
			return "?"


func _update_status() -> void:
	if last_result.has("id") and skillet.is_empty() and pot.is_empty():
		return
	var bits: PackedStringArray = PackedStringArray()
	for rec in skillet:
		bits.append("%s %s" % [_item_name(str(rec["id"])), _doneness(rec)])
	for rec in pot:
		bits.append("%s %s" % [_item_name(str(rec["id"])), _doneness(rec)])
	if bits.size() > 0:
		status_label.text = " · ".join(bits)


func _item_name(id: String) -> String:
	return str(GameState.items.get(id, {}).get("name", id))


func smoke_cook(recipe_id: String) -> Dictionary:
	var recipe: Dictionary = GameState.recipes.get(recipe_id, {})
	if recipe.is_empty():
		return {}
	var station := str(recipe.get("station", "skillet"))
	for ing in recipe.get("ingredients", []):
		_add_to(station, str(ing))
	if station == "skillet":
		heat_skillet.value = 2
	else:
		heat_pot.value = 2
	return recipe


func force_finish_current() -> Dictionary:
	for rec in skillet:
		rec["progress"] = _cook_time(str(rec["id"])) * 1.05
	for rec in pot:
		rec["progress"] = _cook_time(str(rec["id"])) * 1.05
	_vis_stamp = ""
	_on_plate_pressed()
	return last_result
