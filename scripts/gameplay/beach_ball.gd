class_name BeachBall
extends WaterInteractive
## Part of the water-interaction family (see WaterInteractive).


var _vel := Vector3.ZERO
var _radius := 0.42
var _spin := Vector3.ZERO
var _mesh: Node3D

func setup(host_node: Node3D, p_rng: RandomNumberGenerator) -> void:
	super.setup(host_node, p_rng)
	hit_radius = 0.7
	if host == null:
		return
	_mesh = Node3D.new()
	host.add_child(_mesh)
	var cols := [Color(0.95, 0.25, 0.25), Color(0.98, 0.85, 0.20), Color(0.25, 0.55, 0.95),
		Color(0.30, 0.80, 0.40), Color(0.95, 0.95, 0.95), Color(0.95, 0.45, 0.75)]
	for i in range(6):
		var seg := MeshInstance3D.new()
		seg.mesh = MeshFactory.sphere(_radius, 12, 8)
		seg.material_override = MeshFactory.plastic(cols[i])
		seg.scale = Vector3(1.0, 1.0, 0.34)
		seg.rotation.y = i * PI / 3.0
		_mesh.add_child(seg)
	host.position.y = _radius

func on_water_hit(point: Vector3, strength: float, _is_bubble: bool) -> void:
	if host == null:
		return
	var away := (host.global_position - point)
	away.y = 0.0
	if away.length() < 0.01:
		away = Vector3.RIGHT
	away = away.normalized()
	_vel += away * 5.0 * strength + Vector3.UP * 2.2
	_spin += Vector3(rng.randf_range(-6, 6), rng.randf_range(-6, 6), rng.randf_range(-6, 6))
	Audio.play_at("pop", point, -14.0, rng.randf_range(0.8, 1.1))

func _process(delta: float) -> void:
	if host == null:
		return
	_vel.y -= 12.0 * delta
	host.position += _vel * delta
	if host.position.y < _radius:
		host.position.y = _radius
		_vel.y = absf(_vel.y) * 0.45
		_vel.x *= 0.86
		_vel.z *= 0.86
		if absf(_vel.y) < 0.6:
			_vel.y = 0.0
	_vel.x = move_toward(_vel.x, 0.0, delta * 1.2)
	_vel.z = move_toward(_vel.z, 0.0, delta * 1.2)
	if _mesh:
		_mesh.rotation += _spin * delta
		_spin = _spin.lerp(Vector3.ZERO, clampf(delta * 1.5, 0.0, 1.0))
	if absf(host.position.x) > 60.0:
		host.position.x = 0.0
