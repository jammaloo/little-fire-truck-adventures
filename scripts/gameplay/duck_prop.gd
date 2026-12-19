class_name DuckProp
extends WaterInteractive
## Part of the water-interaction family (see WaterInteractive).


var _t := 0.0
var _happy := 0.0
var _dir := 1.0
var _home := Vector3.ZERO
var _cooldown := 0.0

func setup(host_node: Node3D, p_rng: RandomNumberGenerator) -> void:
	super.setup(host_node, p_rng)
	hit_radius = 0.9
	_home = host_node.position if host_node else Vector3.ZERO
	_dir = 1.0 if p_rng.randf() < 0.5 else -1.0

func on_water_hit(point: Vector3, _strength: float, _is_bubble: bool) -> void:
	if _cooldown > 0.0:
		return
	_cooldown = 1.2
	_happy = 1.0
	_dir = -_dir
	Audio.play_at("quack", point, -6.0, rng.randf_range(0.9, 1.25))

func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if host == null:
		return
	_t += delta
	_happy = maxf(0.0, _happy - delta * 0.5)
	var speed := 0.6 + _happy * 1.6
	host.position.x += _dir * speed * delta
	if absf(host.position.x - _home.x) > 3.0:
		_dir = -_dir
	host.position.y = absf(sin(_t * (6.0 + _happy * 8.0))) * 0.06 * (0.4 + _happy)
	host.rotation.z = sin(_t * 8.0) * 0.12 * _happy
	host.rotation.y = 0.0 if _dir > 0 else PI
