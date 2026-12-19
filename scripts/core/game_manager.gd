extends Node
## Global game state autoload: pause handling, world restart, quit, and a
## registry of the live systems so any script can reach them without long
## node paths.

signal pause_changed(is_paused: bool)

var main: Node = null
var world: Node = null
var truck: Node = null
var camera: Camera3D = null
var water: Node = null
var water_interactions: Node = null
var emergencies: Node = null
var celebrations: Node = null
var day_night: Node = null
var weather: Node = null
var hud: Node = null
var world_generator: Node = null
var traffic: Node = null
var pedestrians: Node = null

var is_paused := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func register_main(m: Node) -> void:
	main = m


func set_paused(p: bool) -> void:
	if is_paused == p:
		return
	is_paused = p
	get_tree().paused = p
	pause_changed.emit(p)


func toggle_pause() -> void:
	set_paused(not is_paused)


func restart_world() -> void:
	set_paused(false)
	Settings.session_fire_count = 0
	get_tree().reload_current_scene()


func quit_game() -> void:
	Settings.save_settings()
	get_tree().quit()
