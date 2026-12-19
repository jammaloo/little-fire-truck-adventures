extends Node
## Audio autoload. Generates every sound procedurally (spread across the first
## few frames so startup never hitches), then plays them through small pools of
## players on Music / SFX / Siren buses.

const POOL_SIZE := 14
const POS_POOL_SIZE := 10

var _streams: Dictionary = {}
var _queue: Array = []
var _sfx: Array[AudioStreamPlayer] = []
var _pos: Array[AudioStreamPlayer3D] = []
var _sfx_idx := 0
var _pos_idx := 0
var _loops: Dictionary = {}
var _music_player: AudioStreamPlayer
var _last_played: Dictionary = {}
var _ready_to_play := false

const PRIORITY := ["click", "horn", "water", "engine", "splash", "pop", "bell", "siren",
	"beep", "servo", "whoosh", "jingle", "sizzle", "crackle", "quack", "chirp",
	"bark", "bubbles", "whistle", "fanfare", "rain", "music"]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_buses()
	_build_pools()
	_queue = PRIORITY.duplicate()
	# A handful immediately so the very first button press already makes noise.
	for i in range(6):
		_generate_next()
	_ready_to_play = true


func _process(_delta: float) -> void:
	if _queue.is_empty():
		return
	var start := Time.get_ticks_usec()
	while not _queue.is_empty() and (Time.get_ticks_usec() - start) < 3500:
		_generate_next()


func _generate_next() -> void:
	if _queue.is_empty():
		return
	var name: String = _queue.pop_front()
	if _streams.has(name):
		return
	_streams[name] = _make(name)


func _make(name: String) -> AudioStreamWAV:
	match name:
		"horn": return AudioSynth.horn()
		"bell": return AudioSynth.bell()
		"siren": return AudioSynth.siren()
		"engine": return AudioSynth.engine()
		"water": return AudioSynth.water()
		"bubbles": return AudioSynth.bubbles_loop()
		"splash": return AudioSynth.splash()
		"pop": return AudioSynth.pop()
		"crackle": return AudioSynth.crackle()
		"sizzle": return AudioSynth.sizzle()
		"quack": return AudioSynth.quack()
		"chirp": return AudioSynth.chirp()
		"bark": return AudioSynth.bark()
		"jingle": return AudioSynth.jingle()
		"fanfare": return AudioSynth.fanfare()
		"click": return AudioSynth.click()
		"whoosh": return AudioSynth.whoosh()
		"servo": return AudioSynth.servo()
		"beep": return AudioSynth.beep()
		"whistle": return AudioSynth.slide_whistle()
		"rain": return AudioSynth.rain()
		"music": return AudioSynth.music()
	return AudioSynth.click()


func _setup_buses() -> void:
	for bus_name in ["Music", "SFX", "Siren"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")
	Settings.apply_audio()


func _build_pools() -> void:
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx.append(p)
	for i in range(POS_POOL_SIZE):
		var p := AudioStreamPlayer3D.new()
		p.bus = "SFX"
		p.unit_size = 12.0
		p.max_distance = 60.0
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p)
		_pos.append(p)
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	_music_player.volume_db = -6.0
	add_child(_music_player)


# ----------------------------------------------------------------------
# one shots
# ----------------------------------------------------------------------

func has_sound(name: String) -> bool:
	return _streams.has(name)


func play(name: String, volume_db: float = 0.0, pitch: float = 1.0, bus: String = "SFX") -> void:
	if not _streams.has(name):
		return
	# simple anti-stacking: the same sound may not retrigger within 40 ms
	var now := Time.get_ticks_msec()
	if _last_played.has(name) and now - int(_last_played[name]) < 40:
		return
	_last_played[name] = now
	var p := _sfx[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx.size()
	p.stream = _streams[name]
	p.bus = bus
	p.volume_db = volume_db
	p.pitch_scale = clampf(pitch, 0.4, 2.5)
	p.play()


func play_at(name: String, pos: Vector3, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not _streams.has(name):
		return
	var now := Time.get_ticks_msec()
	if _last_played.has(name) and now - int(_last_played[name]) < 45:
		return
	_last_played[name] = now
	var p := _pos[_pos_idx]
	_pos_idx = (_pos_idx + 1) % _pos.size()
	p.stream = _streams[name]
	p.global_position = pos
	p.volume_db = volume_db
	p.pitch_scale = clampf(pitch, 0.4, 2.5)
	p.play()


# ----------------------------------------------------------------------
# loops
# ----------------------------------------------------------------------

func get_loop(name: String, bus: String = "SFX", volume_db: float = -8.0) -> AudioStreamPlayer:
	if _loops.has(name):
		return _loops[name]
	if not _streams.has(name):
		return null
	var p := AudioStreamPlayer.new()
	p.stream = _streams[name]
	p.bus = bus
	p.volume_db = volume_db
	add_child(p)
	p.play()
	_loops[name] = p
	return p


func stop_loop(name: String) -> void:
	if _loops.has(name):
		var p: AudioStreamPlayer = _loops[name]
		p.stop()
		p.queue_free()
		_loops.erase(name)


func start_music() -> void:
	if _music_player.playing:
		return
	if not _streams.has("music"):
		return
	_music_player.stream = _streams["music"]
	_music_player.play()


func set_music_volume(linear: float) -> void:
	Settings.music_volume = linear
	Settings.apply_audio()
