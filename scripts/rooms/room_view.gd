extends Node2D

signal hotspot_activated(id: String)

const HotspotScript := preload("res://scripts/rooms/hotspot.gd")

@onready var pan: Node2D = $PanController
@onready var background: Sprite2D = $PanController/Background
@onready var hotspot_root: Node2D = $PanController/HotspotRoot
@onready var fx_root: Node2D = $PanController/FxRoot

var room_id: String = ""
var room_data: Dictionary = {}
var input_enabled: bool = true
var display_scale: float = 1.0
var stove_glow: Polygon2D = null
var glow_time: float = 0.0


func setup(p_room_id: String) -> void:
	room_id = p_room_id
	room_data = GameState.rooms.get(p_room_id, {})
	var art_id := str(room_data.get("art_id", p_room_id))
	var pass_name := GameState.lighting_pass()
	var tex := ArtIo.room_tex(art_id, pass_name)
	background.centered = false
	background.texture = tex
	background.position = Vector2.ZERO
	background.modulate = Color.WHITE
	var view_h := get_viewport_rect().size.y
	var tex_h := 1152.0
	var tex_w := 2781.0
	if tex:
		tex_w = float(tex.get_width())
		tex_h = float(tex.get_height())
	display_scale = view_h / tex_h
	background.scale = Vector2(display_scale, display_scale)
	pan.setup(tex_w * display_scale)
	var saved: float = float(GameState.pan_offsets.get(p_room_id, 0.0))
	pan.set_offset(saved)
	pan.enabled = true
	_rebuild_hotspots(art_id, pass_name)
	_rebuild_fx(pass_name)


func _rebuild_hotspots(art_id: String, pass_name: String) -> void:
	for child in hotspot_root.get_children():
		child.free()
	var table: Dictionary = ArtIo.read_hotspots(art_id, pass_name)
	var actions: Dictionary = room_data.get("actions", {})
	var entries: Array = []
	for key in table.keys():
		var rect := ArtIo.box_to_rect(table[key])
		if rect.size.x <= 0.0:
			continue
		entries.append({"id": str(key), "rect": rect, "area": rect.size.x * rect.size.y})
	entries.sort_custom(func(a, b): return a["area"] > b["area"])
	for entry in entries:
		var rect: Rect2 = entry["rect"]
		rect.position *= display_scale
		rect.size *= display_scale
		var hs := HotspotScript.new()
		hotspot_root.add_child(hs)
		var id := str(entry["id"])
		var caption := str(actions.get(id, {}).get("label", id.capitalize().replace("_", " ")))
		hs.setup(id, rect, caption)
		hs.z_index = int(clampf(4000.0 / maxf(entry["area"], 1.0), 1.0, 20.0))
		hs.pressed.connect(_on_hotspot_pressed)
		hs.hovered.connect(_on_hotspot_hovered)


func _rebuild_fx(pass_name: String) -> void:
	for child in fx_root.get_children():
		child.free()
	stove_glow = null
	if room_id != "kitchen" or pass_name != "night":
		return
	var table: Dictionary = ArtIo.read_hotspots("kitchen", "night")
	var rect := ArtIo.box_to_rect(table.get("range_stove", []))
	if rect.size == Vector2.ZERO:
		return
	rect.position *= display_scale
	rect.size *= display_scale
	stove_glow = Polygon2D.new()
	var hw := rect.size.x * 0.55
	var hh := rect.size.y * 0.4
	stove_glow.polygon = PackedVector2Array([
		Vector2(0, -hh), Vector2(hw * 0.7, -hh * 0.3), Vector2(hw, hh * 0.4),
		Vector2(0, hh), Vector2(-hw, hh * 0.4), Vector2(-hw * 0.7, -hh * 0.3)
	])
	stove_glow.position = rect.position + Vector2(rect.size.x * 0.42, rect.size.y * 0.22)
	stove_glow.color = Color(1.0, 0.55, 0.18, 0.16)
	stove_glow.z_index = 8
	fx_root.add_child(stove_glow)


func _process(delta: float) -> void:
	if stove_glow == null:
		return
	glow_time += delta
	var pulse := 0.12 + 0.08 * (0.5 + 0.5 * sin(glow_time * 2.2))
	stove_glow.color.a = pulse
	stove_glow.rotation = sin(glow_time * 0.7) * 0.04


func _on_hotspot_pressed(id: String) -> void:
	if not input_enabled or GameState.closeup != "":
		return
	hotspot_activated.emit(id)


func _on_hotspot_hovered(id: String, on: bool) -> void:
	if on:
		var actions: Dictionary = room_data.get("actions", {})
		var caption := str(actions.get(id, {}).get("label", id.capitalize().replace("_", " ")))
		EventBus.examine_requested.emit(caption)
	EventBus.hotspot_hovered.emit(id, on)


func activate_hotspot(id: String) -> void:
	hotspot_activated.emit(id)


func nudge_pan(pixels: float) -> void:
	pan.nudge(pixels)
