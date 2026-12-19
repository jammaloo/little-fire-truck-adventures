class_name FireController
extends Node3D
## A single emergency: one or more flames attached to a building or prop.
## Emits `cleared` once every flame is out so the celebration can fire.

signal cleared(fire)

var flames: Array[Flame] = []
var site_node: Node3D
var size := 1.0
var is_cleared := false
var assisted := false
var age := 0.0
var _rng := RandomNumberGenerator.new()


func setup(p_site: Node3D, p_size: float, seed_value: int) -> void:
	site_node = p_site
	size = p_size
	_rng.seed = seed_value


func _ready() -> void:
	add_to_group("fires")
	_build_flames()


func _build_flames() -> void:
	var count := 1
	if size >= 1.35:
		count = 3
	elif size >= 1.0:
		count = 2
	for i in range(count):
		var f := Flame.new()
		var off := Vector3.ZERO
		if count > 1:
			off = Vector3(_rng.randf_range(-0.9, 0.9) * size, 0.0, _rng.randf_range(-0.35, 0.35))
		f.position = off
		add_child(f)
		f.setup_flame(size * _rng.randf_range(0.8, 1.15), _rng.randf() * 10.0)
		f.extinguished.connect(_on_flame_out)
		flames.append(f)


func _on_flame_out(_f: Flame) -> void:
	var remaining := 0
	for f in flames:
		if is_instance_valid(f) and not f.out:
			remaining += 1
	if remaining == 0 and not is_cleared:
		is_cleared = true
		cleared.emit(self)


func remaining_flames() -> int:
	var n := 0
	for f in flames:
		if is_instance_valid(f) and not f.out:
			n += 1
	return n


## Used by the assisting fire truck.
func spray_from(point: Vector3, delta: float) -> void:
	for f in flames:
		if is_instance_valid(f) and not f.out:
			if f.global_position.distance_to(point) < 3.0 * size:
				f.on_water_hit(f.global_position, 1.0, false)
				f._spray_timer = 0.3


func nearest_flame_position() -> Vector3:
	var best := global_position
	var best_d := INF
	for f in flames:
		if is_instance_valid(f) and not f.out:
			var d := f.global_position.distance_squared_to(global_position)
			if d < best_d:
				best_d = d
				best = f.global_position
	return best


func set_lights_enabled(v: bool) -> void:
	for f in flames:
		if is_instance_valid(f):
			f.set_light_enabled(v)


func _process(delta: float) -> void:
	age += delta
