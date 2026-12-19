class_name Pedestrian
extends Node3D
## A little toy person who walks along the pavement, waves at the fire truck,
## and pops open a colourful umbrella when sprayed.

var dir := 1.0
var speed := 1.1
var home_x := 0.0
var range_x := 12.0
var lane_z := 6.3
var walking := true

var _t := 0.0
var _umbrella: Node3D
var _umbrella_t := 0.0
var _wave_t := 0.0
var _body: Node3D
var _legs: Array[Node3D] = []
var _rng := RandomNumberGenerator.new()
var _hit_cooldown := 0.0


func setup(p_rng: RandomNumberGenerator) -> void:
	_rng = p_rng


func _ready() -> void:
	add_to_group("pedestrians")
	_build()
	call_deferred("_register_water")


func _register_water() -> void:
	var sys := get_tree().get_first_node_in_group("water_interactions")
	if sys:
		sys.register(self, 1.0, true)


func _exit_tree() -> void:
	var sys := get_tree().get_first_node_in_group("water_interactions")
	if sys:
		sys.unregister(self)


func _build() -> void:
	var shirt := PropFactory.bright(_rng)
	var trousers: Color = PropFactory.pick(_rng, [PropFactory.C_BLUE, PropFactory.C_DARK, PropFactory.C_WOOD])
	var skin: Color = PropFactory.pick(_rng, PropFactory.C_SKIN)
	var h := _rng.randf_range(0.9, 1.1)

	_body = Node3D.new()
	add_child(_body)
	for z in [0.11, -0.11]:
		var leg := Node3D.new()
		leg.position = Vector3(0, 0.45 * h, z)
		_body.add_child(leg)
		MeshFactory.add(leg, MeshFactory.cylinder(0.075, 0.45 * h, 8),
			MeshFactory.plastic(trousers, 0.5), Vector3(0, -0.22 * h, 0))
		_legs.append(leg)
	MeshFactory.add(_body, MeshFactory.capsule(0.17, 0.5 * h, 10),
		MeshFactory.plastic(shirt, 0.5), Vector3(0, 0.72 * h, 0))
	for z in [0.21, -0.21]:
		MeshFactory.add(_body, MeshFactory.cylinder(0.055, 0.4 * h, 6),
			MeshFactory.plastic(shirt, 0.5), Vector3(0, 0.75 * h, z),
			Vector3(0.25 * (1 if z > 0 else -1), 0, 0))
	MeshFactory.add(_body, MeshFactory.sphere(0.16, 12, 8),
		MeshFactory.plastic(skin, 0.5), Vector3(0, 1.12 * h, 0))
	MeshFactory.add(_body, MeshFactory.sphere(0.165, 12, 8),
		MeshFactory.plastic(PropFactory.pick(_rng, [PropFactory.C_DARK, PropFactory.C_WOOD,
			PropFactory.C_YELLOW]), 0.5), Vector3(0, 1.16 * h, -0.02), Vector3.ZERO, Vector3(1, 0.7, 1))
	MeshFactory.blob_shadow(self, 0.34, Vector3(0, 0.02, 0), 0.26, Vector2(1.0, 0.7))

	# umbrella, hidden until needed
	_umbrella = Node3D.new()
	_umbrella.position = Vector3(0, 1.3, 0)
	_umbrella.visible = false
	add_child(_umbrella)
	MeshFactory.add(_umbrella, MeshFactory.cylinder(0.02, 0.9, 6),
		MeshFactory.plastic(PropFactory.C_GREY), Vector3(0, 0.35, 0))
	var canopy := MeshFactory.add(_umbrella, MeshFactory.cylinder(0.62, 0.34, 12, 0.02),
		MeshFactory.plastic(PropFactory.bright(_rng), 0.4), Vector3(0, 0.85, 0))
	canopy.name = "Canopy"


func on_water_hit(point: Vector3, _strength: float, _is_bubble: bool) -> void:
	if _hit_cooldown > 0.0:
		return
	_hit_cooldown = 0.6
	_umbrella_t = 4.0
	_umbrella.visible = true
	Audio.play_at("pop", point, -14.0, _rng.randf_range(1.1, 1.5))


func on_horn(_pos: Vector3) -> void:
	_wave_t = 2.0


func on_bell(_pos: Vector3) -> void:
	_wave_t = 1.5


func on_siren(on: bool) -> void:
	if on:
		_wave_t = 3.0


func _process(delta: float) -> void:
	_t += delta
	_hit_cooldown = maxf(0.0, _hit_cooldown - delta)
	_wave_t = maxf(0.0, _wave_t - delta)
	_umbrella_t = maxf(0.0, _umbrella_t - delta)
	if _umbrella_t <= 0.0 and _umbrella.visible:
		_umbrella.visible = false

	if walking:
		position.x += dir * speed * delta
		if absf(position.x - home_x) > range_x:
			dir = -dir
		position.z = lane_z
	rotation.y = 0.0 if dir > 0 else PI
	# walk cycle
	var swing := sin(_t * 7.0) * 0.5
	for i in range(_legs.size()):
		_legs[i].rotation.x = swing * (1.0 if i == 0 else -1.0)
	_body.position.y = absf(sin(_t * 7.0)) * 0.03
	_body.rotation.z = sin(_t * 3.5) * 0.03
	if _wave_t > 0.0:
		_body.rotation.z = sin(_t * 12.0) * 0.22
		_body.position.y = absf(sin(_t * 12.0)) * 0.12
