class_name PedestrianManager
extends Node
## Keeps a small pool of walkers on the pavements around the player.

const POOL := 14

var _people: Array[Pedestrian] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	Game.pedestrians = self
	_rng.randomize()
	for i in range(POOL):
		var p := Pedestrian.new()
		p.setup(_rng)
		add_child(p)
		p.visible = false
		_people.append(p)


func _process(_delta: float) -> void:
	var truck = Game.truck
	if truck == null:
		return
	for i in range(_people.size()):
		var p := _people[i]
		var dx: float = p.position.x - truck.position.x
		if absf(dx) > 46.0 or not p.visible:
			_respawn(p, truck.position.x)
		elif absf(dx) > 30.0 and _rng.randf() < 0.01:
			_respawn(p, truck.position.x)


func _respawn(p: Pedestrian, px: float) -> void:
	var side := 1.0 if _rng.randf() < 0.5 else -1.0
	p.position = Vector3(px + side * _rng.randf_range(12.0, 42.0), 0.12,
		6.3 if _rng.randf() < 0.55 else -6.3)
	p.lane_z = p.position.z
	p.home_x = p.position.x
	p.range_x = _rng.randf_range(6.0, 16.0)
	p.dir = 1.0 if _rng.randf() < 0.5 else -1.0
	p.speed = _rng.randf_range(0.7, 1.5)
	p.visible = true


func set_umbrellas(open: bool) -> void:
	for p in _people:
		if p.visible and open:
			p._umbrella_t = 6.0
			p._umbrella.visible = true
