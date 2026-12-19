class_name PropFactory
extends RefCounted
## Every model in the city is assembled here from shared primitives.
## Builders return the root Node3D they created so callers can attach
## behaviour (interactive props, fire sites, pedestrians...).

# palette -----------------------------------------------------------------
const C_RED := Color(0.88, 0.20, 0.16)
const C_BLUE := Color(0.16, 0.42, 0.86)
const C_YELLOW := Color(0.96, 0.78, 0.16)
const C_GREEN := Color(0.28, 0.70, 0.36)
const C_ORANGE := Color(0.96, 0.55, 0.16)
const C_PINK := Color(0.95, 0.52, 0.72)
const C_PURPLE := Color(0.58, 0.38, 0.86)
const C_TEAL := Color(0.20, 0.72, 0.72)
const C_WHITE := Color(0.96, 0.96, 0.97)
const C_CREAM := Color(0.97, 0.93, 0.82)
const C_GREY := Color(0.62, 0.65, 0.70)
const C_DARK := Color(0.22, 0.24, 0.28)
const C_WOOD := Color(0.72, 0.52, 0.32)
const C_LEAF := Color(0.30, 0.68, 0.34)
const C_LEAF2 := Color(0.42, 0.78, 0.40)
const C_TRUNK := Color(0.55, 0.38, 0.24)
const C_GLASS := Color(0.62, 0.82, 0.95)
const C_SKIN := [Color(0.98, 0.82, 0.68), Color(0.85, 0.65, 0.48), Color(0.62, 0.44, 0.30),
	Color(0.99, 0.88, 0.76)]


static func pick(rng: RandomNumberGenerator, arr: Array):
	return arr[rng.randi_range(0, arr.size() - 1)]


static func bright(rng: RandomNumberGenerator) -> Color:
	return pick(rng, [C_RED, C_BLUE, C_YELLOW, C_GREEN, C_ORANGE, C_PINK, C_PURPLE, C_TEAL])


# low level helpers -------------------------------------------------------

static func box(parent: Node, size: Vector3, pos: Vector3, color: Color,
		rot: Vector3 = Vector3.ZERO, radius: float = 0.0) -> MeshInstance3D:
	var mat := MeshFactory.plastic(color, 0.42)
	if radius > 0.0:
		return MeshFactory.rbox(parent, size, radius, mat, pos, rot)
	return MeshFactory.add(parent, MeshFactory.box(size), mat, pos, rot)


static func cyl(parent: Node, r: float, h: float, pos: Vector3, color: Color,
		rot: Vector3 = Vector3.ZERO, top_r: float = -1.0) -> MeshInstance3D:
	return MeshFactory.add(parent, MeshFactory.cylinder(r, h, 12, top_r),
		MeshFactory.plastic(color, 0.42), pos, rot)


static func sph(parent: Node, r: float, pos: Vector3, color: Color,
		scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	return MeshFactory.add(parent, MeshFactory.sphere(r, 12, 8),
		MeshFactory.plastic(color, 0.42), pos, Vector3.ZERO, scl)


static func win(parent: Node, size: Vector3, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	return MeshFactory.add(parent, MeshFactory.box(size), MeshFactory.window_mat(), pos, rot)


static func root(parent: Node, pos: Vector3, name: String = "Prop") -> Node3D:
	var n := Node3D.new()
	n.name = name
	n.position = pos
	parent.add_child(n)
	return n


# ----------------------------------------------------------------------
# nature
# ----------------------------------------------------------------------

static func tree(parent: Node, pos: Vector3, rng: RandomNumberGenerator, s: float = 1.0) -> Node3D:
	var n := root(parent, pos, "Tree")
	var trunk_h := 1.5 * s
	cyl(n, 0.22 * s, trunk_h, Vector3(0, trunk_h * 0.5, 0), C_TRUNK)
	var leaf = pick(rng, [C_LEAF, C_LEAF2, Color(0.24, 0.60, 0.32)])
	sph(n, 0.95 * s, Vector3(0, trunk_h + 0.55 * s, 0), leaf, Vector3(1, 0.9, 1))
	sph(n, 0.7 * s, Vector3(0.45 * s, trunk_h + 0.95 * s, 0.1 * s), leaf)
	sph(n, 0.62 * s, Vector3(-0.4 * s, trunk_h + 1.0 * s, -0.15 * s), leaf)
	MeshFactory.blob_shadow(n, 1.1 * s, Vector3(0, 0.02, 0), 0.26, Vector2(1.0, 0.7))
	n.set_meta("fire_anchor", Vector3(0, trunk_h + 0.7 * s, 0))
	n.set_meta("fire_size", 0.9)
	var it := TreeProp.new()
	it.setup(n, rng)
	n.add_child(it)
	return n


static func bush(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Bush")
	var c = pick(rng, [C_LEAF, C_LEAF2, Color(0.35, 0.75, 0.42)])
	sph(n, 0.55, Vector3(0, 0.42, 0), c, Vector3(1.2, 0.85, 1.0))
	sph(n, 0.4, Vector3(0.45, 0.32, 0.1), c)
	sph(n, 0.38, Vector3(-0.42, 0.3, -0.1), c)
	return n


static func flower_bed(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "FlowerBed")
	box(n, Vector3(2.2, 0.22, 1.1), Vector3(0, 0.11, 0), Color(0.42, 0.30, 0.22), Vector3.ZERO, 0.08)
	var it := FlowerBed.new()
	it.setup(n, rng)
	n.add_child(it)
	return n


static func pinwheel(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Pinwheel")
	cyl(n, 0.04, 1.5, Vector3(0, 0.75, 0), C_WHITE)
	var it := Pinwheel.new()
	it.setup(n, rng)
	n.add_child(it)
	return n


# ----------------------------------------------------------------------
# street furniture
# ----------------------------------------------------------------------

static func hydrant(parent: Node, pos: Vector3) -> Node3D:
	var n := root(parent, pos, "Hydrant")
	cyl(n, 0.16, 0.55, Vector3(0, 0.28, 0), C_RED)
	sph(n, 0.17, Vector3(0, 0.58, 0), C_RED)
	cyl(n, 0.07, 0.42, Vector3(0, 0.42, 0), C_YELLOW, Vector3(PI * 0.5, 0, 0))
	cyl(n, 0.2, 0.08, Vector3(0, 0.04, 0), C_DARK)
	MeshFactory.blob_shadow(n, 0.32, Vector3(0, 0.02, 0), 0.26)
	return n


static func lamp_post(parent: Node, pos: Vector3, h: float = 3.4) -> Node3D:
	var n := root(parent, pos, "LampPost")
	cyl(n, 0.07, h, Vector3(0, h * 0.5, 0), C_DARK)
	cyl(n, 0.16, 0.1, Vector3(0, 0.05, 0), C_DARK)
	box(n, Vector3(0.5, 0.12, 0.12), Vector3(0.2, h, 0), C_DARK)
	var lamp := MeshFactory.add(n, MeshFactory.sphere(0.17, 10, 8), MeshFactory.lamp_mat(),
		Vector3(0.4, h - 0.1, 0))
	lamp.name = "Lamp"
	return n


static func bench(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Bench")
	var wood = pick(rng, [C_WOOD, Color(0.62, 0.44, 0.28)])
	box(n, Vector3(1.5, 0.1, 0.45), Vector3(0, 0.45, 0), wood, Vector3.ZERO, 0.03)
	box(n, Vector3(1.5, 0.4, 0.08), Vector3(0, 0.68, -0.2), wood, Vector3.ZERO, 0.03)
	for x in [-0.6, 0.6]:
		box(n, Vector3(0.08, 0.45, 0.4), Vector3(x, 0.22, 0), C_DARK)
	MeshFactory.blob_shadow(n, 0.85, Vector3(0, 0.02, 0), 0.26, Vector2(1.2, 0.7))
	return n


static func bin(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Bin")
	var c = pick(rng, [C_GREEN, C_BLUE, C_GREY])
	cyl(n, 0.28, 0.8, Vector3(0, 0.4, 0), c)
	cyl(n, 0.31, 0.1, Vector3(0, 0.84, 0), C_DARK)
	MeshFactory.blob_shadow(n, 0.36, Vector3(0, 0.02, 0), 0.28)
	n.set_meta("fire_anchor", Vector3(0, 0.95, 0))
	n.set_meta("fire_size", 0.7)
	return n


static func mailbox(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Mailbox")
	cyl(n, 0.05, 0.9, Vector3(0, 0.45, 0), C_WOOD)
	box(n, Vector3(0.3, 0.24, 0.42), Vector3(0, 0.98, 0), pick(rng, [C_BLUE, C_RED, C_GREEN]), Vector3.ZERO, 0.06)
	return n


static func fence(parent: Node, pos: Vector3, length: float, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Fence")
	var c = pick(rng, [C_WHITE, C_WOOD, Color(0.85, 0.85, 0.88)])
	var count := int(length / 0.5)
	for i in range(count):
		box(n, Vector3(0.08, 0.7, 0.08), Vector3(i * 0.5, 0.35, 0), c)
	box(n, Vector3(length, 0.07, 0.05), Vector3(length * 0.5 - 0.25, 0.55, 0), c)
	box(n, Vector3(length, 0.07, 0.05), Vector3(length * 0.5 - 0.25, 0.3, 0), c)
	return n


static func traffic_light(parent: Node, pos: Vector3) -> Node3D:
	var n := root(parent, pos, "TrafficLight")
	cyl(n, 0.08, 3.0, Vector3(0, 1.5, 0), C_DARK)
	box(n, Vector3(0.28, 0.8, 0.28), Vector3(0, 3.1, 0), C_DARK, Vector3.ZERO, 0.06)
	sph(n, 0.09, Vector3(0, 3.35, 0.16), C_RED)
	sph(n, 0.09, Vector3(0, 3.1, 0.16), C_YELLOW)
	sph(n, 0.09, Vector3(0, 2.85, 0.16), C_GREEN)
	return n


# ----------------------------------------------------------------------
# buildings
# ----------------------------------------------------------------------

static func house(parent: Node, pos: Vector3, rng: RandomNumberGenerator, s: float = 1.0) -> Node3D:
	var n := root(parent, pos, "House")
	var wall = pick(rng, [C_CREAM, Color(0.98, 0.85, 0.72), Color(0.85, 0.92, 0.98),
		Color(0.95, 0.88, 0.95), Color(0.88, 0.95, 0.85)])
	var roof = pick(rng, [C_RED, C_ORANGE, Color(0.45, 0.35, 0.55), C_TEAL, Color(0.35, 0.45, 0.65)])
	var w := 3.4 * s
	var d := 3.0 * s
	var h := 2.4 * s
	box(n, Vector3(w, h, d), Vector3(0, h * 0.5, 0), wall, Vector3.ZERO, 0.12)
	# roof: two slanted slabs
	var roof_h := 1.1 * s
	for side in [1.0, -1.0]:
		var slab := box(n, Vector3(w + 0.4, 0.16, d * 0.72), Vector3(0, h + roof_h * 0.5, side * d * 0.26),
			roof, Vector3(side * 0.62, 0, 0), 0.05)
		slab.name = "Roof"
	box(n, Vector3(w + 0.3, 0.14, 0.2), Vector3(0, h + roof_h, 0), roof, Vector3.ZERO, 0.04)
	# door
	box(n, Vector3(0.7 * s, 1.3 * s, 0.1), Vector3(0.6 * s, 0.65 * s, d * 0.5 + 0.02),
		pick(rng, [C_BLUE, C_RED, C_GREEN, C_WOOD]), Vector3.ZERO, 0.04)
	sph(n, 0.05, Vector3(0.85 * s, 0.7 * s, d * 0.5 + 0.08), C_YELLOW)
	# windows
	for wx in [-0.9 * s, 0.0]:
		win(n, Vector3(0.62 * s, 0.62 * s, 0.08), Vector3(wx * s, 1.5 * s, d * 0.5 + 0.02))
		box(n, Vector3(0.72 * s, 0.08, 0.1), Vector3(wx * s, 1.16 * s, d * 0.5 + 0.03), C_WHITE)
	# side windows
	win(n, Vector3(0.08, 0.55 * s, 0.55 * s), Vector3(w * 0.5 + 0.02, 1.5 * s, 0))
	# chimney
	box(n, Vector3(0.4 * s, 0.9 * s, 0.4 * s), Vector3(-w * 0.3, h + roof_h * 0.8, -d * 0.2),
		Color(0.72, 0.42, 0.36), Vector3.ZERO, 0.05)
	# garden
	box(n, Vector3(w + 1.2, 0.08, 1.0), Vector3(0, 0.04, d * 0.5 + 0.6), Color(0.42, 0.72, 0.38), Vector3.ZERO, 0.03)
	MeshFactory.blob_shadow(n, w * 0.75, Vector3(0, 0.03, 0), 0.30, Vector2(1.1, 0.8))
	n.set_meta("fire_anchor", Vector3(0, h + roof_h * 0.6, d * 0.4))
	n.set_meta("fire_size", 1.0)
	return n


static func apartment(parent: Node, pos: Vector3, rng: RandomNumberGenerator, floors: int = 4) -> Node3D:
	var n := root(parent, pos, "Apartment")
	var wall = pick(rng, [Color(0.95, 0.90, 0.82), Color(0.88, 0.92, 0.98), Color(0.96, 0.86, 0.86),
		Color(0.86, 0.94, 0.90)])
	var w := 4.2
	var d := 3.4
	var fh := 1.5
	var h := fh * floors
	box(n, Vector3(w, h, d), Vector3(0, h * 0.5, 0), wall, Vector3.ZERO, 0.14)
	box(n, Vector3(w + 0.3, 0.2, d + 0.3), Vector3(0, h + 0.1, 0), pick(rng, [C_GREY, C_WHITE]), Vector3.ZERO, 0.06)
	# window grid on the front face
	for f in range(floors):
		for c in range(3):
			var wx := -w * 0.32 + c * w * 0.32
			win(n, Vector3(0.7, 0.8, 0.08), Vector3(wx, fh * (f + 0.55), d * 0.5 + 0.02))
			box(n, Vector3(0.8, 0.07, 0.1), Vector3(wx, fh * (f + 0.55) - 0.46, d * 0.5 + 0.03), C_WHITE)
	# balcony on some floors
	if rng.randf() < 0.6:
		var by := fh * rng.randi_range(1, floors - 1)
		box(n, Vector3(w * 0.8, 0.1, 0.7), Vector3(0, by, d * 0.5 + 0.35), C_WHITE, Vector3.ZERO, 0.03)
		box(n, Vector3(w * 0.8, 0.4, 0.06), Vector3(0, by + 0.25, d * 0.5 + 0.68), C_WHITE)
	# door
	box(n, Vector3(0.9, 1.3, 0.1), Vector3(0, 0.65, d * 0.5 + 0.02), pick(rng, [C_BLUE, C_RED, C_GREEN]), Vector3.ZERO, 0.04)
	MeshFactory.blob_shadow(n, w * 0.7, Vector3(0, 0.03, 0), 0.30, Vector2(1.1, 0.8))
	n.set_meta("fire_anchor", Vector3(0, h * 0.75, d * 0.5))
	n.set_meta("fire_size", 1.4)
	return n


static func shop(parent: Node, pos: Vector3, rng: RandomNumberGenerator, kind: int = 0) -> Node3D:
	var n := root(parent, pos, "Shop")
	var wall = pick(rng, [C_CREAM, Color(0.98, 0.90, 0.80), Color(0.90, 0.95, 0.99)])
	var awning: Color = [C_RED, C_TEAL, C_PINK, C_GREEN, C_ORANGE, C_PURPLE][kind % 6]
	var w := 3.8
	var d := 3.0
	var h := 2.8
	box(n, Vector3(w, h, d), Vector3(0, h * 0.5, 0), wall, Vector3.ZERO, 0.12)
	box(n, Vector3(w + 0.2, 0.22, d + 0.2), Vector3(0, h + 0.11, 0), C_WHITE, Vector3.ZERO, 0.06)
	# shop window
	win(n, Vector3(w * 0.62, 1.3, 0.08), Vector3(-w * 0.12, 1.3, d * 0.5 + 0.02))
	# door
	box(n, Vector3(0.8, 1.5, 0.1), Vector3(w * 0.32, 0.75, d * 0.5 + 0.02), C_GLASS, Vector3.ZERO, 0.04)
	# striped awning
	var stripes := 6
	for i in range(stripes):
		var col := awning if i % 2 == 0 else C_WHITE
		box(n, Vector3(w / stripes, 0.08, 1.0), Vector3(-w * 0.5 + w / stripes * (i + 0.5), h - 0.35, d * 0.5 + 0.45),
			col, Vector3(0.35, 0, 0), 0.02)
	# sign board
	box(n, Vector3(w * 0.8, 0.5, 0.12), Vector3(0, h + 0.45, d * 0.5), awning, Vector3.ZERO, 0.05)
	for i in range(3):
		sph(n, 0.09, Vector3(-0.5 + i * 0.5, h + 0.45, d * 0.5 + 0.09), C_WHITE)
	# outdoor seating
	if rng.randf() < 0.7:
		cyl(n, 0.3, 0.06, Vector3(-w * 0.5 - 0.7, 0.72, d * 0.5 + 0.5), C_WHITE)
		cyl(n, 0.05, 0.7, Vector3(-w * 0.5 - 0.7, 0.36, d * 0.5 + 0.5), C_DARK)
	MeshFactory.blob_shadow(n, w * 0.7, Vector3(0, 0.03, 0), 0.30, Vector2(1.1, 0.8))
	n.set_meta("fire_anchor", Vector3(0, h * 0.8, d * 0.5))
	n.set_meta("fire_size", 1.1)
	return n


static func skyscraper(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Skyscraper")
	var wall = pick(rng, [Color(0.72, 0.82, 0.95), Color(0.85, 0.88, 0.95), Color(0.70, 0.90, 0.88),
		Color(0.95, 0.85, 0.80)])
	var w := rng.randf_range(3.5, 5.0)
	var d := rng.randf_range(3.0, 4.0)
	var h := rng.randf_range(9.0, 16.0)
	box(n, Vector3(w, h, d), Vector3(0, h * 0.5, 0), wall, Vector3.ZERO, 0.16)
	var floors := int(h / 1.4)
	for f in range(floors):
		for c in range(3):
			if rng.randf() < 0.15:
				continue
			win(n, Vector3(0.6, 0.7, 0.08),
				Vector3(-w * 0.3 + c * w * 0.3, 1.0 + f * 1.4, d * 0.5 + 0.02))
	box(n, Vector3(w * 0.6, 0.3, d * 0.6), Vector3(0, h + 0.15, 0), C_GREY, Vector3.ZERO, 0.05)
	cyl(n, 0.05, 2.0, Vector3(0, h + 1.2, 0), C_GREY)
	sph(n, 0.12, Vector3(0, h + 2.2, 0), C_RED)
	MeshFactory.blob_shadow(n, w * 0.8, Vector3(0, 0.03, 0), 0.28, Vector2(1.1, 0.8))
	n.set_meta("fire_anchor", Vector3(0, h * 0.55, d * 0.5))
	n.set_meta("fire_size", 1.6)
	return n


static func warehouse(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Warehouse")
	var wall = pick(rng, [Color(0.80, 0.84, 0.88), Color(0.88, 0.82, 0.72), Color(0.75, 0.82, 0.85)])
	var w := 7.0
	var d := 5.0
	var h := 3.6
	box(n, Vector3(w, h, d), Vector3(0, h * 0.5, 0), wall, Vector3.ZERO, 0.1)
	# curved roof approximated with a wide flat slab + ridge
	box(n, Vector3(w + 0.4, 0.25, d + 0.4), Vector3(0, h + 0.12, 0), C_GREY, Vector3.ZERO, 0.08)
	# roller door
	box(n, Vector3(2.6, 2.4, 0.12), Vector3(0, 1.2, d * 0.5 + 0.02), Color(0.70, 0.74, 0.80), Vector3.ZERO, 0.04)
	for i in range(6):
		box(n, Vector3(2.6, 0.05, 0.14), Vector3(0, 0.3 + i * 0.4, d * 0.5 + 0.04), C_DARK)
	# strip windows
	for i in range(4):
		win(n, Vector3(0.8, 0.5, 0.08), Vector3(-w * 0.35 + i * w * 0.23, h - 0.7, d * 0.5 + 0.02))
	MeshFactory.blob_shadow(n, w * 0.7, Vector3(0, 0.03, 0), 0.28, Vector2(1.2, 0.8))
	n.set_meta("fire_anchor", Vector3(0, h * 0.7, d * 0.5))
	n.set_meta("fire_size", 1.5)
	return n


static func fire_station(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "FireStation")
	var w := 8.0
	var d := 5.0
	var h := 3.8
	box(n, Vector3(w, h, d), Vector3(0, h * 0.5, 0), Color(0.95, 0.94, 0.90), Vector3.ZERO, 0.12)
	box(n, Vector3(w + 0.4, 0.3, d + 0.4), Vector3(0, h + 0.15, 0), C_RED, Vector3.ZERO, 0.08)
	# garage doors
	for i in range(2):
		var gx := -w * 0.24 + i * w * 0.48
		box(n, Vector3(2.8, 2.8, 0.14), Vector3(gx, 1.4, d * 0.5 + 0.02), C_RED, Vector3.ZERO, 0.05)
		for k in range(7):
			box(n, Vector3(2.8, 0.06, 0.16), Vector3(gx, 0.25 + k * 0.4, d * 0.5 + 0.04), C_WHITE)
	# sign
	box(n, Vector3(w * 0.7, 0.7, 0.14), Vector3(0, h + 0.7, d * 0.5), C_RED, Vector3.ZERO, 0.06)
	for i in range(5):
		sph(n, 0.1, Vector3(-1.2 + i * 0.6, h + 0.7, d * 0.5 + 0.1), C_YELLOW)
	# training tower
	box(n, Vector3(1.6, 5.0, 1.6), Vector3(w * 0.5 + 1.2, 2.5, -d * 0.2), Color(0.90, 0.88, 0.84), Vector3.ZERO, 0.08)
	for i in range(3):
		win(n, Vector3(0.5, 0.5, 0.08), Vector3(w * 0.5 + 1.2, 1.4 + i * 1.4, -d * 0.2 + 0.82))
	MeshFactory.blob_shadow(n, w * 0.7, Vector3(0, 0.03, 0), 0.30, Vector2(1.2, 0.8))
	n.set_meta("fire_anchor", Vector3(0, h * 0.8, d * 0.5))
	n.set_meta("fire_size", 1.2)
	return n


# ----------------------------------------------------------------------
# vehicles
# ----------------------------------------------------------------------

static func car(parent: Node, pos: Vector3, color: Color, rng: RandomNumberGenerator,
		dirty: bool = false) -> Node3D:
	var n := root(parent, pos, "Car")
	var body_col := color
	var body_mat: StandardMaterial3D
	if dirty:
		body_col = color.lerp(Color(0.45, 0.40, 0.32), 0.65)
		body_mat = MeshFactory.plastic_unique(body_col, 0.85)
		n.set_meta("wash_mats", [body_mat])
		n.set_meta("clean_colour", color)
	else:
		body_mat = MeshFactory.plastic(body_col, 0.42)
	MeshFactory.rbox(n, Vector3(2.4, 0.6, 1.3), 0.22, body_mat, Vector3(0, 0.55, 0))
	MeshFactory.rbox(n, Vector3(1.3, 0.55, 1.2), 0.2, body_mat, Vector3(-0.15, 1.05, 0))
	win(n, Vector3(1.1, 0.4, 1.24), Vector3(-0.15, 1.08, 0))
	for x in [0.75, -0.75]:
		for z in [0.62, -0.62]:
			cyl(n, 0.32, 0.2, Vector3(x, 0.32, z), C_DARK, Vector3(PI * 0.5, 0, 0))
			cyl(n, 0.14, 0.22, Vector3(x, 0.32, z), C_GREY, Vector3(PI * 0.5, 0, 0))
	sph(n, 0.1, Vector3(1.2, 0.6, 0.42), C_YELLOW)
	sph(n, 0.1, Vector3(1.2, 0.6, -0.42), C_YELLOW)
	MeshFactory.blob_shadow(n, 1.4, Vector3(0, 0.02, 0), 0.3, Vector2(1.2, 0.7))
	if dirty:
		var it := WashableCar.new()
		it.setup_car(n, color, rng)
		n.add_child(it)
	n.set_meta("fire_anchor", Vector3(0, 1.1, 0))
	n.set_meta("fire_size", 0.8)
	return n


static func bus(parent: Node, pos: Vector3, color: Color) -> Node3D:
	var n := root(parent, pos, "Bus")
	box(n, Vector3(5.0, 1.9, 1.6), Vector3(0, 1.25, 0), color, Vector3.ZERO, 0.25)
	for i in range(4):
		win(n, Vector3(0.8, 0.7, 1.64), Vector3(-1.6 + i * 1.1, 1.6, 0))
	box(n, Vector3(5.0, 0.2, 1.5), Vector3(0, 2.25, 0), C_WHITE, Vector3.ZERO, 0.05)
	for x in [1.6, -1.6]:
		for z in [0.7, -0.7]:
			cyl(n, 0.42, 0.24, Vector3(x, 0.42, z), C_DARK, Vector3(PI * 0.5, 0, 0))
	MeshFactory.blob_shadow(n, 2.6, Vector3(0, 0.02, 0), 0.3, Vector2(1.3, 0.7))
	return n


static func truck_van(parent: Node, pos: Vector3, color: Color) -> Node3D:
	var n := root(parent, pos, "Van")
	box(n, Vector3(3.4, 1.5, 1.5), Vector3(-0.3, 1.05, 0), color, Vector3.ZERO, 0.2)
	box(n, Vector3(1.2, 1.1, 1.45), Vector3(1.5, 0.85, 0), color, Vector3.ZERO, 0.2)
	win(n, Vector3(0.1, 0.5, 1.2), Vector3(2.1, 1.0, 0))
	for x in [1.4, -1.1]:
		for z in [0.68, -0.68]:
			cyl(n, 0.34, 0.22, Vector3(x, 0.34, z), C_DARK, Vector3(PI * 0.5, 0, 0))
	MeshFactory.blob_shadow(n, 1.9, Vector3(0, 0.02, 0), 0.3, Vector2(1.2, 0.7))
	return n


# ----------------------------------------------------------------------
# people and animals
# ----------------------------------------------------------------------

static func person(parent: Node, pos: Vector3, rng: RandomNumberGenerator, kind: int = 0) -> Node3D:
	var n := root(parent, pos, "Person")
	var shirt := bright(rng)
	var trousers = pick(rng, [C_BLUE, C_DARK, Color(0.35, 0.35, 0.45), C_WOOD])
	var skin: Color = pick(rng, C_SKIN)
	var h := rng.randf_range(0.9, 1.15)
	# legs
	for z in [0.11, -0.11]:
		cyl(n, 0.075, 0.45 * h, Vector3(0, 0.22 * h, z), trousers)
	# body
	MeshFactory.add(n, MeshFactory.capsule(0.17, 0.5 * h, 10), MeshFactory.plastic(shirt, 0.5),
		Vector3(0, 0.72 * h, 0))
	# arms
	for z in [0.21, -0.21]:
		cyl(n, 0.055, 0.4 * h, Vector3(0, 0.75 * h, z), shirt, Vector3(0.25 * (1 if z > 0 else -1), 0, 0))
	# head
	sph(n, 0.16, Vector3(0, 1.12 * h, 0), skin)
	# hair / hat
	if kind == 1:
		cyl(n, 0.2, 0.06, Vector3(0, 1.2 * h, 0), bright(rng))
		sph(n, 0.14, Vector3(0, 1.24 * h, 0), bright(rng), Vector3(1, 0.6, 1))
	else:
		sph(n, 0.165, Vector3(0, 1.16 * h, -0.02), pick(rng, [C_DARK, C_WOOD, C_YELLOW, Color(0.4, 0.3, 0.2)]),
			Vector3(1, 0.7, 1))
	MeshFactory.blob_shadow(n, 0.35, Vector3(0, 0.02, 0), 0.28, Vector2(1.0, 0.7))
	return n


static func duck(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Duck")
	var body := C_YELLOW if rng.randf() < 0.7 else C_WHITE
	sph(n, 0.24, Vector3(0, 0.24, 0), body, Vector3(1.25, 0.9, 1.0))
	sph(n, 0.15, Vector3(0.2, 0.44, 0), body)
	cyl(n, 0.06, 0.16, Vector3(0.34, 0.42, 0), C_ORANGE, Vector3(0, 0, PI * 0.5), 0.02)
	sph(n, 0.03, Vector3(0.24, 0.49, 0.07), C_DARK)
	sph(n, 0.03, Vector3(0.24, 0.49, -0.07), C_DARK)
	var it := DuckProp.new()
	it.setup(n, rng)
	n.add_child(it)
	return n


static func dog(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Dog")
	var c = pick(rng, [C_WOOD, Color(0.95, 0.92, 0.85), Color(0.35, 0.30, 0.28), C_ORANGE])
	sph(n, 0.2, Vector3(0, 0.3, 0), c, Vector3(1.5, 0.9, 0.9))
	sph(n, 0.15, Vector3(0.32, 0.45, 0), c)
	cyl(n, 0.05, 0.16, Vector3(0.46, 0.42, 0), c, Vector3(0, 0, PI * 0.5), 0.02)
	for x in [0.2, -0.2]:
		for z in [0.1, -0.1]:
			cyl(n, 0.045, 0.22, Vector3(x, 0.11, z), c)
	cyl(n, 0.04, 0.25, Vector3(-0.3, 0.42, 0), c, Vector3(0, 0, -0.7))
	return n


static func cat(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Cat")
	var c = pick(rng, [Color(0.95, 0.70, 0.35), C_GREY, C_DARK, C_WHITE])
	sph(n, 0.15, Vector3(0, 0.2, 0), c, Vector3(1.4, 0.9, 0.9))
	sph(n, 0.11, Vector3(0.2, 0.3, 0), c)
	for z in [0.06, -0.06]:
		cyl(n, 0.03, 0.1, Vector3(0.2, 0.4, z), c, Vector3(0, 0, 0.2), 0.0)
	cyl(n, 0.03, 0.3, Vector3(-0.22, 0.28, 0), c, Vector3(0, 0, -0.9))
	return n


static func bird(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Bird")
	var c = pick(rng, [C_WHITE, C_GREY, C_BLUE, C_RED])
	sph(n, 0.1, Vector3.ZERO, c, Vector3(1.4, 0.9, 0.9))
	sph(n, 0.07, Vector3(0.13, 0.06, 0), c)
	for z in [0.1, -0.1]:
		box(n, Vector3(0.16, 0.02, 0.14), Vector3(0, 0.02, z), c, Vector3(0, 0, 0.3))
	return n


static func cow(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Cow")
	sph(n, 0.35, Vector3(0, 0.55, 0), C_WHITE, Vector3(1.5, 0.9, 0.9))
	sph(n, 0.2, Vector3(0.5, 0.7, 0), C_WHITE)
	sph(n, 0.12, Vector3(0.05, 0.75, 0.2), C_DARK, Vector3(1.2, 0.8, 0.6))
	sph(n, 0.1, Vector3(-0.2, 0.5, -0.22), C_DARK, Vector3(1.2, 0.8, 0.6))
	for x in [0.28, -0.28]:
		for z in [0.16, -0.16]:
			cyl(n, 0.07, 0.4, Vector3(x, 0.2, z), C_WHITE)
	return n


static func sheep(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Sheep")
	sph(n, 0.28, Vector3(0, 0.42, 0), Color(0.97, 0.97, 0.95), Vector3(1.3, 1.0, 1.0))
	sph(n, 0.13, Vector3(0.3, 0.5, 0), C_DARK)
	for x in [0.18, -0.18]:
		for z in [0.12, -0.12]:
			cyl(n, 0.05, 0.24, Vector3(x, 0.12, z), C_DARK)
	return n


static func giraffe(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Giraffe")
	var c := Color(0.95, 0.78, 0.35)
	for x in [0.2, -0.2]:
		for z in [0.14, -0.14]:
			cyl(n, 0.06, 1.1, Vector3(x, 0.55, z), c)
	sph(n, 0.3, Vector3(0, 1.25, 0), c, Vector3(1.5, 0.9, 0.9))
	cyl(n, 0.09, 1.1, Vector3(0.42, 1.85, 0), c, Vector3(0, 0, -0.25))
	sph(n, 0.16, Vector3(0.55, 2.4, 0), c)
	for i in range(4):
		sph(n, 0.07, Vector3(-0.2 + i * 0.2, 1.3 + (i % 2) * 0.15, 0.24), Color(0.72, 0.50, 0.22))
	return n


static func elephant(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Elephant")
	var c := Color(0.62, 0.66, 0.74)
	sph(n, 0.45, Vector3(0, 0.7, 0), c, Vector3(1.3, 1.0, 1.0))
	sph(n, 0.3, Vector3(0.5, 0.85, 0), c)
	cyl(n, 0.08, 0.5, Vector3(0.72, 0.55, 0), c, Vector3(0, 0, 0.5), 0.05)
	for z in [0.28, -0.28]:
		sph(n, 0.2, Vector3(0.42, 0.95, z), c, Vector3(0.4, 1.0, 0.8))
	for x in [0.25, -0.25]:
		for z in [0.2, -0.2]:
			cyl(n, 0.11, 0.45, Vector3(x, 0.22, z), c)
	return n


static func penguin(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Penguin")
	sph(n, 0.22, Vector3(0, 0.3, 0), C_DARK, Vector3(0.9, 1.3, 0.9))
	sph(n, 0.16, Vector3(0, 0.3, 0.08), C_WHITE, Vector3(0.8, 1.1, 0.6))
	sph(n, 0.13, Vector3(0, 0.62, 0), C_DARK)
	cyl(n, 0.04, 0.12, Vector3(0.13, 0.6, 0), C_ORANGE, Vector3(0, 0, PI * 0.5), 0.01)
	return n


static func zebra(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Zebra")
	sph(n, 0.3, Vector3(0, 0.6, 0), C_WHITE, Vector3(1.5, 0.9, 0.9))
	sph(n, 0.16, Vector3(0.45, 0.75, 0), C_WHITE)
	for i in range(4):
		box(n, Vector3(0.08, 0.5, 0.62), Vector3(-0.25 + i * 0.18, 0.62, 0), C_DARK)
	for x in [0.22, -0.22]:
		for z in [0.14, -0.14]:
			cyl(n, 0.06, 0.45, Vector3(x, 0.22, z), C_WHITE)
	return n


# ----------------------------------------------------------------------
# playground / park
# ----------------------------------------------------------------------

static func swing(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Swing")
	var c := bright(rng)
	for z in [0.9, -0.9]:
		cyl(n, 0.07, 2.2, Vector3(0, 1.1, z), c, Vector3(0.12 * (1 if z > 0 else -1), 0, 0))
	cyl(n, 0.07, 1.9, Vector3(0, 2.2, 0), c, Vector3(PI * 0.5, 0, 0))
	for z in [0.35, -0.35]:
		cyl(n, 0.02, 1.2, Vector3(0, 1.6, z), C_GREY)
	box(n, Vector3(0.4, 0.06, 0.7), Vector3(0, 1.0, 0), C_RED, Vector3.ZERO, 0.03)
	return n


static func slide(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Slide")
	var c := bright(rng)
	box(n, Vector3(0.9, 1.6, 0.9), Vector3(0, 0.8, 0), c, Vector3.ZERO, 0.08)
	box(n, Vector3(0.9, 0.1, 0.9), Vector3(0, 1.65, 0), C_YELLOW, Vector3.ZERO, 0.04)
	var ramp := box(n, Vector3(2.2, 0.1, 0.8), Vector3(1.4, 0.85, 0), C_YELLOW, Vector3(0, 0, -0.55), 0.04)
	ramp.name = "Ramp"
	for z in [0.42, -0.42]:
		box(n, Vector3(2.2, 0.18, 0.06), Vector3(1.4, 1.0, z), c, Vector3(0, 0, -0.55))
	return n


static func pond(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Pond")
	var water := MeshFactory.add(n, MeshFactory.cylinder(2.6, 0.06, 20),
		MeshFactory.flat(Color(0.35, 0.68, 0.95), 0.85), Vector3(0, 0.05, 0), Vector3.ZERO,
		Vector3(1.0, 1.0, 0.62))
	water.name = "PondWater"
	cyl(n, 2.75, 0.12, Vector3(0, 0.02, 0), Color(0.55, 0.72, 0.45), Vector3.ZERO)
	n.scale = Vector3(1, 1, 0.62)
	return n


static func beach_ball(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "BeachBall")
	var it := BeachBall.new()
	it.setup(n, rng)
	n.add_child(it)
	return n


static func picnic_table(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "PicnicTable")
	box(n, Vector3(1.6, 0.1, 0.8), Vector3(0, 0.7, 0), C_WOOD, Vector3.ZERO, 0.03)
	for z in [0.55, -0.55]:
		box(n, Vector3(1.6, 0.08, 0.3), Vector3(0, 0.45, z), C_WOOD, Vector3.ZERO, 0.03)
	for x in [0.6, -0.6]:
		box(n, Vector3(0.1, 0.7, 0.9), Vector3(x, 0.35, 0), C_WOOD)
	return n


# ----------------------------------------------------------------------
# construction / industry / harbour / farm
# ----------------------------------------------------------------------

static func crane(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Crane")
	var c := C_YELLOW
	box(n, Vector3(1.2, 0.4, 1.2), Vector3(0, 0.2, 0), C_DARK, Vector3.ZERO, 0.05)
	box(n, Vector3(0.5, 6.0, 0.5), Vector3(0, 3.2, 0), c, Vector3.ZERO, 0.06)
	box(n, Vector3(5.0, 0.35, 0.35), Vector3(1.6, 6.2, 0), c, Vector3.ZERO, 0.05)
	box(n, Vector3(1.6, 0.3, 0.3), Vector3(-1.2, 6.2, 0), c, Vector3.ZERO, 0.05)
	cyl(n, 0.03, 2.0, Vector3(3.6, 5.2, 0), C_DARK)
	box(n, Vector3(0.5, 0.4, 0.5), Vector3(3.6, 4.1, 0), C_GREY, Vector3.ZERO, 0.04)
	box(n, Vector3(1.0, 0.8, 1.0), Vector3(0, 6.6, 0), C_ORANGE, Vector3.ZERO, 0.08)
	return n


static func excavator(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Excavator")
	var c := C_YELLOW
	box(n, Vector3(2.0, 0.5, 1.2), Vector3(0, 0.35, 0), C_DARK, Vector3.ZERO, 0.1)
	for x in [0.6, -0.6]:
		cyl(n, 0.3, 1.3, Vector3(x, 0.3, 0), C_DARK, Vector3(PI * 0.5, 0, 0))
	box(n, Vector3(1.2, 0.9, 1.1), Vector3(-0.2, 1.0, 0), c, Vector3.ZERO, 0.12)
	box(n, Vector3(0.7, 0.7, 0.9), Vector3(0.4, 1.35, 0), C_GLASS, Vector3.ZERO, 0.1)
	box(n, Vector3(1.6, 0.22, 0.22), Vector3(1.2, 1.5, 0), c, Vector3(0, 0, -0.5))
	box(n, Vector3(1.2, 0.2, 0.2), Vector3(2.1, 1.0, 0), c, Vector3(0, 0, 0.7))
	box(n, Vector3(0.5, 0.5, 0.7), Vector3(2.5, 0.6, 0), C_GREY, Vector3.ZERO, 0.06)
	return n


static func cement_mixer(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Mixer")
	box(n, Vector3(2.6, 0.5, 1.2), Vector3(0, 0.5, 0), C_GREY, Vector3.ZERO, 0.1)
	box(n, Vector3(1.0, 1.0, 1.1), Vector3(1.0, 1.2, 0), C_WHITE, Vector3.ZERO, 0.12)
	cyl(n, 0.6, 1.4, Vector3(-0.6, 1.35, 0), C_ORANGE, Vector3(0, 0, PI * 0.5), 0.35)
	for x in [0.8, -0.8]:
		for z in [0.6, -0.6]:
			cyl(n, 0.32, 0.2, Vector3(x, 0.32, z), C_DARK, Vector3(PI * 0.5, 0, 0))
	return n


static func boat(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Boat")
	var c := bright(rng)
	box(n, Vector3(3.0, 0.7, 1.3), Vector3(0, 0.35, 0), c, Vector3.ZERO, 0.3)
	box(n, Vector3(1.4, 0.8, 1.1), Vector3(-0.3, 1.0, 0), C_WHITE, Vector3.ZERO, 0.15)
	win(n, Vector3(1.0, 0.4, 1.14), Vector3(-0.3, 1.1, 0))
	cyl(n, 0.05, 1.6, Vector3(0.6, 1.6, 0), C_GREY)
	box(n, Vector3(0.7, 0.5, 0.05), Vector3(0.9, 2.1, 0), C_RED)
	MeshFactory.blob_shadow(n, 1.6, Vector3(0, 0.02, 0), 0.26, Vector2(1.2, 0.7))
	n.set_meta("fire_anchor", Vector3(0, 1.4, 0))
	n.set_meta("fire_size", 0.8)
	return n


static func lighthouse(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Lighthouse")
	cyl(n, 1.0, 5.0, Vector3(0, 2.5, 0), C_WHITE, Vector3.ZERO, 0.7)
	for i in range(3):
		cyl(n, 0.95 - i * 0.1, 0.5, Vector3(0, 1.0 + i * 1.5, 0), C_RED, Vector3.ZERO, 0.9 - i * 0.1)
	cyl(n, 0.55, 0.7, Vector3(0, 5.3, 0), C_DARK)
	var lamp := MeshFactory.add(n, MeshFactory.sphere(0.4, 12, 8), MeshFactory.lamp_mat(),
		Vector3(0, 5.3, 0))
	lamp.name = "Lamp"
	cyl(n, 0.6, 0.2, Vector3(0, 5.75, 0), C_RED, Vector3.ZERO, 0.1)
	return n


static func container(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Container")
	var c := bright(rng)
	box(n, Vector3(4.0, 1.6, 1.6), Vector3(0, 0.8, 0), c, Vector3.ZERO, 0.06)
	for i in range(9):
		box(n, Vector3(0.08, 1.5, 1.64), Vector3(-1.8 + i * 0.45, 0.8, 0), c.darkened(0.12))
	MeshFactory.blob_shadow(n, 2.1, Vector3(0, 0.02, 0), 0.28, Vector2(1.2, 0.7))
	n.set_meta("fire_anchor", Vector3(0, 1.7, 0))
	n.set_meta("fire_size", 1.0)
	return n


static func barn(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Barn")
	var c := C_RED
	box(n, Vector3(5.0, 3.0, 4.0), Vector3(0, 1.5, 0), c, Vector3.ZERO, 0.1)
	for side in [1.0, -1.0]:
		box(n, Vector3(5.4, 0.16, 2.6), Vector3(0, 3.6, side * 1.0), Color(0.55, 0.25, 0.22),
			Vector3(side * 0.7, 0, 0), 0.05)
	box(n, Vector3(1.8, 2.0, 0.12), Vector3(0, 1.0, 2.02), C_WHITE, Vector3.ZERO, 0.04)
	box(n, Vector3(0.12, 2.0, 0.14), Vector3(0, 1.0, 2.06), c)
	box(n, Vector3(1.8, 0.12, 0.14), Vector3(0, 1.6, 2.06), c)
	n.set_meta("fire_anchor", Vector3(0, 3.2, 1.6))
	n.set_meta("fire_size", 1.3)
	return n


static func haystack(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Haystack")
	cyl(n, 0.9, 1.2, Vector3(0, 0.6, 0), Color(0.90, 0.78, 0.35), Vector3.ZERO, 0.5)
	cyl(n, 0.5, 0.6, Vector3(0, 1.4, 0), Color(0.88, 0.75, 0.32), Vector3.ZERO, 0.1)
	n.set_meta("fire_anchor", Vector3(0, 1.2, 0))
	n.set_meta("fire_size", 1.0)
	return n


static func windmill(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Windmill")
	cyl(n, 0.9, 4.0, Vector3(0, 2.0, 0), C_WHITE, Vector3.ZERO, 0.5)
	cyl(n, 1.0, 0.4, Vector3(0, 4.1, 0), C_RED, Vector3.ZERO, 0.2)
	var hub := Node3D.new()
	hub.position = Vector3(0, 3.6, 1.0)
	hub.name = "Hub"
	n.add_child(hub)
	for i in range(4):
		var blade := box(hub, Vector3(0.25, 2.2, 0.06), Vector3(0, 1.1, 0), C_WHITE, Vector3.ZERO, 0.03)
		blade.rotation.z = i * PI * 0.5
		blade.position = Vector3(sin(i * PI * 0.5) * 1.1, cos(i * PI * 0.5) * 1.1, 0)
	sph(hub, 0.18, Vector3.ZERO, C_DARK)
	n.set_meta("spin_node", hub)
	return n


static func tractor(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Tractor")
	var c := C_GREEN
	box(n, Vector3(1.8, 0.8, 1.1), Vector3(0, 0.75, 0), c, Vector3.ZERO, 0.15)
	box(n, Vector3(0.9, 0.9, 1.0), Vector3(-0.3, 1.4, 0), c, Vector3.ZERO, 0.12)
	win(n, Vector3(0.7, 0.5, 1.04), Vector3(-0.3, 1.45, 0))
	cyl(n, 0.55, 0.3, Vector3(-0.5, 0.55, 0.6), C_DARK, Vector3(PI * 0.5, 0, 0))
	cyl(n, 0.55, 0.3, Vector3(-0.5, 0.55, -0.6), C_DARK, Vector3(PI * 0.5, 0, 0))
	cyl(n, 0.32, 0.24, Vector3(0.7, 0.32, 0.55), C_DARK, Vector3(PI * 0.5, 0, 0))
	cyl(n, 0.32, 0.24, Vector3(0.7, 0.32, -0.55), C_DARK, Vector3(PI * 0.5, 0, 0))
	cyl(n, 0.08, 0.7, Vector3(0.6, 1.3, 0), C_DARK)
	return n


static func factory(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Factory")
	var wall = pick(rng, [Color(0.82, 0.80, 0.78), Color(0.78, 0.84, 0.86), Color(0.88, 0.84, 0.76)])
	box(n, Vector3(8.0, 4.0, 5.0), Vector3(0, 2.0, 0), wall, Vector3.ZERO, 0.1)
	box(n, Vector3(8.4, 0.3, 5.4), Vector3(0, 4.15, 0), C_GREY, Vector3.ZERO, 0.06)
	for i in range(3):
		cyl(n, 0.35, 2.5, Vector3(-2.5 + i * 2.5, 5.3, -1.0), Color(0.80, 0.60, 0.55))
		cyl(n, 0.4, 0.2, Vector3(-2.5 + i * 2.5, 6.6, -1.0), C_DARK)
	for i in range(4):
		win(n, Vector3(1.0, 0.8, 0.08), Vector3(-3.0 + i * 2.0, 2.8, 2.52))
	box(n, Vector3(2.0, 2.2, 0.12), Vector3(2.6, 1.1, 2.52), C_DARK, Vector3.ZERO, 0.04)
	# colourful pipes
	for i in range(3):
		cyl(n, 0.14, 3.0, Vector3(-3.6, 1.5 + i * 0.5, 2.7), bright(rng), Vector3(0, 0, PI * 0.5))
	n.set_meta("fire_anchor", Vector3(0, 3.4, 2.4))
	n.set_meta("fire_size", 1.5)
	return n


static func pipes(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Pipes")
	for i in range(3):
		cyl(n, 0.18, 3.2, Vector3(0, 0.3 + i * 0.45, 0), bright(rng), Vector3(0, 0, PI * 0.5))
	for x in [-1.4, 1.4]:
		box(n, Vector3(0.2, 1.6, 0.8), Vector3(x, 0.8, 0), C_GREY, Vector3.ZERO, 0.04)
	return n


static func enclosure(parent: Node, pos: Vector3, rng: RandomNumberGenerator) -> Node3D:
	var n := root(parent, pos, "Enclosure")
	var c = pick(rng, [C_WOOD, C_GREY, C_GREEN])
	for i in range(9):
		box(n, Vector3(0.1, 1.0, 0.1), Vector3(-2.0 + i * 0.5, 0.5, 0), c)
	box(n, Vector3(4.2, 0.08, 0.08), Vector3(0, 0.9, 0), c)
	box(n, Vector3(4.2, 0.08, 0.08), Vector3(0, 0.5, 0), c)
	return n
