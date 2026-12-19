class_name TreeProp
extends WaterInteractive
## Part of the water-interaction family (see WaterInteractive).


var _leaves: Array[Node3D] = []
var _shake := 0.0
var _cooldown := 0.0
var _base: Array[Vector3] = []

func setup(host_node: Node3D, p_rng: RandomNumberGenerator) -> void:
	super.setup(host_node, p_rng)
	hit_radius = 1.4

func _ready() -> void:
	super._ready()
	if host:
		for c in host.get_children():
			if c is MeshInstance3D and (c as MeshInstance3D).mesh is SphereMesh:
				_leaves.append(c)
				_base.append(c.position)

func on_water_hit(point: Vector3, strength: float, _is_bubble: bool) -> void:
	if _cooldown > 0.0:
		return
	_cooldown = 0.35
	_shake = 1.0
	Audio.play_at("whoosh", point, -20.0, rng.randf_range(1.4, 1.9))
	_spawn_leaves(point)

func _spawn_leaves(point: Vector3) -> void:
	if host == null:
		return
	for i in range(3):
		var leaf := MeshInstance3D.new()
		leaf.mesh = MeshFactory.quad(Vector2(0.22, 0.14))
		var col := Color.from_hsv(rng.randf(), 0.7, 1.0)
		leaf.material_override = MeshFactory.flat(col)
		leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		host.add_child(leaf)
		leaf.global_position = point + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(0.2, 1.2), 0)
		var tw := leaf.create_tween()
		tw.set_parallel(true)
		tw.tween_property(leaf, "position:y", leaf.position.y - rng.randf_range(1.5, 2.5), 1.6) \
			.set_trans(Tween.TRANS_SINE)
		tw.tween_property(leaf, "position:x", leaf.position.x + rng.randf_range(-0.8, 0.8), 1.6)
		tw.tween_property(leaf, "rotation:z", rng.randf_range(-6.0, 6.0), 1.6)
		tw.chain().tween_property(leaf, "transparency", 1.0, 0.5)
		tw.chain().tween_callback(leaf.queue_free)

func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _shake <= 0.0:
		return
	_shake = maxf(0.0, _shake - delta * 1.6)
	var amp := _shake * 0.12
	for i in range(_leaves.size()):
		_leaves[i].position = _base[i] + Vector3(
			sin(Time.get_ticks_msec() * 0.03 + i) * amp,
			cos(Time.get_ticks_msec() * 0.025 + i * 2.0) * amp * 0.6, 0)
