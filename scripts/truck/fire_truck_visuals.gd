class_name FireTruckVisuals
extends Node3D
## Builds the whole fire engine out of procedural primitives and animates it.
## Facing +X. Origin sits on the road surface between the axles.
##
## The cab is a real shell (lower body + pillars + glass) so the little
## firefighter inside is actually visible through the windows.

const WHEEL_R := 0.62
const WHEEL_W := 0.46
const FRONT_AXLE := 1.9
const REAR_AXLES := [-0.55, -2.15]
const TRACK := 1.03

var body_mat: StandardMaterial3D
var body_pivot: Node3D
var wheels: Array[Node3D] = []
var brake_mat: StandardMaterial3D
var reverse_mat: StandardMaterial3D
var head_mat: StandardMaterial3D
var beacon_red_mat: StandardMaterial3D
var beacon_blue_mat: StandardMaterial3D
var beacon_red: Node3D
var beacon_blue: Node3D
var firefighter: Node3D

var _t := 0.0
var _spin := 0.0
var _colour := Color(0.88, 0.16, 0.12)
var _rainbow := false
var _hue := 0.0
var _lights_on := false
var _night := false


func _ready() -> void:
	build()


func build() -> void:
	body_mat = MeshFactory.plastic_unique(_colour, 0.26, 0.05)
	var white := MeshFactory.plastic(Color(0.96, 0.96, 0.97), 0.3)
	var silver := MeshFactory.plastic(Color(0.80, 0.82, 0.86), 0.2, 0.85)
	var dark := MeshFactory.plastic(Color(0.15, 0.16, 0.19), 0.55)
	var tyre := MeshFactory.plastic(Color(0.09, 0.09, 0.11), 0.8)
	var glass := MeshFactory.glass(Color(0.66, 0.88, 1.0, 0.16))
	var gold := MeshFactory.plastic(Color(0.96, 0.79, 0.26), 0.22, 0.75)

	body_pivot = Node3D.new()
	body_pivot.name = "BodyPivot"
	add_child(body_pivot)
	var b := body_pivot

	# ---- chassis -------------------------------------------------------
	MeshFactory.rbox(b, Vector3(5.7, 0.3, 1.8), 0.1, dark, Vector3(0, 0.8, 0))

	# ---- rear equipment body ------------------------------------------
	MeshFactory.rbox(b, Vector3(3.5, 1.5, 2.2), 0.22, body_mat, Vector3(-1.05, 1.7, 0), Vector3.ZERO, 5)
	MeshFactory.rbox(b, Vector3(3.4, 0.14, 2.1), 0.06, white, Vector3(-1.05, 2.52, 0))

	# ---- cab: lower body ----------------------------------------------
	MeshFactory.rbox(b, Vector3(2.0, 1.12, 2.2), 0.24, body_mat, Vector3(1.6, 1.5, 0), Vector3.ZERO, 5)
	# cab floor / interior
	MeshFactory.add(b, MeshFactory.box(Vector3(1.9, 0.08, 2.0)), dark, Vector3(1.6, 2.04, 0))
	# seat
	MeshFactory.rbox(b, Vector3(0.5, 0.5, 0.5), 0.1, MeshFactory.plastic(Color(0.25, 0.28, 0.38)),
		Vector3(1.15, 2.3, 0.35))

	# ---- cab: pillars and glass ---------------------------------------
	for x in [0.68, 2.52]:
		for z in [1.04, -1.04]:
			MeshFactory.rbox(b, Vector3(0.16, 0.9, 0.16), 0.05, body_mat, Vector3(x, 2.45, z))
	# side windows
	for z in [1.07, -1.07]:
		MeshFactory.add(b, MeshFactory.box(Vector3(1.68, 0.78, 0.05)), glass, Vector3(1.6, 2.45, z))
	# windscreen (slightly raked)
	MeshFactory.add(b, MeshFactory.box(Vector3(0.05, 0.82, 1.94)), glass,
		Vector3(2.62, 2.45, 0), Vector3(0, 0, -0.1))
	# rear cab window
	MeshFactory.add(b, MeshFactory.box(Vector3(0.05, 0.7, 1.7)), glass, Vector3(0.58, 2.45, 0))
	# cab roof
	MeshFactory.rbox(b, Vector3(2.12, 0.2, 2.26), 0.08, body_mat, Vector3(1.6, 2.95, 0))

	# ---- hood and front end -------------------------------------------
	MeshFactory.rbox(b, Vector3(0.5, 0.82, 2.06), 0.18, body_mat, Vector3(2.84, 1.36, 0), Vector3.ZERO, 4)
	MeshFactory.rbox(b, Vector3(0.1, 0.46, 1.28), 0.04, silver, Vector3(3.08, 1.38, 0))
	for i in range(4):
		MeshFactory.add(b, MeshFactory.box(Vector3(0.05, 0.05, 1.18)), dark,
			Vector3(3.13, 1.2 + i * 0.11, 0))
	MeshFactory.rbox(b, Vector3(0.3, 0.34, 2.28), 0.12, silver, Vector3(3.04, 0.82, 0))
	MeshFactory.rbox(b, Vector3(0.26, 0.24, 2.05), 0.1, silver, Vector3(-2.87, 0.8, 0))

	head_mat = _emissive(Color(1.0, 0.95, 0.78), 0.7)
	for z in [0.74, -0.74]:
		MeshFactory.add(b, MeshFactory.sphere(0.19, 12, 8), head_mat, Vector3(3.0, 1.52, z))
		MeshFactory.add(b, MeshFactory.cylinder(0.22, 0.1, 12), silver,
			Vector3(2.96, 1.52, z), Vector3(0, 0, PI * 0.5))

	# ---- side detailing ------------------------------------------------
	for side in [1.0, -1.0]:
		var z: float = 1.11 * side
		# white stripes
		MeshFactory.add(b, MeshFactory.box(Vector3(3.4, 0.15, 0.04)), white, Vector3(-1.05, 1.35, z))
		MeshFactory.add(b, MeshFactory.box(Vector3(1.9, 0.11, 0.04)), white, Vector3(1.6, 1.18, z))
		# silver lockers
		MeshFactory.rbox(b, Vector3(0.9, 0.5, 0.08), 0.04, silver, Vector3(-1.85, 1.1, z))
		MeshFactory.rbox(b, Vector3(0.9, 0.5, 0.08), 0.04, silver, Vector3(-0.75, 1.1, z))
		MeshFactory.add(b, MeshFactory.box(Vector3(0.84, 0.05, 0.05)), dark, Vector3(-1.85, 1.1, z + 0.05 * side))
		MeshFactory.add(b, MeshFactory.box(Vector3(0.84, 0.05, 0.05)), dark, Vector3(-0.75, 1.1, z + 0.05 * side))
		# rolled hose on the side
		MeshFactory.add(b, MeshFactory.torus(0.17, 0.34, 16, 8), white,
			Vector3(-2.55, 1.9, z + 0.05 * side), Vector3(PI * 0.5, 0, 0), Vector3(1, 0.55, 1))
		MeshFactory.add(b, MeshFactory.cylinder(0.1, 0.1, 10), body_mat,
			Vector3(-2.55, 1.9, z + 0.05 * side), Vector3(PI * 0.5, 0, 0))
		# door badge + handle
		MeshFactory.add(b, MeshFactory.cylinder(0.16, 0.04, 12), gold,
			Vector3(1.55, 1.62, z + 0.02 * side), Vector3(PI * 0.5, 0, 0))
		MeshFactory.add(b, MeshFactory.box(Vector3(0.2, 0.05, 0.05)), silver,
			Vector3(1.1, 1.55, z + 0.03 * side))
		# mirror
		MeshFactory.add(b, MeshFactory.cylinder(0.03, 0.36, 6), dark,
			Vector3(2.45, 2.72, z + 0.18 * side), Vector3(PI * 0.5, 0, 0))
		MeshFactory.rbox(b, Vector3(0.07, 0.3, 0.17), 0.03, dark,
			Vector3(2.45, 2.72, z + 0.38 * side))

	# ---- rear lights ---------------------------------------------------
	brake_mat = _emissive(Color(1.0, 0.15, 0.1), 0.4)
	reverse_mat = _emissive(Color(1.0, 1.0, 0.95), 0.0)
	for z in [0.76, -0.76]:
		MeshFactory.add(b, MeshFactory.box(Vector3(0.07, 0.24, 0.28)), brake_mat, Vector3(-2.83, 1.6, z))
		MeshFactory.add(b, MeshFactory.box(Vector3(0.07, 0.18, 0.24)), reverse_mat, Vector3(-2.83, 1.28, z))

	# ---- roof light bar ------------------------------------------------
	MeshFactory.rbox(b, Vector3(0.46, 0.14, 1.5), 0.05, dark, Vector3(2.25, 3.1, 0))
	beacon_red_mat = _emissive(Color(1.0, 0.12, 0.1), 1.2)
	beacon_blue_mat = _emissive(Color(0.15, 0.45, 1.0), 1.2)
	beacon_red = Node3D.new()
	beacon_red.position = Vector3(2.25, 3.24, -0.4)
	b.add_child(beacon_red)
	MeshFactory.rbox(beacon_red, Vector3(0.4, 0.22, 0.58), 0.09, beacon_red_mat, Vector3.ZERO)
	beacon_blue = Node3D.new()
	beacon_blue.position = Vector3(2.25, 3.24, 0.4)
	b.add_child(beacon_blue)
	MeshFactory.rbox(beacon_blue, Vector3(0.4, 0.22, 0.58), 0.09, beacon_blue_mat, Vector3.ZERO)

	# ---- bell ----------------------------------------------------------
	MeshFactory.add(b, MeshFactory.sphere(0.12, 12, 8), gold, Vector3(2.5, 2.86, 0.78))
	MeshFactory.add(b, MeshFactory.cylinder(0.045, 0.14, 8), silver, Vector3(2.5, 2.98, 0.78))

	# ---- firefighter in the cab ---------------------------------------
	firefighter = Node3D.new()
	firefighter.position = Vector3(1.62, 2.06, 0.34)
	b.add_child(firefighter)
	var skin := MeshFactory.plastic(Color(0.98, 0.80, 0.66), 0.5)
	var navy := MeshFactory.plastic(Color(0.16, 0.22, 0.42), 0.5)
	var helmet := MeshFactory.plastic(Color(0.98, 0.80, 0.15), 0.28)
	MeshFactory.add(firefighter, MeshFactory.capsule(0.17, 0.46, 10), navy, Vector3(0, 0.3, 0))
	MeshFactory.add(firefighter, MeshFactory.sphere(0.15, 12, 8), skin, Vector3(0, 0.66, 0))
	MeshFactory.add(firefighter, MeshFactory.sphere(0.18, 12, 8), helmet, Vector3(0, 0.75, 0),
		Vector3.ZERO, Vector3(1, 0.75, 1))
	MeshFactory.add(firefighter, MeshFactory.cylinder(0.23, 0.05, 12), helmet, Vector3(0, 0.68, 0.02))
	for z in [0.1, -0.1]:
		MeshFactory.add(firefighter, MeshFactory.sphere(0.035, 8, 6),
			MeshFactory.plastic(Color(0.2, 0.2, 0.25)), Vector3(0.13, 0.66, z))
	# waving arm
	var arm := Node3D.new()
	arm.position = Vector3(0, 0.42, 0.2)
	firefighter.add_child(arm)
	MeshFactory.add(arm, MeshFactory.capsule(0.05, 0.34, 8), navy, Vector3(0, 0.16, 0))
	arm.name = "Arm"

	# ---- wheels --------------------------------------------------------
	_build_wheel(Vector3(FRONT_AXLE, WHEEL_R, TRACK), tyre)
	_build_wheel(Vector3(FRONT_AXLE, WHEEL_R, -TRACK), tyre)
	for ax in REAR_AXLES:
		_build_wheel(Vector3(ax, WHEEL_R, TRACK), tyre)
		_build_wheel(Vector3(ax, WHEEL_R, -TRACK), tyre)

	# ---- wheel arches --------------------------------------------------
	for x in [FRONT_AXLE] + REAR_AXLES:
		for side in [1.0, -1.0]:
			MeshFactory.add(b, MeshFactory.torus(0.66, 0.78, 20, 8), body_mat,
				Vector3(x, WHEEL_R, 1.24 * side), Vector3(PI * 0.5, 0, 0), Vector3(1, 0.3, 1))

	# ---- contact shadow ------------------------------------------------
	MeshFactory.blob_shadow(self, 2.7, Vector3(-0.15, 0.03, 0), 0.36, Vector2(1.3, 0.6))


func _build_wheel(pos: Vector3, tyre: Material) -> void:
	var pivot := Node3D.new()
	pivot.position = pos
	add_child(pivot)
	wheels.append(pivot)
	var hub := MeshFactory.plastic(Color(0.82, 0.84, 0.88), 0.22, 0.8)
	MeshFactory.add(pivot, MeshFactory.cylinder(WHEEL_R, WHEEL_W, 18), tyre,
		Vector3.ZERO, Vector3(PI * 0.5, 0, 0))
	MeshFactory.add(pivot, MeshFactory.cylinder(WHEEL_R * 0.5, WHEEL_W + 0.04, 14), hub,
		Vector3.ZERO, Vector3(PI * 0.5, 0, 0))
	MeshFactory.add(pivot, MeshFactory.cylinder(WHEEL_R * 0.18, WHEEL_W + 0.1, 8),
		MeshFactory.plastic(Color(0.55, 0.57, 0.62), 0.3, 0.7), Vector3.ZERO, Vector3(PI * 0.5, 0, 0))


func _emissive(c: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	m.roughness = 0.25
	return m


# ----------------------------------------------------------------------
# colour
# ----------------------------------------------------------------------

func set_colour(c: Color, rainbow: bool = false) -> void:
	_colour = c
	_rainbow = rainbow
	if body_mat:
		body_mat.albedo_color = c


func get_colour() -> Color:
	return _colour


# ----------------------------------------------------------------------
# animation
# ----------------------------------------------------------------------

func animate(delta: float, speed: float, accel: float, braking: bool, reversing: bool,
		lights_on: bool, siren_on: bool, turbo: bool) -> void:
	_t += delta
	_lights_on = lights_on

	_spin -= speed * delta / WHEEL_R
	for w in wheels:
		w.rotation.z = _spin

	var target_pitch := clampf(-accel * 0.012, -0.07, 0.07)
	var bob := sin(_t * 9.0) * 0.012 * clampf(absf(speed) / 4.0, 0.0, 1.0)
	if absf(speed) < 0.15:
		bob += sin(_t * 42.0) * 0.004 + sin(_t * 31.0) * 0.003
	if turbo:
		bob += sin(_t * 60.0) * 0.006
	body_pivot.rotation.z = lerpf(body_pivot.rotation.z, target_pitch, clampf(delta * 8.0, 0.0, 1.0))
	body_pivot.position.y = lerpf(body_pivot.position.y, bob, clampf(delta * 10.0, 0.0, 1.0))

	brake_mat.emission_energy_multiplier = 2.4 if braking else 0.4
	reverse_mat.emission_energy_multiplier = 2.2 if reversing else 0.0
	head_mat.emission_energy_multiplier = 1.8 if (_night or lights_on) else 0.55

	var flash := 0.5 + 0.5 * sin(_t * (6.0 if not Settings.reduced_flashing else 2.5))
	if lights_on or siren_on:
		beacon_red_mat.emission_energy_multiplier = 0.4 + 2.8 * flash
		beacon_blue_mat.emission_energy_multiplier = 0.4 + 2.8 * (1.0 - flash)
		beacon_red.rotation.y = _t * 5.0
		beacon_blue.rotation.y = -_t * 5.0
	else:
		beacon_red_mat.emission_energy_multiplier = 0.25
		beacon_blue_mat.emission_energy_multiplier = 0.25

	if _rainbow:
		_hue = fmod(_hue + delta * 0.25, 1.0)
		body_mat.albedo_color = Color.from_hsv(_hue, 0.75, 1.0)

	if firefighter:
		var arm := firefighter.get_node_or_null("Arm")
		if arm:
			arm.rotation.z = (-2.2 + sin(_t * 7.0) * 0.5) if siren_on else -0.2
		firefighter.rotation.z = sin(_t * 3.0) * 0.04 if siren_on else 0.0


func set_night(n: bool) -> void:
	_night = n
