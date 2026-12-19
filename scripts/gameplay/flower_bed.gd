class_name FlowerBed
extends WaterInteractive
## Part of the water-interaction family (see WaterInteractive).


var _flowers: Array[Node3D] = []
var _growth := 0.35
var _target := 0.35
var _heads: Array[MeshInstance3D] = []
var _cooldown := 0.0

func setup(host_node: Node3D, p_rng: RandomNumberGenerator) -> void:
	super.setup(host_node, p_rng)
	hit_radius = 1.3
	if host == null:
		return
	for i in range(6):
		var f := Node3D.new()
		f.position = Vector3(-0.9 + i * 0.36, 0.2, p_rng.randf_range(-0.3, 0.3))
		host.add_child(f)
		var stem := MeshInstance3D.new()
		stem.mesh = MeshFactory.cylinder(0.03, 0.5, 6)
		stem.material_override = MeshFactory.plastic(Color(0.30, 0.65, 0.32))
		stem.position.y = 0.25
		f.add_child(stem)
		var head := MeshInstance3D.new()
		head.mesh = MeshFactory.sphere(0.13, 10, 8)
		head.material_override = MeshFactory.plastic_unique(Color.from_hsv(p_rng.randf(), 0.75, 1.0))
		head.position.y = 0.52
		f.add_child(head)
		_flowers.append(f)
		_heads.append(head)
		f.scale = Vector3.ONE * _growth

func on_water_hit(point: Vector3, _strength: float, _is_bubble: bool) -> void:
	if _cooldown > 0.0:
		return
	_cooldown = 0.25
	_target = minf(1.25, _target + 0.22)
	for h in _heads:
		var m: StandardMaterial3D = h.material_override
		m.albedo_color = Color.from_hsv(rng.randf(), 0.8, 1.0)
	Audio.play_at("pop", point, -16.0, rng.randf_range(1.3, 1.8))

func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	# slowly settle back so it can be enjoyed again
	_target = move_toward(_target, 0.35, delta * 0.06)
	_growth = lerpf(_growth, _target, clampf(delta * 3.0, 0.0, 1.0))
	for f in _flowers:
		f.scale = Vector3.ONE * _growth
		f.rotation.z = sin(Time.get_ticks_msec() * 0.002 + f.position.x) * 0.08 * _growth
