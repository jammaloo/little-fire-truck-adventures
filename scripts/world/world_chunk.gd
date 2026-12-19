class_name WorldChunk
extends Node3D
## One 40 m slice of the infinite city. Built deterministically from its index.

const LENGTH := 40.0

var index := 0
var district := 0
var fire_sites: Array = []
var _body: StaticBody3D


func build(idx: int, _gen: Node) -> void:
	index = idx
	district = DistrictGenerator.district_for_chunk(idx)
	var rng := RandomNumberGenerator.new()
	rng.seed = DistrictGenerator.hash_int(idx * 104729 + 7)

	_body = StaticBody3D.new()
	_body.name = "Collision"
	_body.collision_layer = 1
	_body.collision_mask = 0
	add_child(_body)

	_build_ground(rng)
	DistrictGenerator.build(self, idx, district, rng)
	collect_fire_sites()


func _build_ground(rng: RandomNumberGenerator) -> void:
	# Ground colours stay constant across districts so neighbouring chunks
	# never show a hard seam; districts differ through their props instead.
	var road_col := Color(0.33, 0.35, 0.39)
	var pave_col := Color(0.80, 0.80, 0.82)
	var grass_col := Color(0.44, 0.72, 0.40)

	# road surface
	MeshFactory.add(self, MeshFactory.box(Vector3(LENGTH, 0.6, 9.0)),
		MeshFactory.plastic(road_col, 0.65), Vector3(LENGTH * 0.5, -0.3, 0))
	# centre dashes
	var dash_mat := MeshFactory.plastic(Color(0.95, 0.93, 0.80), 0.5)
	var dx := 1.0
	while dx < LENGTH:
		MeshFactory.add(self, MeshFactory.box(Vector3(2.0, 0.04, 0.22)), dash_mat,
			Vector3(dx, 0.01, 0))
		dx += 6.0
	# pavements
	MeshFactory.add(self, MeshFactory.box(Vector3(LENGTH, 0.24, 3.6)),
		MeshFactory.plastic(pave_col, 0.6), Vector3(LENGTH * 0.5, 0.0, -6.3))
	MeshFactory.add(self, MeshFactory.box(Vector3(LENGTH, 0.24, 3.6)),
		MeshFactory.plastic(pave_col, 0.6), Vector3(LENGTH * 0.5, 0.0, 6.3))
	# kerbs
	var kerb := MeshFactory.plastic(Color(0.90, 0.90, 0.92), 0.5)
	MeshFactory.add(self, MeshFactory.box(Vector3(LENGTH, 0.26, 0.18)), kerb, Vector3(LENGTH * 0.5, 0.01, -4.55))
	MeshFactory.add(self, MeshFactory.box(Vector3(LENGTH, 0.26, 0.18)), kerb, Vector3(LENGTH * 0.5, 0.01, 4.55))
	# ground behind the buildings (kept shallow so the horizon stays visible)
	MeshFactory.add(self, MeshFactory.box(Vector3(LENGTH, 0.3, 14.0)),
		MeshFactory.plastic(grass_col, 0.7), Vector3(LENGTH * 0.5, -0.1, -15.0))
	# distant hill backdrop hides the far edge of the ground plane
	var hill_col := Color(0.36, 0.60, 0.46).lerp(Color(0.44, 0.66, 0.52), rng.randf())
	MeshFactory.add(self, MeshFactory.box(Vector3(LENGTH + 0.2, 3.2, 7.0)),
		MeshFactory.plastic(hill_col, 0.85), Vector3(LENGTH * 0.5, 1.2, -24.5))
	MeshFactory.add(self, MeshFactory.box(Vector3(LENGTH, 0.3, 16.0)),
		MeshFactory.plastic(grass_col, 0.7), Vector3(LENGTH * 0.5, -0.1, 16.0))

	# collision: road at y=0, everything else at y=0.05
	add_collider(Vector3(LENGTH, 1.0, 9.0), Vector3(LENGTH * 0.5, -0.5, 0.0))
	add_collider(Vector3(LENGTH, 1.0, 18.0), Vector3(LENGTH * 0.5, -0.45, -16.0))
	add_collider(Vector3(LENGTH, 1.0, 20.0), Vector3(LENGTH * 0.5, -0.45, 16.0))




func add_collider(size: Vector3, pos: Vector3) -> void:
	if _body == null:
		return
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position = pos
	_body.add_child(cs)


func collect_fire_sites() -> void:
	fire_sites.clear()
	for c in get_children():
		if c is Node3D and (c as Node3D).has_meta("fire_anchor"):
			fire_sites.append(c)


func fire_site_positions() -> Array:
	var out: Array = []
	for n in fire_sites:
		if not is_instance_valid(n):
			continue
		var anchor: Vector3 = n.get_meta("fire_anchor")
		out.append({
			"node": n,
			"pos": (n as Node3D).global_position + anchor,
			"size": float(n.get_meta("fire_size", 1.0)),
		})
	return out
