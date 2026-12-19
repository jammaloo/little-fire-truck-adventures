class_name TrafficManager
extends Node
## Simple two-lane traffic. Cars never collide with the player - they shuffle
## aside, and pull over completely when the siren is on.

const POOL := 9
const LANE_A := -2.3
const LANE_B := 2.3

var _vehicles: Array = []
var _rng := RandomNumberGenerator.new()
var _siren := false


func _ready() -> void:
	Game.traffic = self
	_rng.randomize()
	for i in range(POOL):
		_spawn_vehicle()


func _spawn_vehicle() -> void:
	var holder := Node3D.new()
	add_child(holder)
	var kind := _rng.randi_range(0, 2)
	var col := PropFactory.bright(_rng)
	match kind:
		0:
			# some cars arrive dirty - spray them clean as they drive past
			PropFactory.car(holder, Vector3.ZERO, col, _rng, _rng.randf() < 0.35)
		1:
			PropFactory.bus(holder, Vector3.ZERO, col)
		_:
			PropFactory.truck_van(holder, Vector3.ZERO, col)
	holder.visible = false
	_vehicles.append({
		"node": holder,
		"dir": 1.0 if _rng.randf() < 0.5 else -1.0,
		"speed": _rng.randf_range(3.5, 6.5),
		"lane": LANE_A if _rng.randf() < 0.5 else LANE_B,
		"z": 0.0,
		"active": false,
	})


func _process(delta: float) -> void:
	var truck = Game.truck
	if truck == null:
		return
	for v in _vehicles:
		var node: Node3D = v["node"]
		var dx: float = node.position.x - truck.position.x
		if not v["active"] or absf(dx) > 60.0:
			_respawn(v, truck.position.x)
			continue
		var dir: float = v["dir"]
		var target_z: float = v["lane"]
		# make room for the player
		if absf(dx) < 7.0:
			target_z = LANE_A - 1.4 if v["lane"] < 0.0 else LANE_B + 1.4
		if _siren:
			target_z = LANE_A - 1.6 if v["lane"] < 0.0 else LANE_B + 1.6
		v["z"] = lerpf(v["z"], target_z, clampf(delta * 2.5, 0.0, 1.0))
		var spd: float = v["speed"] * (0.35 if _siren else 1.0)
		node.position.x += dir * spd * delta
		node.position.z = v["z"]
		node.rotation.y = 0.0 if dir > 0 else PI


func _respawn(v: Dictionary, px: float) -> void:
	var node: Node3D = v["node"]
	var dir: float = 1.0 if _rng.randf() < 0.5 else -1.0
	v["dir"] = dir
	v["speed"] = _rng.randf_range(3.5, 6.5)
	v["lane"] = LANE_A if _rng.randf() < 0.5 else LANE_B
	v["z"] = v["lane"]
	v["active"] = true
	node.position = Vector3(px + dir * _rng.randf_range(30.0, 58.0), 0.0, v["lane"])
	node.rotation.y = 0.0 if dir > 0 else PI
	node.visible = true


func on_siren(on: bool) -> void:
	_siren = on


func vehicle_count() -> int:
	return _vehicles.size()
