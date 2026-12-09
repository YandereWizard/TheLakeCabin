extends Node

var static_player: AudioStreamPlayer
var voice_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var sizzle_player: AudioStreamPlayer
var ambient_player: AudioStreamPlayer
var muffled: bool = true
var static_level: float = 1.0
var sfx_cache: Dictionary = {}
var _alive: bool = true


func _ready() -> void:
	static_player = _make_player("StaticPlayer")
	voice_player = _make_player("VoicePlayer")
	sfx_player = _make_player("SfxPlayer")
	sizzle_player = _make_player("SizzlePlayer")
	ambient_player = _make_player("AmbientPlayer")
	sfx_player.bus = "SFX"
	sizzle_player.bus = "SFX"
	ambient_player.bus = "Ambient"
	_apply_radio_bus()
	_load_loop("static", "res://audio/sfx/static_loop.wav", static_player)
	_load_loop("sizzle", "res://audio/sfx/sizzle_loop.wav", sizzle_player)
	_load_loop("ambient", "res://audio/ambient/cabin_hum.wav", ambient_player)
	static_player.volume_db = linear_to_db(0.25)
	if not static_player.playing:
		static_player.play()
	ambient_player.volume_db = -18.0
	ambient_player.play()
	sizzle_player.volume_db = -80.0
	sizzle_player.play()


func _make_player(node_name: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = node_name
	add_child(p)
	return p


func _load_loop(key: String, path: String, player: AudioStreamPlayer) -> void:
	if not ResourceLoader.exists(path):
		return
	player.stream = load(path)
	sfx_cache[key] = player.stream
	if not player.finished.is_connected(_restart_if_playing):
		player.finished.connect(_restart_if_playing.bind(player))


func _restart_if_playing(player: AudioStreamPlayer) -> void:
	if not _alive or not is_instance_valid(player):
		return
	if player.volume_db > -70.0 and GameState != null:
		player.play()


func set_radio_muffled(on: bool) -> void:
	if not _alive:
		return
	muffled = on
	_apply_radio_bus()


func _apply_radio_bus() -> void:
	if static_player == null or voice_player == null:
		return
	var bus := "RadioMuffled" if muffled else "Radio"
	static_player.bus = bus
	voice_player.bus = bus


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
	# Duration is owned by BroadcastManager; stream may be shorter (placeholder).
	duration = duration


func play_sfx(id: String) -> void:
	if not _alive or sfx_player == null:
		return
	var path := "res://audio/sfx/%s.wav" % id
	if not ResourceLoader.exists(path):
		return
	sfx_player.stream = load(path)
	sfx_player.volume_db = -6.0
	sfx_player.play()


func set_sizzle(on: bool, heat: int = 1) -> void:
	if not _alive or sizzle_player == null:
		return
	if on and heat > 0:
		sizzle_player.volume_db = linear_to_db(0.12 + heat * 0.12)
		sizzle_player.pitch_scale = 0.85 + heat * 0.12
		if not sizzle_player.playing:
			sizzle_player.play()
	else:
		sizzle_player.volume_db = -80.0
		sizzle_player.stop()


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE or what == NOTIFICATION_PREDELETE:
		shutdown()


func silence() -> void:
	_alive = false
	BroadcastManager.playing = false
	for p in [static_player, voice_player, sfx_player, sizzle_player, ambient_player]:
		if p != null and is_instance_valid(p):
			p.stop()
			p.stream = null
	sfx_cache.clear()


func shutdown() -> void:
	silence()
	for p in [static_player, voice_player, sfx_player, sizzle_player, ambient_player]:
		if p != null and is_instance_valid(p):
			if p.get_parent() == self:
				remove_child(p)
			p.free()
	static_player = null
	voice_player = null
	sfx_player = null
	sizzle_player = null
	ambient_player = null
