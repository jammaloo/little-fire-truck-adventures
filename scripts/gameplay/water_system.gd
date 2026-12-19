class_name WaterSystem
extends Node3D
## Pooled ballistic water droplets, bubbles, splashes, wet patches and puddles.
## Visible droplets and interaction detection share the same positions, so what
## the child sees is exactly what the world reacts to.

const MAX_DROPS := 150
const GRAVITY := 17.0
const DROP_SPEED := 18.0
const EMIT_RATE := 85.0
const BUBBLE_SPEED := 11.0
const SPLASH_RADIUS := 1.15

var drops: Array = []
var _next := 0
var _emit_accum := 0.0
var _rng := RandomNumberGenerator.new()

var _splash_pool: Array[CPUParticles3D] = []
var _splash_next := 0
var _patch_pool: Array[MeshInstance3D] = []
var _patch_life: Array[float] = []
var _patch_next := 0
var _puddle_pool: Array[MeshInstance3D] = []
var _puddle_life: Array[float] = []
var _puddle_next := 0
var _rainbow: Node3D
var _rainbow_life := 0.0
var _rainbow_cooldown := 12.0
var _last_splash_sound := 0

var interactions: WaterInteractionSystem

var _drop_meshes: Array = []
var _bubble_meshes: Array = []


func _ready() -> void:
	_rng.randomize()
	# a handful of fixed sizes - never generate meshes at runtime
	for i in range(4):
		_drop_meshes.append(MeshFactory.sphere(0.16 + i * 0.025, 8, 6))
		_bubble_meshes.append(MeshFactory.sphere(0.17 + i * 0.045, 10, 8))
	_build_droplet_pool()
	_build_splash_pool()
	_build_patch_pool()
	_build_puddle_pool()
	_build_rainbow()


# ----------------------------------------------------------------------
# construction
# ----------------------------------------------------------------------

func _build_droplet_pool() -> void:
	for i in range(MAX_DROPS):
		var mi := MeshInstance3D.new()
		mi.mesh = MeshFactory.sphere(0.15, 8, 6)
		mi.material_override = MeshFactory.water()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		add_child(mi)
		drops.append({
			"node": mi, "pos": Vector3.ZERO, "vel": Vector3.ZERO,
			"life": 0.0, "active": false, "bubble": false, "seed": _rng.randf() * 10.0,
		})


func _build_splash_pool() -> void:
	for i in range(10):
		var p := CPUParticles3D.new()
		p.emitting = false
		p.one_shot = true
		p.amount = 9
		p.lifetime = 0.55
		p.explosiveness = 1.0
		p.direction = Vector3(0, 1, 0)
		p.spread = 75.0
		p.initial_velocity_min = 1.6
		p.initial_velocity_max = 4.2
		p.gravity = Vector3(0, -11, 0)
		p.scale_amount_min = 0.35
		p.scale_amount_max = 1.0
		p.mesh = MeshFactory.sphere(0.11, 8, 6)
		p.material_override = MeshFactory.water()
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(p)
		_splash_pool.append(p)


func _build_patch_pool() -> void:
	for i in range(40):
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(1, 1)
		mi.mesh = q
		mi.material_override = MeshFactory.flat(Color(0.35, 0.65, 0.95), 0.42)
		mi.rotation_degrees = Vector3(-90, 0, 0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		add_child(mi)
		_patch_pool.append(mi)
		_patch_life.append(0.0)


func _build_puddle_pool() -> void:
	for i in range(14):
		var mi := MeshInstance3D.new()
		mi.mesh = MeshFactory.cylinder(1.0, 0.04, 16)
		mi.material_override = MeshFactory.flat(Color(0.30, 0.60, 0.92), 0.5)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		add_child(mi)
		_puddle_pool.append(mi)
		_puddle_life.append(0.0)


func _build_rainbow() -> void:
	_rainbow = Node3D.new()
	_rainbow.visible = false
	add_child(_rainbow)
	var cols := [Color(1, 0.3, 0.3), Color(1, 0.65, 0.2), Color(1, 0.95, 0.3),
		Color(0.35, 0.9, 0.45), Color(0.35, 0.6, 1.0), Color(0.7, 0.45, 1.0)]
	for i in range(cols.size()):
		var r := 4.2 - i * 0.28
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(cols[i].r, cols[i].g, cols[i].b, 0.5)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var mi := MeshInstance3D.new()
		mi.mesh = MeshFactory.torus(r, r + 0.22, 28, 6)
		mi.material_override = m
		mi.rotation_degrees = Vector3(90, 0, 0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_rainbow.add_child(mi)
	_rainbow.position.y = -3.4


# ----------------------------------------------------------------------
# emission
# ----------------------------------------------------------------------

func emit_stream(origin: Vector3, dir: Vector3, delta: float, is_bubble: bool, strength: float = 1.0) -> void:
	_emit_accum += delta * EMIT_RATE * strength
	var guard := 0
	while _emit_accum >= 1.0 and guard < 12:
		_emit_accum -= 1.0
		guard += 1
		_spawn(origin, dir, is_bubble)


func _spawn(origin: Vector3, dir: Vector3, is_bubble: bool) -> void:
	var d: Dictionary = drops[_next]
	_next = (_next + 1) % drops.size()
	var spread := 0.055 if not is_bubble else 0.16
	var v := dir.normalized()
	v += Vector3(_rng.randf_range(-spread, spread), _rng.randf_range(-spread, spread),
		_rng.randf_range(-spread, spread))
	v = v.normalized()
	var speed := DROP_SPEED * _rng.randf_range(0.9, 1.1)
	if is_bubble:
		speed = BUBBLE_SPEED * _rng.randf_range(0.7, 1.2)
	d["pos"] = origin + v * 0.25
	d["vel"] = v * speed
	d["life"] = 3.2 if is_bubble else 2.4
	d["active"] = true
	d["bubble"] = is_bubble
	d["seed"] = _rng.randf() * 10.0
	var mi: MeshInstance3D = d["node"]
	mi.visible = true
	mi.transparency = 0.0
	if is_bubble:
		mi.mesh = _bubble_meshes[_rng.randi_range(0, _bubble_meshes.size() - 1)]
		mi.material_override = MeshFactory.bubble()
	else:
		mi.mesh = _drop_meshes[_rng.randi_range(0, _drop_meshes.size() - 1)]
		mi.material_override = MeshFactory.water()
	mi.global_position = d["pos"]


# ----------------------------------------------------------------------
# simulation
# ----------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	var space := get_world_3d().direct_space_state
	for d in drops:
		if not d["active"]:
			continue
		d["life"] -= delta
		if d["life"] <= 0.0:
			_deactivate(d)
			continue
		var vel: Vector3 = d["vel"]
		if d["bubble"]:
			vel.y += 4.5 * delta
			vel.x += sin(d["life"] * 3.0 + d["seed"]) * 1.6 * delta
			vel *= 0.985
		else:
			vel.y -= GRAVITY * delta
		d["vel"] = vel
		var from: Vector3 = d["pos"]
		var to: Vector3 = from + vel * delta
		var hit := _ray(space, from, to)
		if not hit.is_empty():
			_on_impact(hit["position"], hit["normal"], d)
			_deactivate(d)
			continue
		d["pos"] = to
		var mi: MeshInstance3D = d["node"]
		mi.global_position = to
		if d["life"] < 0.4:
			mi.transparency = 1.0 - d["life"] / 0.4

	_update_patches(delta)
	_update_puddles(delta)
	_update_rainbow(delta)


func _ray(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	q.collide_with_areas = false
	q.collide_with_bodies = true
	return space.intersect_ray(q)


func _deactivate(d: Dictionary) -> void:
	d["active"] = false
	var mi: MeshInstance3D = d["node"]
	mi.visible = false


func _on_impact(point: Vector3, normal: Vector3, d: Dictionary) -> void:
	var is_bubble: bool = d["bubble"]
	_splash_fx(point, normal, is_bubble)
	if interactions:
		interactions.splash(point, SPLASH_RADIUS, 1.0, is_bubble)
	if is_bubble:
		Audio.play_at("pop", point, -8.0, _rng.randf_range(0.9, 1.4))
	else:
		var now := Time.get_ticks_msec()
		if now - _last_splash_sound > 70:
			_last_splash_sound = now
			Audio.play_at("splash", point, -12.0, _rng.randf_range(0.85, 1.25))
		if normal.y > 0.55:
			_add_patch(point, normal)
			if _rng.randf() < 0.22:
				_add_puddle(point)


func _splash_fx(point: Vector3, normal: Vector3, is_bubble: bool) -> void:
	var p := _splash_pool[_splash_next]
	_splash_next = (_splash_next + 1) % _splash_pool.size()
	p.global_position = point + normal * 0.1
	p.direction = normal
	if is_bubble:
		p.material_override = MeshFactory.bubble()
		p.initial_velocity_max = 2.0
	else:
		p.material_override = MeshFactory.water()
		p.initial_velocity_max = 4.2
	p.restart()
	p.emitting = true


func _add_patch(point: Vector3, normal: Vector3) -> void:
	var mi := _patch_pool[_patch_next]
	var idx := _patch_next
	_patch_next = (_patch_next + 1) % _patch_pool.size()
	mi.visible = true
	mi.global_position = point + normal * 0.03
	mi.rotation_degrees = Vector3(-90, _rng.randf_range(0, 360), 0)
	var s := _rng.randf_range(0.5, 1.1)
	mi.scale = Vector3(s, s, 1)
	mi.transparency = 0.0
	_patch_life[idx] = _rng.randf_range(4.0, 7.0)


func _add_puddle(point: Vector3) -> void:
	var mi := _puddle_pool[_puddle_next]
	var idx := _puddle_next
	_puddle_next = (_puddle_next + 1) % _puddle_pool.size()
	mi.visible = true
	mi.global_position = Vector3(point.x, 0.04, point.z)
	var s := _rng.randf_range(0.55, 1.25)
	mi.scale = Vector3(s, 1, s * _rng.randf_range(0.7, 1.0))
	mi.transparency = 0.0
	_puddle_life[idx] = _rng.randf_range(18.0, 26.0)


func _update_patches(delta: float) -> void:
	for i in range(_patch_pool.size()):
		if _patch_life[i] <= 0.0:
			continue
		_patch_life[i] -= delta
		var mi := _patch_pool[i]
		if _patch_life[i] <= 0.0:
			mi.visible = false
		elif _patch_life[i] < 1.5:
			mi.transparency = 1.0 - _patch_life[i] / 1.5


func _update_puddles(delta: float) -> void:
	for i in range(_puddle_pool.size()):
		if _puddle_life[i] <= 0.0:
			continue
		_puddle_life[i] -= delta
		var mi := _puddle_pool[i]
		if _puddle_life[i] <= 0.0:
			mi.visible = false
		elif _puddle_life[i] < 3.0:
			mi.transparency = 1.0 - _puddle_life[i] / 3.0


func _update_rainbow(delta: float) -> void:
	_rainbow_cooldown -= delta
	if _rainbow_life > 0.0:
		_rainbow_life -= delta
		_rainbow.visible = true
		_rainbow.rotation.y += delta * 0.15
		if _rainbow_life <= 0.0:
			_rainbow.visible = false
			_rainbow_cooldown = _rng.randf_range(14.0, 26.0)
	elif _rainbow_cooldown <= 0.0:
		# only in daylight and only near the player
		var cam := get_viewport().get_camera_3d()
		if cam and Game.day_night and Game.day_night.is_daylight():
			_rainbow_life = _rng.randf_range(3.5, 6.0)
			_rainbow.global_position = Vector3(
				cam.global_position.x + _rng.randf_range(-6, 6), -3.4, -6.0)


## Called by the truck when it drives through a puddle.
func splash_at(point: Vector3, strength: float = 1.0) -> void:
	_splash_fx(point, Vector3.UP, false)
	if interactions:
		interactions.splash(point, SPLASH_RADIUS * strength, strength, false)


func clear_all() -> void:
	for d in drops:
		_deactivate(d)
	for i in range(_patch_pool.size()):
		_patch_life[i] = 0.0
		_patch_pool[i].visible = false
	for i in range(_puddle_pool.size()):
		_puddle_life[i] = 0.0
		_puddle_pool[i].visible = false
