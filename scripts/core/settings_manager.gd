extends Node
## Persistent parental / accessibility preferences.
## Autoloaded as `Settings`. All gameplay tunables that a parent may want to
## adjust live here so the rest of the game can read them in one place.

signal changed

const SAVE_PATH := "user://little_fire_truck.cfg"

# --- audio -------------------------------------------------------------
var music_volume: float = 0.65
var sfx_volume: float = 0.85
var siren_volume: float = 0.55

# --- controls ----------------------------------------------------------
var sensitivity: float = 1.0        # analogue stick response multiplier
var deadzone: float = 0.18          # stick dead zone (0.05 .. 0.45)
var aim_assist: float = 0.6         # 0 .. 1

# --- gameplay ----------------------------------------------------------
var drive_speed: float = 1.0        # multiplier on normal top speed
var emergency_frequency: float = 1.0
var camera_zoom: float = 1.0        # multiplier on default camera size

# --- world -------------------------------------------------------------
var day_night_enabled: bool = true
var weather_enabled: bool = true
var day_length: float = 900.0       # seconds for a full cycle
var reduced_flashing: bool = false
var fullscreen: bool = false

# --- session (not saved) ----------------------------------------------
var session_fire_count: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	apply_all()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	music_volume = float(cfg.get_value("audio", "music", music_volume))
	sfx_volume = float(cfg.get_value("audio", "sfx", sfx_volume))
	siren_volume = float(cfg.get_value("audio", "siren", siren_volume))
	sensitivity = float(cfg.get_value("controls", "sensitivity", sensitivity))
	deadzone = float(cfg.get_value("controls", "deadzone", deadzone))
	aim_assist = float(cfg.get_value("controls", "aim_assist", aim_assist))
	drive_speed = float(cfg.get_value("game", "drive_speed", drive_speed))
	emergency_frequency = float(cfg.get_value("game", "emergency_frequency", emergency_frequency))
	camera_zoom = float(cfg.get_value("game", "camera_zoom", camera_zoom))
	day_night_enabled = bool(cfg.get_value("world", "day_night", day_night_enabled))
	weather_enabled = bool(cfg.get_value("world", "weather", weather_enabled))
	day_length = float(cfg.get_value("world", "day_length", day_length))
	reduced_flashing = bool(cfg.get_value("world", "reduced_flashing", reduced_flashing))
	fullscreen = bool(cfg.get_value("display", "fullscreen", fullscreen))


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("audio", "siren", siren_volume)
	cfg.set_value("controls", "sensitivity", sensitivity)
	cfg.set_value("controls", "deadzone", deadzone)
	cfg.set_value("controls", "aim_assist", aim_assist)
	cfg.set_value("game", "drive_speed", drive_speed)
	cfg.set_value("game", "emergency_frequency", emergency_frequency)
	cfg.set_value("game", "camera_zoom", camera_zoom)
	cfg.set_value("world", "day_night", day_night_enabled)
	cfg.set_value("world", "weather", weather_enabled)
	cfg.set_value("world", "day_length", day_length)
	cfg.set_value("world", "reduced_flashing", reduced_flashing)
	cfg.set_value("display", "fullscreen", fullscreen)
	cfg.save(SAVE_PATH)


func apply_all() -> void:
	apply_audio()
	apply_display()
	changed.emit()


func apply_audio() -> void:
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("SFX", sfx_volume)
	_set_bus_volume("Siren", siren_volume)


func _set_bus_volume(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	AudioServer.set_bus_mute(idx, linear <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.0001)))


func apply_display() -> void:
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)


func notify_changed() -> void:
	apply_audio()
	changed.emit()
