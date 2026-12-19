class_name Pinwheel
extends WaterInteractive
## Part of the water-interaction family (see WaterInteractive).


var _hub: Node3D
var _spin := 0.0
var _cooldown := 0.0

func setup(host_node: Node3D, p_rng: RandomNumberGenerator) -> void:
	super.setup(host_node, p_rng)
	hit_radius = 0.8
	if host == null:
		return
	_hub = Node3D.new()
	_hub.position = Vector3(0, 1.5, 0.06)
	host.add_child(_hub)
	var cols := [Color(0.95, 0.25, 0.25), Color(0.25, 0.55, 0.95),
		Color(0.98, 0.82, 0.20), Color(0.30, 0.80, 0.40)]
	for i in range(4):
		var blade := MeshInstance3D.new()
		blade.mesh = MeshFactory.quad(Vector2(0.42, 0.2))
		blade.material_override = MeshFactory.flat(cols[i])
		blade.position = Vector3(cos(i * PI * 0.5) * 0.21, sin(i * PI * 0.5) * 0.21, 0)
		blade.rotation.z = i * PI * 0.5
		blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_hub.add_child(blade)
	var cap := MeshInstance3D.new()
	cap.mesh = MeshFactory.sphere(0.07, 8, 6)
	cap.material_override = MeshFactory.plastic(Color(0.95, 0.95, 0.95))
	_hub.add_child(cap)

func on_water_hit(point: Vector3, _strength: float, _is_bubble: bool) -> void:
	if _cooldown > 0.0:
		return
	_cooldown = 0.2
	_spin = minf(_spin + 14.0, 26.0)
	Audio.play_at("whoosh", point, -22.0, rng.randf_range(1.6, 2.2))

func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _hub == null:
		return
	_spin = move_toward(_spin, 0.6, delta * 3.5)
	_hub.rotation.z += _spin * delta
