extends Node

const SETTINGS_PATH := "user://settings.json"
const SLIDER_BUSES := ["Master", "Music", "Ambience", "SFX", "Radio", "Voice"]
const DEFAULT_VOLUMES := {
	"Master": 1.0,
	"Music": 0.7,
	"Ambience": 0.85,
	"SFX": 1.0,
	"Radio": 0.9,
	"Voice": 1.0,
}
const COOK_LOOPS := {
	"sizzle": "res://audio/sfx/cooking/sizzle.ogg",
	"sizzle_burn": "res://audio/sfx/cooking/sizzle_burn.ogg",
	"crackle_pops": "res://audio/sfx/cooking/crackle_pops.ogg",
	"smoke_hiss": "res://audio/sfx/cooking/smoke_hiss.ogg",
	"pot_simmer": "res://audio/sfx/cooking/pot_simmer.ogg",
	"pot_boil": "res://audio/sfx/cooking/pot_boil.ogg",
}

var static_player: AudioStreamPlayer
var voice_player: AudioStreamPlayer
var sfx_pool: Array = []
var sfx_i: int = 0
var cook_players: Dictionary = {}
var muffled: bool = true
var static_level: float = 1.0
var volumes: Dictionary = DEFAULT_VOLUMES.duplicate()
var cooking_mix: float = 0.0
var cooking_proximity: float = 0.0
var _alive: bool = true
var _want_duck: bool = false
var _duck: float = 0.0
var _pop_timer: float = 1.6
var _cook: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	load_settings()
	static_player = _make_player("StaticPlayer", "Radio")
	voice_player = _make_player("VoicePlayer", "Voice")
	for i in 4:
		sfx_pool.append(_make_player("SfxPlayer%d" % i, "SFX"))
	for id in COOK_LOOPS.keys():
		var p := _make_player("Cook_%s" % id, "SFX")
		_load_loop(COOK_LOOPS[id], p)
		p.volume_db = -80.0
		cook_players[id] = p
	_apply_radio_bus()
	_load_loop("res://audio/sfx/static_loop.wav", static_player)
	static_player.volume_db = linear_to_db(0.25)
	if not static_player.playing:
		static_player.play()
	EventBus.broadcast_line.connect(_on_broadcast_line)
	apply_bus_volumes()


func _process(delta: float) -> void:
	if not _alive:
		return
	var want := 1.0 if _want_duck else 0.0
	_duck = move_toward(_duck, want, delta / 0.28)
	apply_bus_volumes()
	_mix_cooking(delta)


func _make_player(node_name: String, bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = node_name
	p.bus = bus
	add_child(p)
	return p


func _load_loop(path: String, player: AudioStreamPlayer) -> void:
	if not ResourceLoader.exists(path):
		return
	var stream: Resource = load(path)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	player.stream = stream
	if not player.finished.is_connected(_restart_if_playing):
		player.finished.connect(_restart_if_playing.bind(player))


func _restart_if_playing(player: AudioStreamPlayer) -> void:
	if not _alive or not is_instance_valid(player):
		return
	if player.volume_db > -70.0:
		player.play()


func set_radio_muffled(on: bool) -> void:
	if not _alive:
		return
	muffled = on
	_apply_radio_bus()


func _apply_radio_bus() -> void:
	if static_player == null or voice_player == null:
		return
	static_player.bus = "RadioMuffled" if muffled else "Radio"
	voice_player.bus = "VoiceMuffled" if muffled else "Voice"


func set_static_level(level: float) -> void:
	if not _alive or static_player == null:
		return
	static_level = clampf(level, 0.0, 1.0)
	var live := 0.04 + static_level * 0.55
	if not GameState.radio_on:
		live = 0.0
	static_player.volume_db = linear_to_db(maxf(live, 0.0001))
	if GameState.radio_on and not static_player.playing:
		static_player.play()
	if not GameState.radio_on:
		static_player.stop()
		voice_player.stop()


func set_radio_power(on: bool) -> void:
	GameState.radio_on = on
	play_sfx("radio_click")
	if on:
		set_static_level(static_level)
		BroadcastManager.sync_from_radio()
	else:
		set_static_level(1.0)
		voice_player.stop()
		EventBus.broadcast_line.emit("", "", "", "")


func play_broadcast_line(broadcast_id: String, line_id: String, speaker: String, duration: float) -> void:
	if not _alive or voice_player == null or not GameState.radio_on:
		return
	voice_player.stop()
	var path_ogg := "res://audio/broadcasts/%s/%s.ogg" % [broadcast_id, line_id]
	var path_wav := "res://audio/broadcasts/%s/%s.wav" % [broadcast_id, line_id]
	var speaker_wav := "res://audio/sfx/voice_%s.wav" % speaker
	var stream: Resource = null
	if ResourceLoader.exists(path_ogg):
		stream = load(path_ogg)
	elif ResourceLoader.exists(path_wav):
		stream = load(path_wav)
	elif ResourceLoader.exists(speaker_wav):
		stream = load(speaker_wav)
	if stream:
		voice_player.stream = stream
		var vol := 0.18 + (1.0 - static_level) * 0.7
		voice_player.volume_db = linear_to_db(maxf(vol, 0.05))
		voice_player.play()
	duration = duration


func _on_broadcast_line(text: String, _speaker: String, _bid: String, _lid: String) -> void:
	_want_duck = text.strip_edges() != ""


func play_sfx(id: String) -> void:
	if not _alive or sfx_pool.is_empty():
		return
	var path := _sfx_path(id)
	if path == "":
		return
	var p: AudioStreamPlayer = sfx_pool[sfx_i]
	sfx_i = (sfx_i + 1) % sfx_pool.size()
	p.stream = load(path)
	p.bus = "SFX"
	p.volume_db = -6.0
	p.pitch_scale = 1.0
	p.play()


func play_cook_sfx(id: String, vol_db: float = -4.0) -> void:
	if not _alive or sfx_pool.is_empty():
		return
	var path := "res://audio/sfx/cooking/%s.ogg" % id
	if not ResourceLoader.exists(path):
		play_sfx(id)
		return
	var p: AudioStreamPlayer = sfx_pool[sfx_i]
	sfx_i = (sfx_i + 1) % sfx_pool.size()
	p.stream = load(path)
	p.bus = "SFX"
	var prox := maxf(cooking_proximity, 0.55) if GameState.closeup == "cooking" else maxf(cooking_proximity, 0.2)
	p.volume_db = vol_db + linear_to_db(maxf(prox, 0.05))
	p.pitch_scale = _rng.randf_range(0.96, 1.04)
	p.play()


func play_ingredient_drop(item_id: String) -> void:
	match item_id:
		"eggs", "egg":
			play_cook_sfx("drop_egg", -2.0)
		"bacon":
			play_cook_sfx("drop_bacon", -3.0)
		_:
			play_cook_sfx("drop_plop", -5.0)


func set_sizzle(on: bool, heat: int = 1) -> void:
	# Legacy wrapper — cooking_closeup now uses set_cooking().
	if on:
		set_cooking(heat, heat > 0, false, 0, false, false)
	else:
		set_cooking(0, false, false, 0, false, false)


func set_cooking(skillet_heat: int, skillet_food: bool, skillet_burnt: bool, pot_heat: int, pot_food: bool, pot_burnt: bool) -> void:
	_cook = {
		"skillet_heat": skillet_heat,
		"skillet_food": skillet_food,
		"skillet_burnt": skillet_burnt,
		"pot_heat": pot_heat,
		"pot_food": pot_food,
		"pot_burnt": pot_burnt,
	}


func compute_cooking_proximity() -> float:
	if GameState == null or not GameState.started:
		return 0.0
	if GameState.closeup == "cooking":
		return 1.0
	if GameState.current_room == "kitchen":
		var pan_t := 0.5
		var amb := _ambience_node()
		if amb:
			var sx_gain := float(amb.call("hotspot_gain_db", "kitchen", "range_stove", 0.0, -6.0, -10.0))
			pan_t = clampf(db_to_linear(sx_gain), 0.35, 1.0)
		return 0.28 + 0.14 * pan_t
	if GameState.current_room == "living_room":
		return 0.055
	return 0.02


func _mix_cooking(delta: float) -> void:
	cooking_proximity = compute_cooking_proximity()
	var prox := cooking_proximity
	var sk_h := int(_cook.get("skillet_heat", 0))
	var sk_food := bool(_cook.get("skillet_food", false))
	var sk_burn := bool(_cook.get("skillet_burnt", false))
	var pot_h := int(_cook.get("pot_heat", 0))
	var pot_food := bool(_cook.get("pot_food", false))
	var pot_burn := bool(_cook.get("pot_burnt", false))
	var sizzle := 0.0
	var burn := 0.0
	var pops := 0.0
	var hiss := 0.0
	if sk_food and sk_h > 0:
		if sk_burn:
			sizzle = (0.07 + sk_h * 0.04) * prox
			burn = (0.2 + sk_h * 0.12) * prox
			hiss = (0.16 + sk_h * 0.1) * prox
			if sk_h >= 3:
				pops = 0.18 * prox
		else:
			sizzle = (0.16 + sk_h * 0.18) * prox
			if sk_h >= 3:
				pops = 0.28 * prox
				sizzle += 0.06 * prox
	var simmer := 0.0
	var boil := 0.0
	if pot_food and pot_h > 0:
		match pot_h:
			1:
				simmer = 0.32 * prox
			2:
				simmer = 0.18 * prox
				boil = 0.34 * prox
			_:
				simmer = 0.06 * prox
				boil = 0.58 * prox
		if pot_burn:
			boil += 0.12 * prox
			hiss = maxf(hiss, 0.12 * prox)
	_set_cook_layer("sizzle", sizzle)
	_set_cook_layer("sizzle_burn", burn)
	_set_cook_layer("crackle_pops", pops)
	_set_cook_layer("smoke_hiss", hiss)
	_set_cook_layer("pot_simmer", simmer)
	_set_cook_layer("pot_boil", boil)
	cooking_mix = sizzle + burn + pops + hiss + simmer + boil
	if sk_food and sk_h >= 3 and prox > 0.15:
		_pop_timer -= delta
		if _pop_timer <= 0.0:
			_pop_timer = _rng.randf_range(0.7, 2.2)
			play_cook_sfx("pop_%d" % _rng.randi_range(1, 2), -10.0)
	else:
		_pop_timer = 1.2


func _set_cook_layer(id: String, lin: float) -> void:
	if not cook_players.has(id):
		return
	var p: AudioStreamPlayer = cook_players[id]
	if lin <= 0.001:
		p.volume_db = -80.0
		if p.playing:
			p.stop()
		return
	p.volume_db = linear_to_db(minf(lin, 1.0))
	if id == "sizzle":
		var heat := int(_cook.get("skillet_heat", 1))
		p.pitch_scale = 0.88 + heat * 0.08
	if not p.playing:
		p.play()


func load_settings() -> void:
	volumes = DEFAULT_VOLUMES.duplicate()
	if not FileAccess.file_exists(SETTINGS_PATH):
		apply_bus_volumes()
		return
	var data: Variant = JsonIo.read(SETTINGS_PATH)
	if data is Dictionary:
		var buses: Dictionary = data.get("buses", data)
		for bus in SLIDER_BUSES:
			if buses.has(bus) or buses.has(bus.to_lower()):
				var key: String = bus if buses.has(bus) else bus.to_lower()
				volumes[bus] = clampf(float(buses[key]), 0.0, 1.0)
	apply_bus_volumes()


func save_settings() -> bool:
	var payload := {"version": 1, "buses": volumes.duplicate()}
	return JsonIo.write_user(SETTINGS_PATH, payload)


func set_bus_linear(bus: String, value: float) -> void:
	if bus not in SLIDER_BUSES:
		return
	volumes[bus] = clampf(value, 0.0, 1.0)
	apply_bus_volumes()
	save_settings()


func apply_bus_volumes() -> void:
	for bus in SLIDER_BUSES:
		var idx := AudioServer.get_bus_index(bus)
		if idx < 0:
			continue
		var lin := float(volumes.get(bus, 1.0))
		var db := -80.0 if lin <= 0.001 else linear_to_db(lin)
		if bus == "Ambience":
			db -= _duck * 2.4
		AudioServer.set_bus_volume_db(idx, db)


func _sfx_path(id: String) -> String:
	var candidates := [
		"res://audio/sfx/%s.ogg" % id,
		"res://audio/sfx/%s.wav" % id,
		"res://audio/sfx/cooking/%s.ogg" % id,
	]
	if id == "plate":
		candidates.insert(0, "res://audio/sfx/cooking/plate_clink.ogg")
	for path in candidates:
		if ResourceLoader.exists(path):
			return path
	return ""


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE or what == NOTIFICATION_PREDELETE:
		shutdown()


func silence() -> void:
	_alive = false
	BroadcastManager.playing = false
	var players: Array = [static_player, voice_player]
	players.append_array(sfx_pool)
	players.append_array(cook_players.values())
	for p in players:
		if p != null and is_instance_valid(p):
			p.stop()
			p.stream = null
	for child in get_children():
		if child is AudioStreamPlayer:
			(child as AudioStreamPlayer).stop()
			(child as AudioStreamPlayer).stream = null
	var amb := _ambience_node()
	if amb and amb.has_method("silence"):
		amb.silence()


func _ambience_node() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("AmbienceManager")


func shutdown() -> void:
	silence()
	var players: Array = [static_player, voice_player]
	players.append_array(sfx_pool)
	players.append_array(cook_players.values())
	for p in players:
		if p != null and is_instance_valid(p):
			if p.get_parent() == self:
				remove_child(p)
			p.free()
	static_player = null
	voice_player = null
	sfx_pool.clear()
	cook_players.clear()
	var amb := _ambience_node()
	if amb and amb.has_method("shutdown"):
		amb.shutdown()
