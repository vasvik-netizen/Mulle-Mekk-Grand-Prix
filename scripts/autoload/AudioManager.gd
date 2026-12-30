extends Node

const SFX_POOL_SIZE: int = 8

var _sfx_players: Array[AudioStreamPlayer] = []
var _engine_player: AudioStreamPlayer = null
var _music_player: AudioStreamPlayer = null
var _pool_index: int = 0

func _ready() -> void:
	for i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.name = "SfxPlayer_%d" % i
		add_child(player)
		_sfx_players.append(player)

	_engine_player = AudioStreamPlayer.new()
	_engine_player.name = "EngineLoopPlayer"
	add_child(_engine_player)

	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	add_child(_music_player)

func play_sfx(stream: AudioStream, pitch_jitter: float = 0.05) -> void:
	if stream == null or _sfx_players.is_empty():
		return
	var player: AudioStreamPlayer = _sfx_players[_pool_index]
	_pool_index = (_pool_index + 1) % _sfx_players.size()
	player.stream = stream
	player.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	player.play()

func start_engine_loop(stream: AudioStream) -> void:
	if _engine_player == null or stream == null:
		return
	if _engine_player.stream != stream:
		_engine_player.stream = stream
	if not _engine_player.playing:
		_engine_player.play()

func update_engine_pitch(normalized_speed: float, load_factor: float = 0.0) -> void:
	if _engine_player == null or not _engine_player.playing:
		return
	var target: float = clampf(0.75 + normalized_speed * 0.85 + load_factor * 0.25, 0.65, 2.1)
	_engine_player.pitch_scale = lerpf(_engine_player.pitch_scale, target, 0.15)

func stop_engine_loop() -> void:
	if _engine_player != null:
		_engine_player.stop()

func play_music(stream: AudioStream) -> void:
	if _music_player == null or stream == null:
		return
	if _music_player.stream == stream and _music_player.playing:
		return
	_music_player.stream = stream
	_music_player.play()
