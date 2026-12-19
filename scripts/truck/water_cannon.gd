class_name WaterCannon
extends Node3D
## Roof-mounted water cannon. The right stick aims it in *screen* space, so the
## stream always appears to travel where the child pushed, whatever the camera
## angle or the direction the truck is facing.

var aim_dir := Vector3(0, 0.4, 1)
var spraying := false
var is_bubble := false
var water: WaterSystem

var _yaw_node: Node3D
var _barrel: Node3D
var _muzzle: Marker3D
var _recoil := 0.0
var _t := 0.0
var _nozzle_glow: MeshInstance3D


func _ready() -> void:
	position = Vector3(1.05, 3.06, 0)
	_build()


func _build() -> void:
	var silver := MeshFactory.plastic(Color(0.80, 0.82, 0.86), 0.25, 0.85)
	var dark := MeshFactory.plastic(Color(0.22, 0.23, 0.27), 0.5)
	var red := MeshFactory.plastic(Color(0.88, 0.16, 0.12), 0.3)

	# pedestal (does not rotate with the aim)
	MeshFactory.add(self, MeshFactory.cylinder(0.3, 0.22, 14), silver, Vector3(0, 0.02, 0))
	MeshFactory.add(self, MeshFactory.cylinder(0.22, 0.16, 12), dark, Vector3(0, 0.18, 0))

	_yaw_node = Node3D.new()
	_yaw_node.position = Vector3(0, 0.3, 0)
	add_child(_yaw_node)

	# yoke arms
	for z in [0.22, -0.22]:
		MeshFactory.add(_yaw_node, MeshFactory.box(Vector3(0.16, 0.3, 0.08)), red,
			Vector3(0, 0.1, z))
	MeshFactory.add(_yaw_node, MeshFactory.cylinder(0.1, 0.5, 10), silver,
		Vector3(0, 0.22, 0), Vector3(PI * 0.5, 0, 0))

	_barrel = Node3D.new()
	_barrel.position = Vector3(0, 0.24, 0)
	_yaw_node.add_child(_barrel)
	# barrel points along local +X
	MeshFactory.add(_barrel, MeshFactory.cylinder(0.13, 0.9, 12), red,
		Vector3(0.42, 0, 0), Vector3(0, 0, PI * 0.5))
	MeshFactory.add(_barrel, MeshFactory.cylinder(0.16, 0.16, 12), silver,
		Vector3(0.86, 0, 0), Vector3(0, 0, PI * 0.5))
	MeshFactory.add(_barrel, MeshFactory.cylinder(0.1, 0.12, 10), dark,
		Vector3(0.96, 0, 0), Vector3(0, 0, PI * 0.5))
	_nozzle_glow = MeshFactory.add(_barrel, MeshFactory.sphere(0.1, 8, 6),
		MeshFactory.glow(Color(0.4, 0.8, 1.0), 1.2), Vector3(1.0, 0, 0))
	_nozzle_glow.visible = false

	_muzzle = Marker3D.new()
	_muzzle.position = Vector3(1.05, 0, 0)
	_barrel.add_child(_muzzle)


func muzzle_position() -> Vector3:
	return _muzzle.global_position


## stick: screen-space Vector2 (+x right, +y up). camera provides the basis so
## the on-screen direction always matches the stick.
func update_aim(delta: float, stick: Vector2, cam: Camera3D, assist: float) -> void:
	_t += delta
	spraying = stick.length() > 0.01
	if spraying:
		var right := cam.global_transform.basis.x
		right.y = 0.0
		right = right.normalized()
		var up := cam.global_transform.basis.y.normalized()
		var dir := (right * stick.x + up * stick.y).normalized()
		if assist > 0.0 and Game.emergencies:
			dir = Game.emergencies.assist_direction(global_position, dir, assist)
		aim_dir = _solve_launch(dir)
		_recoil = minf(_recoil + delta * 4.0, 1.0)
	else:
		_recoil = maxf(_recoil - delta * 5.0, 0.0)

	# orient the whole cannon so local +X points along aim_dir
	var x := aim_dir.normalized()
	var up_ref := Vector3.UP if absf(x.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var z := x.cross(up_ref).normalized()
	var y := z.cross(x).normalized()
	var p := global_position
	global_transform = Transform3D(Basis(x, y, z), p)

	# barrel recoil + idle sway
	_barrel.position.x = -_recoil * 0.08 + sin(_t * 2.0) * 0.01
	_nozzle_glow.visible = spraying
	if spraying:
		_nozzle_glow.scale = Vector3.ONE * (1.0 + 0.25 * sin(_t * 30.0))


## Work out the launch direction that makes the ballistic stream land on the
## point the child is pointing at, so the arc always arrives where it looks.
func _solve_launch(dir: Vector3) -> Vector3:
	var origin := global_position
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * 26.0, 1)
	q.collide_with_areas = false
	var hit := space.intersect_ray(q)
	var target: Vector3
	if not hit.is_empty():
		target = hit["position"]
	else:
		target = origin + dir * 17.0
	var to := target - origin
	var flat := Vector3(to.x, 0.0, to.z)
	var x := flat.length()
	var y := to.y
	if x < 0.05:
		return to.normalized()
	var v := WaterSystem.DROP_SPEED
	var g := WaterSystem.GRAVITY
	var v2 := v * v
	var disc := v2 * v2 - g * (g * x * x + 2.0 * y * v2)
	if disc < 0.0:
		return to.normalized()
	var tan_theta := (v2 - sqrt(disc)) / (g * x)
	var theta := atan(tan_theta)
	var dir_flat := flat / x
	var out := (dir_flat * cos(theta) + Vector3.UP * sin(theta)).normalized()
	# never let the solve point backwards from the stick
	if out.dot(dir) < 0.2:
		return dir
	return out


func emit(delta: float) -> void:
	if not spraying or water == null:
		return
	water.emit_stream(muzzle_position(), aim_dir, delta, is_bubble)
