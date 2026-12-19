class_name DistrictGenerator
extends RefCounted
## Builds the contents of one 40 m chunk for a given district. Everything is
## deterministic from the chunk index, so revisiting a place rebuilds the same
## street.

enum {
	DOWNTOWN, SUBURBS, SHOPPING, PARK, CONSTRUCTION,
	HARBOUR, COUNTRYSIDE, INDUSTRIAL, ZOO, FIRE_STATION,
}

const COUNT := 10
const NAMES := ["Downtown", "Suburbs", "Shopping", "Park", "Construction",
	"Harbour", "Countryside", "Industrial", "Zoo", "Fire Station"]

const ROAD_HALF := 4.5
const PAVE_FAR_Z := -6.4
const PAVE_NEAR_Z := 6.4
const BUILD_Z := -11.5
const FORE_Z := 9.6


static func hash_int(n: int) -> int:
	var x: int = n * 374761393 + 668265263
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return absi(x)


static func district_for_chunk(index: int) -> int:
	# the game always begins outside a fire station
	if index == 0 or index == -1:
		return FIRE_STATION
	var block := int(floor(float(index) / 5.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash_int(block * 7919 + 13)
	return rng.randi_range(0, COUNT - 1)


static func build(chunk: WorldChunk, index: int, district: int, rng: RandomNumberGenerator) -> void:
	match district:
		DOWNTOWN:
			_downtown(chunk, rng)
		SUBURBS:
			_suburbs(chunk, rng)
		SHOPPING:
			_shopping(chunk, rng)
		PARK:
			_park(chunk, rng)
		CONSTRUCTION:
			_construction(chunk, rng)
		HARBOUR:
			_harbour(chunk, rng)
		COUNTRYSIDE:
			_countryside(chunk, rng)
		INDUSTRIAL:
			_industrial(chunk, rng)
		ZOO:
			_zoo(chunk, rng)
		FIRE_STATION:
			_fire_station(chunk, rng)
	_foreground(chunk, rng, district)
	_street_furniture(chunk, rng, district)
	# every chunk gets at least one burnable prop so emergencies never dry up
	if chunk.fire_sites.is_empty():
		PropFactory.bin(chunk, Vector3(rng.randf_range(4.0, 36.0), 0.12, PAVE_NEAR_Z - 0.6), rng)
		chunk.collect_fire_sites()


# ----------------------------------------------------------------------
# shared dressing
# ----------------------------------------------------------------------

static func _foreground(chunk: WorldChunk, rng: RandomNumberGenerator, district: int) -> void:
	# Low props close to the camera. Kept short so they never hide the truck.
	var x := 2.0
	while x < WorldChunk.LENGTH - 2.0:
		var z := FORE_Z + rng.randf_range(-1.0, 1.6)
		var roll := rng.randf()
		var p := Vector3(x, 0.0, z)
		if district == PARK or roll < 0.34:
			PropFactory.flower_bed(chunk, p, rng)
		elif roll < 0.58:
			PropFactory.pinwheel(chunk, p, rng)
		elif roll < 0.74:
			PropFactory.bush(chunk, p, rng)
		elif roll < 0.86:
			PropFactory.hydrant(chunk, p)
		else:
			PropFactory.beach_ball(chunk, Vector3(x, 0.45, z), rng)
		x += rng.randf_range(3.4, 6.0)


static func _street_furniture(chunk: WorldChunk, rng: RandomNumberGenerator, district: int) -> void:
	var x := rng.randf_range(1.0, 5.0)
	while x < WorldChunk.LENGTH - 2.0:
		if rng.randf() < 0.55:
			PropFactory.lamp_post(chunk, Vector3(x, 0.12, PAVE_FAR_Z + 1.4))
		if rng.randf() < 0.4:
			PropFactory.bin(chunk, Vector3(x + 1.6, 0.12, PAVE_NEAR_Z - 0.6), rng)
		if district == DOWNTOWN and rng.randf() < 0.5:
			PropFactory.traffic_light(chunk, Vector3(x + 3.0, 0.12, PAVE_FAR_Z + 1.2))
		x += rng.randf_range(9.0, 16.0)


static func _trees(chunk: WorldChunk, rng: RandomNumberGenerator, count: int, z: float) -> void:
	for i in range(count):
		var x := rng.randf_range(1.0, WorldChunk.LENGTH - 1.0)
		PropFactory.tree(chunk, Vector3(x, 0.12, z + rng.randf_range(-1.5, 1.5)), rng,
			rng.randf_range(0.8, 1.25))


# ----------------------------------------------------------------------
# districts
# ----------------------------------------------------------------------

static func _downtown(chunk: WorldChunk, rng: RandomNumberGenerator) -> void:
	var x := 0.0
	while x < WorldChunk.LENGTH - 4.0:
		var w := rng.randf_range(4.0, 5.5)
		if rng.randf() < 0.55:
			PropFactory.skyscraper(chunk, Vector3(x + w * 0.5, 0.12, BUILD_Z - rng.randf_range(0, 4)), rng)
		else:
			PropFactory.apartment(chunk, Vector3(x + w * 0.5, 0.12, BUILD_Z), rng, rng.randi_range(3, 6))
		chunk.add_collider(Vector3(w, 8.0, 4.0), Vector3(x + w * 0.5, 4.0, BUILD_Z))
		x += w + rng.randf_range(0.6, 2.0)
	# a few people on the pavement
	for i in range(rng.randi_range(1, 3)):
		PropFactory.person(chunk, Vector3(rng.randf_range(1, 39), 0.12, PAVE_FAR_Z + rng.randf_range(-0.6, 0.6)), rng)


static func _suburbs(chunk: WorldChunk, rng: RandomNumberGenerator) -> void:
	var x := 0.5
	while x < WorldChunk.LENGTH - 5.0:
		var w := 4.6
		PropFactory.house(chunk, Vector3(x + w * 0.5, 0.12, BUILD_Z), rng, rng.randf_range(0.9, 1.15))
		chunk.add_collider(Vector3(w, 4.0, 3.4), Vector3(x + w * 0.5, 2.0, BUILD_Z))
		PropFactory.fence(chunk, Vector3(x - 0.4, 0.12, BUILD_Z + 2.6), w + 0.8, rng)
		PropFactory.mailbox(chunk, Vector3(x + w + 0.2, 0.12, BUILD_Z + 2.4), rng)
		if rng.randf() < 0.6:
			PropFactory.tree(chunk, Vector3(x + rng.randf_range(0.5, w), 0.12, BUILD_Z + 2.2), rng, 0.9)
		x += w + rng.randf_range(1.6, 3.0)
	_trees(chunk, rng, rng.randi_range(1, 3), BUILD_Z + 4.0)
	for i in range(rng.randi_range(0, 2)):
		PropFactory.person(chunk, Vector3(rng.randf_range(1, 39), 0.12, PAVE_NEAR_Z), rng, 1)


static func _shopping(chunk: WorldChunk, rng: RandomNumberGenerator) -> void:
	var x := 0.0
	var kind := rng.randi_range(0, 5)
	while x < WorldChunk.LENGTH - 4.5:
		var w := 4.4
		PropFactory.shop(chunk, Vector3(x + w * 0.5, 0.12, BUILD_Z), rng, kind)
		chunk.add_collider(Vector3(w, 3.4, 3.2), Vector3(x + w * 0.5, 1.7, BUILD_Z))
		kind = (kind + 1) % 6
		x += w + rng.randf_range(0.4, 1.2)
	for i in range(rng.randi_range(1, 3)):
		PropFactory.person(chunk, Vector3(rng.randf_range(1, 39), 0.12, PAVE_FAR_Z + 1.0), rng)
	PropFactory.flower_bed(chunk, Vector3(rng.randf_range(3, 36), 0.12, PAVE_NEAR_Z - 0.4), rng)


static func _park(chunk: WorldChunk, rng: RandomNumberGenerator) -> void:
	# grass instead of pavement handled by the chunk ground colours
	_trees(chunk, rng, rng.randi_range(3, 5), BUILD_Z + rng.randf_range(0, 5))
	if rng.randf() < 0.7:
		var px := rng.randf_range(6.0, 30.0)
		PropFactory.pond(chunk, Vector3(px, 0.1, BUILD_Z + 1.0), rng)
		for i in range(rng.randi_range(2, 4)):
			PropFactory.duck(chunk, Vector3(px + rng.randf_range(-2, 2), 0.12, BUILD_Z + 1.0 + rng.randf_range(-1, 1)), rng)
	if rng.randf() < 0.6:
		PropFactory.swing(chunk, Vector3(rng.randf_range(4, 34), 0.12, BUILD_Z), rng)
	if rng.randf() < 0.6:
		PropFactory.slide(chunk, Vector3(rng.randf_range(4, 34), 0.12, BUILD_Z + 2.0), rng)
	for i in range(rng.randi_range(1, 3)):
		PropFactory.picnic_table(chunk, Vector3(rng.randf_range(2, 37), 0.12, BUILD_Z + rng.randf_range(2, 6)), rng)
	for i in range(rng.randi_range(1, 3)):
		PropFactory.bench(chunk, Vector3(rng.randf_range(2, 37), 0.12, PAVE_NEAR_Z), rng)
	for i in range(rng.randi_range(1, 2)):
		PropFactory.beach_ball(chunk, Vector3(rng.randf_range(2, 37), 0.45, FORE_Z), rng)
	for i in range(rng.randi_range(0, 2)):
		PropFactory.dog(chunk, Vector3(rng.randf_range(2, 37), 0.12, PAVE_NEAR_Z + 1.0), rng)


static func _construction(chunk: WorldChunk, rng: RandomNumberGenerator) -> void:
	PropFactory.crane(chunk, Vector3(rng.randf_range(6, 30), 0.12, BUILD_Z - 2.0), rng)
	PropFactory.excavator(chunk, Vector3(rng.randf_range(4, 32), 0.12, -8.2), rng)
	PropFactory.cement_mixer(chunk, Vector3(rng.randf_range(4, 32), 0.12, 8.2), rng)
	# half-built building: frame of columns and slabs
	var bx := rng.randf_range(8.0, 26.0)
	for i in range(4):
		for j in range(2):
			PropFactory.box(chunk, Vector3(0.3, 3.0 + i * 1.2, 0.3),
				Vector3(bx + j * 3.0, (3.0 + i * 1.2) * 0.5, BUILD_Z + i * 0.0), Color(0.80, 0.80, 0.82))
	for i in range(3):
		PropFactory.box(chunk, Vector3(3.4, 0.2, 2.4), Vector3(bx + 1.5, 1.4 + i * 1.2, BUILD_Z), Color(0.75, 0.75, 0.78))
	chunk.add_collider(Vector3(4.0, 4.0, 3.0), Vector3(bx + 1.5, 2.0, BUILD_Z))
	# barriers and cones
	for i in range(rng.randi_range(3, 6)):
		var cx := rng.randf_range(2, 37)
		PropFactory.cyl(chunk, 0.18, 0.5, Vector3(cx, 0.25, rng.randf_range(-3.5, 3.5)), Color(0.98, 0.55, 0.15), Vector3.ZERO, 0.05)
	for i in range(rng.randi_range(0, 2)):
		PropFactory.person(chunk, Vector3(rng.randf_range(1, 39), 0.12, PAVE_NEAR_Z), rng, 1)


static func _harbour(chunk: WorldChunk, rng: RandomNumberGenerator) -> void:
	# sandy shore, then water sitting below ground level
	PropFactory.box(chunk, Vector3(WorldChunk.LENGTH, 0.22, 2.4),
		Vector3(WorldChunk.LENGTH * 0.5, 0.06, BUILD_Z + 3.2), Color(0.94, 0.86, 0.66), Vector3.ZERO, 0.05)
	var water := MeshFactory.add(chunk, MeshFactory.box(Vector3(WorldChunk.LENGTH, 0.2, 13.0)),
		MeshFactory.flat(Color(0.32, 0.66, 0.95), 0.95), Vector3(WorldChunk.LENGTH * 0.5, -0.22, BUILD_Z - 4.0))
	water.name = "HarbourWater"
	# little wave highlights
	for i in range(6):
		PropFactory.box(chunk, Vector3(rng.randf_range(1.5, 3.5), 0.02, 0.18),
			Vector3(rng.randf_range(1, 39), -0.11, BUILD_Z - rng.randf_range(1.0, 9.0)),
			Color(0.85, 0.95, 1.0), Vector3.ZERO, 0.0)
	# dock
	PropFactory.box(chunk, Vector3(WorldChunk.LENGTH, 0.25, 2.2), Vector3(WorldChunk.LENGTH * 0.5, 0.14, BUILD_Z + 1.6),
		Color(0.66, 0.50, 0.34), Vector3.ZERO, 0.04)
	for i in range(rng.randi_range(1, 3)):
		PropFactory.boat(chunk, Vector3(rng.randf_range(4, 34), -0.15, BUILD_Z - rng.randf_range(2, 6)), rng)
	if rng.randf() < 0.5:
		PropFactory.lighthouse(chunk, Vector3(rng.randf_range(6, 30), 0.12, BUILD_Z - 8.0), rng)
	for i in range(rng.randi_range(2, 4)):
		PropFactory.container(chunk, Vector3(rng.randf_range(2, 36), 0.12, BUILD_Z + 1.0), rng)
	for i in range(rng.randi_range(2, 4)):
		PropFactory.bird(chunk, Vector3(rng.randf_range(2, 37), rng.randf_range(3.0, 6.0), BUILD_Z - 2.0), rng)


static func _countryside(chunk: WorldChunk, rng: RandomNumberGenerator) -> void:
	# rolling hills
	for i in range(3):
		var hx := rng.randf_range(0, 40)
		PropFactory.sph(chunk, rng.randf_range(4.0, 7.0), Vector3(hx, -1.5, BUILD_Z - rng.randf_range(4, 10)),
			Color(0.42, 0.72, 0.38), Vector3(1.6, 0.55, 1.0))
	if rng.randf() < 0.7:
		PropFactory.barn(chunk, Vector3(rng.randf_range(6, 28), 0.12, BUILD_Z), rng)
		chunk.add_collider(Vector3(5.0, 3.5, 4.0), Vector3(20, 1.8, BUILD_Z))
	if rng.randf() < 0.6:
		PropFactory.windmill(chunk, Vector3(rng.randf_range(4, 34), 0.12, BUILD_Z - 4.0), rng)
	for i in range(rng.randi_range(2, 4)):
		PropFactory.haystack(chunk, Vector3(rng.randf_range(2, 37), 0.12, BUILD_Z + rng.randf_range(1, 5)), rng)
	if rng.randf() < 0.6:
		PropFactory.tractor(chunk, Vector3(rng.randf_range(4, 32), 0.12, -8.4), rng)
	for i in range(rng.randi_range(2, 4)):
		PropFactory.cow(chunk, Vector3(rng.randf_range(2, 37), 0.12, BUILD_Z + rng.randf_range(2, 6)), rng)
	for i in range(rng.randi_range(1, 3)):
		PropFactory.sheep(chunk, Vector3(rng.randf_range(2, 37), 0.12, BUILD_Z + rng.randf_range(2, 6)), rng)
	_trees(chunk, rng, rng.randi_range(1, 3), BUILD_Z + 6.0)


static func _industrial(chunk: WorldChunk, rng: RandomNumberGenerator) -> void:
	PropFactory.factory(chunk, Vector3(rng.randf_range(8, 26), 0.12, BUILD_Z - 1.0), rng)
	chunk.add_collider(Vector3(8.0, 4.5, 5.0), Vector3(20, 2.2, BUILD_Z - 1.0))
	if rng.randf() < 0.6:
		PropFactory.warehouse(chunk, Vector3(rng.randf_range(4, 32), 0.12, BUILD_Z + 2.0), rng)
	for i in range(rng.randi_range(1, 2)):
		PropFactory.pipes(chunk, Vector3(rng.randf_range(2, 36), 0.12, PAVE_FAR_Z + 1.0), rng)
	for i in range(rng.randi_range(1, 3)):
		PropFactory.container(chunk, Vector3(rng.randf_range(2, 36), 0.12, BUILD_Z + 4.0), rng)


static func _zoo(chunk: WorldChunk, rng: RandomNumberGenerator) -> void:
	var animals := ["giraffe", "elephant", "penguin", "zebra"]
	for i in range(rng.randi_range(2, 3)):
		var ax := 6.0 + i * 12.0 + rng.randf_range(-2, 2)
		PropFactory.enclosure(chunk, Vector3(ax, 0.12, BUILD_Z + 2.0), rng)
		match animals[rng.randi_range(0, animals.size() - 1)]:
			"giraffe":
				PropFactory.giraffe(chunk, Vector3(ax, 0.12, BUILD_Z + 2.5), rng)
			"elephant":
				PropFactory.elephant(chunk, Vector3(ax, 0.12, BUILD_Z + 2.5), rng)
			"penguin":
				PropFactory.penguin(chunk, Vector3(ax, 0.12, BUILD_Z + 2.5), rng)
			_:
				PropFactory.zebra(chunk, Vector3(ax, 0.12, BUILD_Z + 2.5), rng)
	_trees(chunk, rng, rng.randi_range(2, 4), BUILD_Z + 6.0)
	for i in range(rng.randi_range(1, 2)):
		PropFactory.bench(chunk, Vector3(rng.randf_range(2, 37), 0.12, PAVE_NEAR_Z), rng)
	for i in range(rng.randi_range(1, 3)):
		PropFactory.person(chunk, Vector3(rng.randf_range(1, 39), 0.12, PAVE_NEAR_Z + 0.8), rng, 1)


static func _fire_station(chunk: WorldChunk, rng: RandomNumberGenerator) -> void:
	PropFactory.fire_station(chunk, Vector3(WorldChunk.LENGTH * 0.5, 0.12, BUILD_Z), rng)
	chunk.add_collider(Vector3(9.0, 4.5, 5.0), Vector3(WorldChunk.LENGTH * 0.5, 2.2, BUILD_Z))
	# parked engines out front
	for i in range(rng.randi_range(2, 4)):
		PropFactory.person(chunk, Vector3(rng.randf_range(2, 38), 0.12, PAVE_FAR_Z + 1.2), rng, 1)
	PropFactory.hydrant(chunk, Vector3(rng.randf_range(4, 34), 0.12, PAVE_NEAR_Z))
