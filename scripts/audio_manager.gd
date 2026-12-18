extends Node

var _bgm_player: AudioStreamPlayer
var _current_bgm_path: String = ""
var _sfx_pool: Array[AudioStreamPlayer] = []
var _pool_index: int = 0
var _stream_cache: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = &"Master"
	_bgm_player.volume_db = -10.0
	add_child(_bgm_player)
	_bgm_player.finished.connect(_on_bgm_finished)

	for i in range(10):
		var p := AudioStreamPlayer.new()
		p.bus = &"Master"
		add_child(p)
		_sfx_pool.append(p)

func _exit_tree() -> void:
	_bgm_player.stop()
	_bgm_player.stream = null
	for p in _sfx_pool:
		p.stop()
		p.stream = null
	_stream_cache.clear()

func _load_stream(path: String) -> AudioStream:
	if _stream_cache.has(path):
		return _stream_cache[path]
	if not ResourceLoader.exists(path):
		return null
	var res := load(path)
	if res is AudioStream:
		_stream_cache[path] = res
		return res
	return null

func play_bgm(path: String, volume_db: float = -10.0) -> void:
	if _current_bgm_path == path and _bgm_player.playing:
		_bgm_player.volume_db = volume_db
		return
	var stream := _load_stream(path)
	if stream == null:
		return
	_ensure_wav_loop(stream)
	_current_bgm_path = path
	_bgm_player.stream = stream
	_bgm_player.volume_db = volume_db
	_bgm_player.play()

func stop_bgm() -> void:
	_current_bgm_path = ""
	_bgm_player.stop()

func _on_bgm_finished() -> void:
	if not _current_bgm_path.is_empty() and _bgm_player.stream != null:
		_bgm_player.play()

func play_sfx(path: String, volume_db: float = -4.0, pitch_jitter: float = 0.0) -> void:
	var stream := _load_stream(path)
	if stream == null:
		return
	var p := _sfx_pool[_pool_index]
	_pool_index = (_pool_index + 1) % _sfx_pool.size()
	p.stream = stream
	p.volume_db = volume_db
	if pitch_jitter > 0.0:
		p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	else:
		p.pitch_scale = 1.0
	p.play()

func configure_positional_loop(player_2d: AudioStreamPlayer2D, path: String, max_dist: float = 140.0, volume_db: float = -10.0) -> void:
	if player_2d == null:
		return
	var stream := _load_stream(path)
	if stream == null:
		return
	_ensure_wav_loop(stream)
	player_2d.stream = stream
	player_2d.max_distance = max_dist
	player_2d.attenuation = 1.6
	player_2d.volume_db = volume_db
	if not player_2d.finished.is_connected(player_2d.play):
		player_2d.finished.connect(player_2d.play)
	player_2d.play()

func _ensure_wav_loop(stream: AudioStream) -> void:
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var sample_count: int = wav.data.size()
		if wav.format == AudioStreamWAV.FORMAT_16_BITS:
			sample_count = sample_count >> 1
		if wav.stereo:
			sample_count = sample_count >> 1
		wav.loop_end = maxi(0, sample_count)
	elif stream is AudioStreamMP3:
		var mp3 := stream as AudioStreamMP3
		mp3.loop = true
