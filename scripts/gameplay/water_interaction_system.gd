class_name WaterInteractionSystem
extends Node
## Spatial hash of everything that can react to water. The water system asks
## here "what is near this splash?" instead of scanning the whole scene, which
## keeps hundreds of interactive props cheap.

const CELL := 6.0

var _grid: Dictionary = {}          # Vector2i -> Array[Dictionary]
var _dynamic: Array = []            # entries that move and need refreshing


func _ready() -> void:
	add_to_group("water_interactions")


func register(obj: Node3D, radius: float = 1.0, dynamic: bool = false) -> void:
	var entry := {
		"obj": obj,
		"pos": obj.global_position,
		"radius": radius,
		"cell": _cell_of(obj.global_position),
		"dynamic": dynamic,
	}
	if not _grid.has(entry["cell"]):
		_grid[entry["cell"]] = []
	_grid[entry["cell"]].append(entry)
	obj.set_meta("water_entry", entry)
	if dynamic:
		_dynamic.append(entry)


func unregister(obj: Node3D) -> void:
	if not obj.has_meta("water_entry"):
		return
	var entry: Dictionary = obj.get_meta("water_entry")
	var cell: Vector2i = entry["cell"]
	if _grid.has(cell):
		_grid[cell].erase(entry)
		if _grid[cell].is_empty():
			_grid.erase(cell)
	_dynamic.erase(entry)
	obj.remove_meta("water_entry")


func refresh(obj: Node3D) -> void:
	if not obj.has_meta("water_entry"):
		return
	var entry: Dictionary = obj.get_meta("water_entry")
	var new_cell := _cell_of(obj.global_position)
	if new_cell == entry["cell"]:
		entry["pos"] = obj.global_position
		return
	var old_cell: Vector2i = entry["cell"]
	if _grid.has(old_cell):
		_grid[old_cell].erase(entry)
		if _grid[old_cell].is_empty():
			_grid.erase(old_cell)
	entry["cell"] = new_cell
	entry["pos"] = obj.global_position
	if not _grid.has(new_cell):
		_grid[new_cell] = []
	_grid[new_cell].append(entry)


func _process(_delta: float) -> void:
	# keep moving props (ducks, beach balls) in the right cell
	for entry in _dynamic:
		var obj: Node3D = entry["obj"]
		if is_instance_valid(obj):
			refresh(obj)


func _cell_of(p: Vector3) -> Vector2i:
	return Vector2i(int(floor(p.x / CELL)), int(floor(p.z / CELL)))


## Notify everything within `radius` of `point` that water arrived.
func splash(point: Vector3, radius: float, strength: float, is_bubble: bool) -> void:
	var c := _cell_of(point)
	var span := int(ceil(radius / CELL)) + 1
	for dx in range(-span, span + 1):
		for dz in range(-span, span + 1):
			var key := Vector2i(c.x + dx, c.y + dz)
			if not _grid.has(key):
				continue
			for entry in _grid[key]:
				var obj: Node3D = entry["obj"]
				if not is_instance_valid(obj):
					continue
				var ep: Vector3 = entry["pos"]
				var reach: float = radius + float(entry["radius"])
				if point.distance_squared_to(ep) <= reach * reach:
					if obj.has_method("on_water_hit"):
						obj.on_water_hit(point, strength, is_bubble)


func count() -> int:
	var n := 0
	for k in _grid:
		n += _grid[k].size()
	return n
