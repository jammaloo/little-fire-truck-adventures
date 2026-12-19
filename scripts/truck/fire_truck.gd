class_name FireTruck
extends Node3D
## Player fire engine: driving, reversing, animated U-turns, turbo, and all the
## buttons. There is no way to crash, stall or damage the truck.

const BASE_SPEED := 7.0
const ACCEL := 6.5
const DECEL := 9.0
const BRAKE_DECEL := 16.0
const TURBO_MULT := 1.8
const REVERSE_MULT := 0.55
const REVERSE_TIME := 1.5
const UTURN_TIME := 1.15

const COLOURS := [
	{"name": "Red", "color": Color(0.88, 0.16, 0.12), "rainbow": false},
	{"name": "Blue", "color": Color(0.13, 0.38, 0.85), "rainbow": false},
	{"name": "Yellow", "color": Color(0.96, 0.76, 0.12), "rainbow": false},
	{"name": "Green", "color": Color(0.20, 0.70, 0.32), "rainbow": false},
	{"name": "Orange", "color": Color(0.96, 0.52, 0.12), "rainbow": false},
	{"name": "Pink", "color": Color(0.95, 0.45, 0.70), "rainbow": false},
	{"name": "Purple", "color": Color(0.55, 0.32, 0.85), "rainbow": false},
	{"name": "White", "color": Color(0.95, 0.95, 0.96), "rainbow": false},
	{"name": "Rainbow", "color": Color(1, 1, 1), "rainbow": true},
]

var speed := 0.0
var facing := 1
var yaw := 0.0
var lights_on := false
var siren_on := false
var bubble_mode := false
var turbo := false
var braking := false
var reversing := false

var visuals: FireTruckVisuals
var cannon: WaterCannon
var ladder: LadderController

var _reverse_timer := 0.0
var _uturn_t := -1.0
var _uturn_from := 0.0
var _uturn_cooldown := 0.0
var _accel_value := 0.0
var _prev_speed := 0.0
var _colour_index := 0
var _engine_player: AudioStreamPlayer
var _water_player: AudioStreamPlayer
var _siren_player: AudioStreamPlayer
var _beep_timer := 0.0
var _honk_cooldown := 0.0
var _honk_bounce := 0.0

# automated-test hooks (unused during normal play)
var test_mode := false
var test_aim := Vector2.ZERO
var test_drive := 0.0


func _ready() -> void:
	add_to_group("player_truck")
	visuals = FireTruckVisuals.new()
	visuals.name = "Visuals"
	add_child(visuals)
	# mounted on the visual root so they turn with the truck, but the cannon
	# overrides its own global rotation every frame to aim in screen space
	cannon = WaterCannon.new()
	cannon.name = "Cannon"
	visuals.add_child(cannon)
	ladder = LadderController.new()
	ladder.name = "Ladder"
	visuals.add_child(ladder)
	cannon.water = Game.water
	cannon.is_bubble = bubble_mode
	_apply_colour(0)


func _physics_process(delta: float) -> void:
	if Game.is_paused:
		return
	_honk_cooldown = maxf(0.0, _honk_cooldown - delta)
	_uturn_cooldown = maxf(0.0, _uturn_cooldown - delta)
	_handle_buttons()
	if _uturn_t >= 0.0:
		_update_uturn(delta)
	else:
		_drive(delta)
	_update_audio(delta)
	_update_visuals(delta)


# ----------------------------------------------------------------------
# input
# ----------------------------------------------------------------------

func _handle_buttons() -> void:
	if Input.is_action_just_pressed("ladder"):
		ladder.toggle()
	if Input.is_action_just_pressed("horn") and _honk_cooldown <= 0.0:
		_honk_cooldown = 0.25
		_honk_bounce = 1.0
		Audio.play("horn", -3.0, randf_range(0.97, 1.03))
		get_tree().call_group("pedestrians", "on_horn", global_position)
	if Input.is_action_just_pressed("siren"):
		siren_on = not siren_on
		Audio.play("click", -6.0)
		get_tree().call_group("traffic", "on_siren", siren_on)
		get_tree().call_group("pedestrians", "on_siren", siren_on)
	if Input.is_action_just_pressed("lights"):
		lights_on = not lights_on
		Audio.play("click", -6.0, 1.3)
	if Input.is_action_just_pressed("bell"):
		Audio.play("bell", -5.0, randf_range(0.98, 1.02))
		get_tree().call_group("pedestrians", "on_bell", global_position)
	if Input.is_action_just_pressed("bubble"):
		bubble_mode = not bubble_mode
		cannon.is_bubble = bubble_mode
		Audio.play("pop", -4.0, 1.0 if bubble_mode else 0.8)
	if Input.is_action_just_pressed("colour_next"):
		_cycle_colour(1)
	if Input.is_action_just_pressed("colour_prev"):
		_cycle_colour(-1)


func _cycle_colour(dir: int) -> void:
	_colour_index = wrapi(_colour_index + dir, 0, COLOURS.size())
	_apply_colour(_colour_index)
	Audio.play("click", -3.0, 1.4)
	Audio.play("pop", -8.0, 1.6)


func _apply_colour(i: int) -> void:
	var c: Dictionary = COLOURS[i]
	visuals.set_colour(c["color"], c["rainbow"])


# ----------------------------------------------------------------------
# driving
# ----------------------------------------------------------------------

func _drive(delta: float) -> void:
	var input := test_drive if test_mode else InputManager.get_drive_axis()
	turbo = Input.is_action_pressed("turbo") and not Input.is_action_pressed("brake")
	braking = Input.is_action_pressed("brake")

	var max_speed := BASE_SPEED * Settings.drive_speed
	if turbo:
		max_speed *= TURBO_MULT

	var target := input * max_speed
	var opposing := input * float(facing) < -0.05
	if opposing:
		target *= REVERSE_MULT
	if braking:
		target = 0.0

	var rate := ACCEL
	if absf(target) < absf(speed):
		rate = DECEL
	if braking:
		rate = BRAKE_DECEL
	speed = move_toward(speed, target, rate * delta)

	# sustained reversing turns into a cute U-turn
	if opposing and speed * float(facing) < -0.25 and absf(input) > 0.35:
		_reverse_timer += delta
		if _reverse_timer >= REVERSE_TIME and _uturn_cooldown <= 0.0:
			_start_uturn()
	else:
		_reverse_timer = maxf(0.0, _reverse_timer - delta * 2.5)

	reversing = speed * float(facing) < -0.2
	position.x += speed * delta

	_accel_value = (speed - _prev_speed) / maxf(delta, 0.0001)
	_prev_speed = speed


func _start_uturn() -> void:
	_uturn_t = 0.0
	_uturn_from = yaw
	_reverse_timer = 0.0
	speed = 0.0
	_prev_speed = 0.0
	Audio.play("whistle", -7.0)


func _update_uturn(delta: float) -> void:
	_uturn_t += delta / UTURN_TIME
	var k := clampf(_uturn_t, 0.0, 1.0)
	var e := k * k * (3.0 - 2.0 * k)
	yaw = _uturn_from + PI * e
	position.z = sin(k * PI) * 1.1
	position.y = sin(k * PI) * 0.16
	reversing = false
	braking = false
	if k >= 1.0:
		facing = -facing
		yaw = 0.0 if facing > 0 else PI
		position.z = 0.0
		position.y = 0.0
		_uturn_t = -1.0
		_uturn_cooldown = 1.5
		speed = 0.0
		_prev_speed = 0.0
		Audio.play("click", -8.0, 0.8)


# ----------------------------------------------------------------------
# presentation
# ----------------------------------------------------------------------

func _update_visuals(delta: float) -> void:
	visuals.rotation.y = yaw
	_honk_bounce = maxf(0.0, _honk_bounce - delta * 3.0)
	if _honk_bounce > 0.0 and visuals.body_pivot:
		visuals.body_pivot.position.y += sin(_honk_bounce * PI) * 0.05
	visuals.animate(delta, speed, _accel_value, braking, reversing,
		lights_on, siren_on, turbo)
	ladder.update_ladder(delta)

	var cam := get_viewport().get_camera_3d()
	if cam:
		var stick := test_aim if test_mode else InputManager.get_aim_vector()
		if not test_mode and stick == Vector2.ZERO and InputManager.mouse_aim_active():
			# mouse aiming: point from the cannon towards the cursor
			var origin := cam.unproject_position(cannon.global_position)
			stick = InputManager.get_mouse_aim(origin)
		cannon.update_aim(delta, stick, cam, Settings.aim_assist)
		cannon.emit(delta)


func _update_audio(delta: float) -> void:
	if _engine_player == null:
		_engine_player = Audio.get_loop("engine", "SFX", -60.0)
		_water_player = Audio.get_loop("water", "SFX", -60.0)
		_siren_player = Audio.get_loop("siren", "Siren", -60.0)
	if _engine_player == null:
		return

	var ratio := clampf(absf(speed) / (BASE_SPEED * TURBO_MULT), 0.0, 1.0)
	_engine_player.volume_db = lerpf(-22.0, -9.0, ratio)
	_engine_player.pitch_scale = 0.75 + ratio * 0.75 + (0.12 if turbo else 0.0)

	var spraying: bool = cannon.spraying
	if _water_player:
		_water_player.volume_db = -9.0 if spraying else -60.0
		_water_player.pitch_scale = 1.25 if cannon.is_bubble else 1.0
	if _siren_player:
		_siren_player.volume_db = -11.0 if siren_on else -60.0

	# reversing beep
	if reversing:
		_beep_timer -= delta
		if _beep_timer <= 0.0:
			_beep_timer = 0.55
			Audio.play("beep", -14.0, 1.0)
	else:
		_beep_timer = 0.0


func speed_ratio() -> float:
	return clampf(absf(speed) / BASE_SPEED, 0.0, 2.0)


func is_turning() -> bool:
	return _uturn_t >= 0.0
