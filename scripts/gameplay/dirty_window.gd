class_name DirtyWindow
extends WaterInteractive
## Part of the water-interaction family (see WaterInteractive).


var _mesh: MeshInstance3D
var _clean := false
var _cooldown := 0.0

func setup_window(host_node: Node3D, mesh: MeshInstance3D, p_rng: RandomNumberGenerator) -> void:
	super.setup(host_node, p_rng)
	_mesh = mesh
	hit_radius = 0.9

func on_water_hit(point: Vector3, _strength: float, _is_bubble: bool) -> void:
	if _clean or _cooldown > 0.0:
		return
	_cooldown = 0.2
	_clean = true
	if _mesh:
		_mesh.material_override = MeshFactory.window_mat()
	Audio.play_at("pop", point, -16.0, 1.5)
	if Game.celebrations:
		Game.celebrations.sparkle(point)

func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
