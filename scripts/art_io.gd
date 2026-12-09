class_name ArtIo
extends Object

const EXTS := ["webp", "png"]


static func load_tex(candidates: Array) -> Texture2D:
	for path in candidates:
		if ResourceLoader.exists(str(path)):
			return load(str(path)) as Texture2D
	return null


static func room_tex(art_id: String, pass_name: String) -> Texture2D:
	var ordered: Array = [pass_name]
	if pass_name == "late":
		ordered.append("night")
	ordered.append("day")
	for p in ordered:
		var tex := load_tex([
			"res://art/rooms/%s_%s.webp" % [art_id, p],
			"res://art/rooms/%s_%s.png" % [art_id, p],
		])
		if tex:
			return tex
	return null


static func closeup_tex(id: String) -> Texture2D:
	return load_tex([
		"res://art/closeups/%s.webp" % id,
		"res://art/closeups/%s.png" % id,
	])


static func item_tex(item_id: String) -> Texture2D:
	var item: Dictionary = GameState.items.get(item_id, {})
	var icon := str(item.get("icon", ""))
	if icon != "" and ResourceLoader.exists(icon):
		return load(icon) as Texture2D
	return load_tex([
		"res://art/items/%s.png" % item_id,
		"res://art/sprites/%s.png" % item_id,
	])


static func hotspot_path(art_id: String, pass_name: String) -> String:
	var candidates: Array = []
	if pass_name != "":
		candidates.append("res://art/hotspots/%s_%s.json" % [art_id, pass_name])
	candidates.append("res://art/hotspots/%s.json" % art_id)
	candidates.append("res://art/hotspots/%s_day.json" % art_id)
	for p in candidates:
		if FileAccess.file_exists(p):
			return p
	return str(candidates[0])


static func read_hotspots(art_id: String, pass_name: String) -> Dictionary:
	var data: Variant = JsonIo.read(hotspot_path(art_id, pass_name))
	if data is Dictionary:
		return data
	return {}


static func box_to_rect(box: Array) -> Rect2:
	if box.size() < 4:
		return Rect2()
	return Rect2(float(box[0]), float(box[1]), float(box[2]), float(box[3]))
