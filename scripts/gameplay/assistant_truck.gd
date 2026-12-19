class_name AssistantTruck
extends Node3D
## A friendly second fire engine that turns up when the player drives past an
## emergency. It is never a punishment - it just helps, celebrates and leaves.

enum State { APPROACH, SPRAY, LEAVE }

var fire: FireController
var state := State.APPROACH
var visuals: FireTruckVisuals

var _speed := 0.0
var _stop_x := 0.0
var _t := 0.0
var _spray_t := 0.0
var _nozzle: Marker3D
var _dir := 1.0
var _leave_timer := 0.0


func setup(p_fire: FireController) -> void:
	fire = p_fire


func _ready() -> void:
	add_to_group("traffic")
	visuals = FireTruckVisuals.new()
	add_child(visuals)
	visuals.set_colour(Color(0.95, 0.55, 0.12))
	_nozzle = Marker3D.new()
	_nozzle.position = Vector3(1.2, 3.3, 0)
	add_child(_nozzle)

	var fx := fire.global_position.x if is_instance_valid(fire) else global_position.x
	_dir = 1.0
	position = Vector3(fx - 30.0, 0.0, 0.0)
	_stop_x = fx - 7.0
	rotation.y = 0.0
	Audio.play_at("siren", global_position, -16.0, 1.0)


func _process(delta: float) -> void:
	_t += delta
	match state:
		State.APPROACH:
			_speed = move_toward(_speed, 7.0, delta * 6.0)
			position.x += _speed * delta
			if position.x >= _stop_x:
				position.x = _stop_x
				state = State.SPRAY
				_speed = 0.0
		State.SPRAY:
			_speed = move_toward(_speed, 0.0, delta * 10.0)
			_spray(delta)
			if not is_instance_valid(fire) or fire.is_cleared or fire.remaining_flames() == 0:
				_leave_timer += delta
				if _leave_timer > 1.6:
					state = State.LEAVE
			elif _t > 26.0:
				state = State.LEAVE
		State.LEAVE:
			_speed = move_toward(_speed, 8.0, delta * 4.0)
			position.x += _speed * delta * _dir
			if absf(position.x - _stop_x) > 40.0:
				queue_free()
				return

	if visuals:
		visuals.animate(delta, _speed, 0.0, false, false, true, state == State.APPROACH, false)


func _spray(delta: float) -> void:
	if not is_instance_valid(fire):
		return
	_spray_t += delta
	var target := fire.nearest_flame_position()
	var origin := _nozzle.global_position
	var to := target - origin
	var dir := to.normalized() + Vector3.UP * 0.22
	dir = dir.normalized()
	if Game.water:
		Game.water.emit_stream(origin, dir, delta, false, 0.8)
	# actually put the fire out, a little slower than the player
	for f in fire.flames:
		if is_instance_valid(f) and not f.out:
			if f.global_position.distance_to(target) < 2.5:
				f.add_wetness(delta * 0.20)
	if _spray_t > 0.6 and randf() < delta * 2.0:
		Audio.play_at("splash", target, -18.0, randf_range(0.9, 1.2))
