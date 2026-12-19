class_name LadderController
extends Node3D
## Telescoping roof ladder. Cross toggles it; it animates smoothly and never
## interferes with driving or the water cannon.

const STOWED_YAW := 0.0
const RAISED_ANGLE := 0.85      # radians the ladder lifts
const SLIDE_DISTANCE := 2.3     # how far the inner section telescopes

var extended := false
var t := 0.0                    # 0 stowed .. 1 fully extended

var _pivot: Node3D
var _slide: Node3D
var _sound_played := false


func _ready() -> void:
	position = Vector3(-2.2, 2.6, 0)
	_build()


func _build() -> void:
	var silver := MeshFactory.plastic(Color(0.80, 0.82, 0.86), 0.25, 0.8)
	var dark := MeshFactory.plastic(Color(0.25, 0.26, 0.30), 0.5)

	_pivot = Node3D.new()
	add_child(_pivot)

	# outer (fixed) section
	for z in [0.32, -0.32]:
		MeshFactory.add(_pivot, MeshFactory.box(Vector3(2.7, 0.09, 0.09)), silver,
			Vector3(1.35, 0.05, z))
	for i in range(7):
		MeshFactory.add(_pivot, MeshFactory.box(Vector3(0.07, 0.06, 0.64)), silver,
			Vector3(0.2 + i * 0.4, 0.05, 0))
	# mounting feet
	MeshFactory.add(_pivot, MeshFactory.box(Vector3(0.3, 0.12, 0.8)), dark, Vector3(0.1, -0.02, 0))

	# inner (sliding) section
	_slide = Node3D.new()
	_pivot.add_child(_slide)
	for z in [0.24, -0.24]:
		MeshFactory.add(_slide, MeshFactory.box(Vector3(2.5, 0.07, 0.07)), silver,
			Vector3(1.25, 0.12, z))
	for i in range(6):
		MeshFactory.add(_slide, MeshFactory.box(Vector3(0.06, 0.05, 0.48)), silver,
			Vector3(0.25 + i * 0.42, 0.12, 0))
	# little hook on the tip
	MeshFactory.add(_slide, MeshFactory.box(Vector3(0.12, 0.22, 0.5)), dark, Vector3(2.5, 0.2, 0))


func toggle() -> void:
	extended = not extended
	Audio.play("servo", -6.0, 1.0 if extended else 0.85)


func set_extended(v: bool) -> void:
	if extended != v:
		toggle()


func update_ladder(delta: float) -> void:
	var target := 1.0 if extended else 0.0
	if absf(t - target) < 0.001:
		return
	t = move_toward(t, target, delta * 0.9)
	var e := t * t * (3.0 - 2.0 * t)
	_pivot.rotation.z = e * RAISED_ANGLE
	_slide.position.x = e * SLIDE_DISTANCE
	_slide.position.y = e * 0.06
