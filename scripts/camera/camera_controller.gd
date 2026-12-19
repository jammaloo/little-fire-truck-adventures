class_name CameraController
extends Camera3D
## Fixed-angle orthographic "toy playset" camera. It never rotates, follows the
## truck smoothly with gentle look-ahead, and zooms with the D-pad.

const OFFSET := Vector3(0.0, 8.6, 18.0)
const FOCUS_Y := 2.2
const MIN_SIZE := 11.0
const MAX_SIZE := 27.0
const DEFAULT_SIZE := 19.0

var target: Node3D
var base_size := DEFAULT_SIZE

var _size := DEFAULT_SIZE
var _size_target := DEFAULT_SIZE
var _focus_x := 0.0
var _lookahead := 0.0
var _initialised := false


func _ready() -> void:
	projection = Camera3D.PROJECTION_ORTHOGONAL
	keep_aspect = Camera3D.KEEP_HEIGHT
	near = 0.1
	far = 400.0
	base_size = DEFAULT_SIZE * Settings.camera_zoom
	_size = base_size
	_size_target = base_size


func snap_to_target() -> void:
	if target == null:
		return
	_focus_x = target.position.x
	_lookahead = 0.0
	_apply()
	_initialised = true


func _process(delta: float) -> void:
	if target == null:
		return
	if not _initialised:
		snap_to_target()
		return

	var spd := 0.0
	if target is FireTruck:
		spd = (target as FireTruck).speed
	_lookahead = lerpf(_lookahead, clampf(spd * 0.75, -3.5, 3.5), clampf(delta * 2.0, 0.0, 1.0))
	_focus_x = lerpf(_focus_x, target.position.x + _lookahead, clampf(delta * 4.5, 0.0, 1.0))

	if Input.is_action_pressed("zoom_in"):
		_size_target -= delta * 9.0
	if Input.is_action_pressed("zoom_out"):
		_size_target += delta * 9.0
	_size_target = clampf(_size_target, MIN_SIZE, MAX_SIZE)
	_size = lerpf(_size, _size_target, clampf(delta * 6.0, 0.0, 1.0))
	size = _size
	_apply()


func _apply() -> void:
	var focus := Vector3(_focus_x, FOCUS_Y, 0.0)
	global_position = focus + OFFSET
	look_at(focus, Vector3.UP)


func set_zoom_multiplier(m: float) -> void:
	base_size = DEFAULT_SIZE * m
	_size_target = clampf(base_size, MIN_SIZE, MAX_SIZE)
