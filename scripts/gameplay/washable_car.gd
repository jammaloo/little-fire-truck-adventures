class_name WashableCar
extends WaterInteractive
## Part of the water-interaction family (see WaterInteractive).


var _clean := 0.0
var _target_colour := Color.WHITE
var _mats: Array[StandardMaterial3D] = []
var _dirty_colour := Color(0.45, 0.40, 0.32)
var _cooldown := 0.0
var _done := false

func setup_car(host_node: Node3D, clean_colour: Color, p_rng: RandomNumberGenerator) -> void:
	super.setup(host_node, p_rng)
	hit_radius = 1.5
	_target_colour = clean_colour
	if host == null:
		return
	if host.has_meta("wash_mats"):
		for m in host.get_meta("wash_mats"):
			_mats.append(m)
		_dirty_colour = (_mats[0] as StandardMaterial3D).albedo_color if not _mats.is_empty() else _dirty_colour
	if host.has_meta("clean_colour"):
		_target_colour = host.get_meta("clean_colour")

func on_water_hit(point: Vector3, strength: float, _is_bubble: bool) -> void:
	if _done or _cooldown > 0.0:
		return
	_cooldown = 0.12
	_clean = minf(1.0, _clean + 0.16 * strength)
	for m in _mats:
		m.albedo_color = _dirty_colour.lerp(_target_colour, _clean)
		m.roughness = lerpf(0.85, 0.22, _clean)
	Audio.play_at("splash", point, -18.0, rng.randf_range(1.1, 1.4))
	if _clean >= 1.0:
		_done = true
		Audio.play_at("jingle", point, -14.0)
		if Game.celebrations:
			Game.celebrations.small_celebration(host.global_position + Vector3(0, 1.2, 0))

func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
