class_name WeatherManager
extends Node
## Gentle weather: sunshine, clouds, light rain and soft snow. Never severe.

enum Kind { CLEAR, CLOUDY, RAIN, SNOW }

var kind := Kind.CLEAR
var main: Node3D

var _timer := 45.0
var _rain: CPUParticles3D
var _snow: CPUParticles3D
var _rng := RandomNumberGenerator.new()
var _rain_amount := 0.0
var _snow_amount := 0.0
var _puddle_timer := 0.0


func setup(m: Node3D) -> void:
	main = m
	Game.weather = self
	_rng.randomize()
	_build_particles()


func _build_particles() -> void:
	_rain = CPUParticles3D.new()
	_rain.amount = 220
	_rain.lifetime = 1.1
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain.emission_box_extents = Vector3(26, 1, 14)
	_rain.direction = Vector3(0, -1, 0)
	_rain.spread = 6.0
	_rain.initial_velocity_min = 9.0
	_rain.initial_velocity_max = 13.0
	_rain.gravity = Vector3(0, -6, 0)
	_rain.scale_amount_min = 0.6
	_rain.scale_amount_max = 1.2
	_rain.particle_flag_align_y = true
	var rm := BoxMesh.new()
	rm.size = Vector3(0.03, 0.5, 0.03)
	_rain.mesh = rm
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.72, 0.86, 1.0, 0.55)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_rain.material_override = rmat
	_rain.emitting = false
	_rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_rain)

	_snow = CPUParticles3D.new()
	_snow.amount = 160
	_snow.lifetime = 5.0
	_snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_snow.emission_box_extents = Vector3(26, 1, 14)
	_snow.direction = Vector3(0, -1, 0)
	_snow.spread = 25.0
	_snow.initial_velocity_min = 0.6
	_snow.initial_velocity_max = 1.4
	_snow.gravity = Vector3(0, -0.7, 0)
	_snow.scale_amount_min = 0.6
	_snow.scale_amount_max = 1.4
	_snow.mesh = MeshFactory.sphere(0.08, 6, 4)
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(1, 1, 1, 0.9)
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_snow.material_override = smat
	_snow.emitting = false
	_snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_snow)


func _process(delta: float) -> void:
	if not Settings.weather_enabled:
		if _rain:
			_rain.emitting = false
		if _snow:
			_snow.emitting = false
		return
	_timer -= delta
	if _timer <= 0.0:
		_choose_next()
		_timer = _rng.randf_range(55.0, 110.0)

	var cam := Game.camera
	if cam:
		var focus := cam.global_position + cam.global_transform.basis.z * -14.0
		if _rain:
			_rain.global_position = Vector3(focus.x, 12.0, focus.z)
		if _snow:
			_snow.global_position = Vector3(focus.x, 12.0, focus.z)

	# fade particle emitters in and out
	_rain_amount = move_toward(_rain_amount, 1.0 if kind == Kind.RAIN else 0.0, delta * 0.5)
	_snow_amount = move_toward(_snow_amount, 1.0 if kind == Kind.SNOW else 0.0, delta * 0.4)
	if _rain:
		_rain.emitting = _rain_amount > 0.02
		_rain.amount = maxi(8, int(220 * _rain_amount))
	if _snow:
		_snow.emitting = _snow_amount > 0.02
		_snow.amount = maxi(8, int(160 * _snow_amount))

	if kind == Kind.RAIN:
		_puddle_timer -= delta
		if _puddle_timer <= 0.0 and Game.water and Game.truck:
			_puddle_timer = _rng.randf_range(0.6, 1.6)
			var p: Vector3 = Game.truck.position + Vector3(_rng.randf_range(-14, 14), 0, _rng.randf_range(-4, 4))
			Game.water.splash_at(Vector3(p.x, 0.05, p.z), 0.4)


func _choose_next() -> void:
	var roll := _rng.randf()
	var prev := kind
	if roll < 0.45:
		kind = Kind.CLEAR
	elif roll < 0.68:
		kind = Kind.CLOUDY
	elif roll < 0.88:
		kind = Kind.RAIN
	else:
		kind = Kind.SNOW
	if kind == prev:
		kind = Kind.CLEAR if prev != Kind.CLEAR else Kind.CLOUDY
	if kind == Kind.RAIN and Game.pedestrians:
		Game.pedestrians.set_umbrellas(true)


func weather_name() -> String:
	match kind:
		Kind.CLEAR:
			return "Sunny"
		Kind.CLOUDY:
			return "Cloudy"
		Kind.RAIN:
			return "Rain"
		_:
			return "Snow"
