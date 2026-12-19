class_name WaterInteractive
extends Node3D
## Base class for anything that reacts to water. Subclasses override
## `on_water_hit`. Registration with the spatial hash happens automatically.

var host: Node3D
var hit_radius := 1.0
var rng := RandomNumberGenerator.new()
var _registered := false
var dynamic := false


func setup(host_node: Node3D, p_rng: RandomNumberGenerator) -> void:
	host = host_node
	rng = p_rng


func _ready() -> void:
	call_deferred("_register")


func _exit_tree() -> void:
	if not _registered:
		return
	var sys := get_tree().get_first_node_in_group("water_interactions")
	if sys:
		sys.unregister(host if host else self)


func _register() -> void:
	if _registered or not is_inside_tree():
		return
	var sys := get_tree().get_first_node_in_group("water_interactions")
	if sys == null:
		return
	var target: Node3D = host if host else get_parent()
	if target == null:
		return
	sys.register(target, hit_radius, dynamic)
	_registered = true


func on_water_hit(_point: Vector3, _strength: float, _is_bubble: bool) -> void:
	pass
