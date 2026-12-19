extends Node
## Registers every named input action at runtime so the mapping lives in one
## readable place (and can be remapped without touching project.godot).
## Autoloaded as `InputManager`; it is listed first so actions exist before any
## other script's _ready() runs.
##
## DualShock 4 (Godot/SDL standard layout):
##   buttons 0=Cross 1=Circle 2=Square 3=Triangle 4=Share 5=PS 6=Options
##           7=L3 8=R3 9=L1 10=R1 11..14=D-pad up/down/left/right
##   axes    0=left stick X  1=left stick Y  2=right stick X  3=right stick Y
##           4=L2 trigger    5=R2 trigger

const JOY_CROSS := JOY_BUTTON_A
const JOY_CIRCLE := JOY_BUTTON_B
const JOY_SQUARE := JOY_BUTTON_X
const JOY_TRIANGLE := JOY_BUTTON_Y
const JOY_OPTIONS := JOY_BUTTON_START
const JOY_L1 := JOY_BUTTON_LEFT_SHOULDER
const JOY_R1 := JOY_BUTTON_RIGHT_SHOULDER
const JOY_DPAD_UP := JOY_BUTTON_DPAD_UP
const JOY_DPAD_DOWN := JOY_BUTTON_DPAD_DOWN
const JOY_DPAD_LEFT := JOY_BUTTON_DPAD_LEFT
const JOY_DPAD_RIGHT := JOY_BUTTON_DPAD_RIGHT

const AXIS_LX := JOY_AXIS_LEFT_X
const AXIS_LY := JOY_AXIS_LEFT_Y
const AXIS_RX := JOY_AXIS_RIGHT_X
const AXIS_RY := JOY_AXIS_RIGHT_Y
const AXIS_L2 := JOY_AXIS_TRIGGER_LEFT
const AXIS_R2 := JOY_AXIS_TRIGGER_RIGHT

var _actions_ready := false

# --- mouse aiming -------------------------------------------------------
# Once the mouse is used it takes over aiming from the right stick; pushing
# the stick hands control straight back. The hose runs while the mouse is
# moving or the left button is held, so it never sprays forever unattended.
var mouse_mode := false
var _mouse_last_moved := -100000
var _mouse_travel := 0.0
var _mouse_screen := Vector2(-1, -1)
var _lmb := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	register_actions()
	# Keep working if a controller is plugged in later.
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_mouse_screen = event.position
		# ignore tiny jitter (and the event fired when the window appears under
		# the cursor) so the hose does not start spraying on its own
		_mouse_travel += event.relative.length()
		_mouse_last_moved = Time.get_ticks_msec()
		if _mouse_travel > 30.0:
			mouse_mode = true
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_lmb = event.pressed
			if event.pressed:
				mouse_mode = true
				_mouse_travel = 0.0
				_mouse_last_moved = Time.get_ticks_msec()


func mouse_aim_active() -> bool:
	if not mouse_mode:
		return false
	if _lmb:
		return true
	return (Time.get_ticks_msec() - _mouse_last_moved) < 3000


## Direction from a screen point to the cursor, in the same convention as the
## stick: +x right, +y up.
func get_mouse_aim(screen_origin: Vector2) -> Vector2:
	var m := _mouse_screen if _mouse_screen.x >= 0.0 else get_viewport().get_mouse_position()
	var d := Vector2(m.x - screen_origin.x, -(m.y - screen_origin.y))
	if d.length() < 16.0:
		return Vector2.ZERO
	return d.normalized()


func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	# Nothing to rebuild: actions are device-agnostic (-1 = all devices).
	pass


func register_actions() -> void:
	if _actions_ready:
		return
	_actions_ready = true

	# ---- driving -------------------------------------------------------
	_axis_action("drive_left", AXIS_LX, -1.0, [KEY_A, KEY_LEFT])
	_axis_action("drive_right", AXIS_LX, 1.0, [KEY_D, KEY_RIGHT])

	# ---- water cannon aim (right stick) --------------------------------
	_axis_action("aim_left", AXIS_RX, -1.0, [KEY_J])
	_axis_action("aim_right", AXIS_RX, 1.0, [KEY_L])
	_axis_action("aim_up", AXIS_RY, -1.0, [KEY_I])
	_axis_action("aim_down", AXIS_RY, 1.0, [KEY_K])

	# ---- truck features ------------------------------------------------
	_button_action("ladder", JOY_CROSS, [KEY_SPACE])
	_button_action("horn", JOY_CIRCLE, [KEY_H])
	_button_action("siren", JOY_SQUARE, [KEY_Y])
	_button_action("lights", JOY_TRIANGLE, [KEY_G])
	_button_action("bell", JOY_L1, [KEY_B])
	_button_action("bubble", JOY_R1, [KEY_N])
	_axis_action("brake", AXIS_L2, 1.0, [KEY_SHIFT])
	_axis_action("turbo", AXIS_R2, 1.0, [KEY_T])

	# ---- camera / paint ------------------------------------------------
	_button_action("zoom_in", JOY_DPAD_UP, [KEY_E])
	_button_action("zoom_out", JOY_DPAD_DOWN, [KEY_Q])
	_button_action("colour_prev", JOY_DPAD_LEFT, [KEY_Z])
	_button_action("colour_next", JOY_DPAD_RIGHT, [KEY_X])

	# ---- system --------------------------------------------------------
	_button_action("pause", JOY_OPTIONS, [KEY_ESCAPE, KEY_P])

	# ---- menu navigation (mirror the built-in ui_* actions) ------------
	_ensure_ui_action("ui_up", JOY_DPAD_UP, AXIS_LY, -1.0, [KEY_UP, KEY_W])
	_ensure_ui_action("ui_down", JOY_DPAD_DOWN, AXIS_LY, 1.0, [KEY_DOWN, KEY_S])
	_ensure_ui_action("ui_left", JOY_DPAD_LEFT, AXIS_LX, -1.0, [KEY_LEFT, KEY_A])
	_ensure_ui_action("ui_right", JOY_DPAD_RIGHT, AXIS_LX, 1.0, [KEY_RIGHT, KEY_D])
	_ensure_ui_accept()


# ----------------------------------------------------------------------
# helpers
# ----------------------------------------------------------------------

func _new_action(name: String, deadzone: float = 0.2) -> void:
	if InputMap.has_action(name):
		InputMap.erase_action(name)
	InputMap.add_action(name, deadzone)


func _button_action(name: String, joy_button: int, keys: Array) -> void:
	_new_action(name, 0.2)
	var ev := InputEventJoypadButton.new()
	ev.button_index = joy_button
	ev.device = -1
	InputMap.action_add_event(name, ev)
	for k in keys:
		var ke := InputEventKey.new()
		ke.physical_keycode = k
		ke.device = -1
		InputMap.action_add_event(name, ke)


func _axis_action(name: String, axis: int, value: float, keys: Array) -> void:
	_new_action(name, 0.2)
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	ev.device = -1
	InputMap.action_add_event(name, ev)
	for k in keys:
		var ke := InputEventKey.new()
		ke.physical_keycode = k
		ke.device = -1
		InputMap.action_add_event(name, ke)


func _ensure_ui_action(name: String, joy_button: int, axis: int, axis_value: float, keys: Array) -> void:
	if not InputMap.has_action(name):
		InputMap.add_action(name, 0.3)
	var jb := InputEventJoypadButton.new()
	jb.button_index = joy_button
	jb.device = -1
	InputMap.action_add_event(name, jb)
	var jm := InputEventJoypadMotion.new()
	jm.axis = axis
	jm.axis_value = axis_value
	jm.device = -1
	InputMap.action_add_event(name, jm)
	for k in keys:
		var ke := InputEventKey.new()
		ke.physical_keycode = k
		ke.device = -1
		InputMap.action_add_event(name, ke)


func _ensure_ui_accept() -> void:
	if not InputMap.has_action("ui_accept"):
		InputMap.add_action("ui_accept", 0.3)
	for b in [JOY_CROSS, JOY_CIRCLE]:
		var jb := InputEventJoypadButton.new()
		jb.button_index = b
		jb.device = -1
		InputMap.action_add_event("ui_accept", jb)
	for k in [KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]:
		var ke := InputEventKey.new()
		ke.physical_keycode = k
		ke.device = -1
		InputMap.action_add_event("ui_accept", ke)


# ----------------------------------------------------------------------
# polled values (dead zone + sensitivity applied here, once)
# ----------------------------------------------------------------------

func get_drive_axis() -> float:
	var v := Input.get_axis("drive_left", "drive_right")
	return _shape(v)


func get_aim_vector() -> Vector2:
	# Screen space: +x right, +y up.
	var v := Vector2(
		Input.get_axis("aim_left", "aim_right"),
		-Input.get_axis("aim_up", "aim_down")
	)
	if v.length() > Settings.deadzone:
		mouse_mode = false   # the stick wins as soon as it is used
		_mouse_travel = 0.0
	if v.length() < Settings.deadzone:
		return Vector2.ZERO
	var shaped := _shape_vector(v)
	return shaped


func _shape(v: float) -> float:
	var dz: float = Settings.deadzone
	var a := absf(v)
	if a <= dz:
		return 0.0
	var t := (a - dz) / (1.0 - dz)
	t = t * t * (3.0 - 2.0 * t)  # smoothstep for gentle low-speed control
	return signf(v) * t * Settings.sensitivity


func _shape_vector(v: Vector2) -> Vector2:
	var dz: float = Settings.deadzone
	var l := v.length()
	if l <= dz:
		return Vector2.ZERO
	var t := (l - dz) / (1.0 - dz)
	t = clampf(t, 0.0, 1.0)
	t = t * t * (3.0 - 2.0 * t)
	return v.normalized() * t * Settings.sensitivity


func any_gameplay_input() -> bool:
	for a in ["drive_left", "drive_right", "aim_left", "aim_right", "aim_up", "aim_down",
			"ladder", "horn", "siren", "lights", "bell", "bubble", "turbo", "brake"]:
		if Input.is_action_pressed(a):
			return true
	return mouse_mode
