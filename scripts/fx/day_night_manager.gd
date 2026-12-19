class_name DayNightManager
extends Node
## Continuous 15-minute day/night cycle. Nights stay bright, blue and friendly.

var time := 0.30          # 0 = midnight, 0.25 = sunrise, 0.5 = noon, 0.75 = sunset
var main: Node3D

var _sun: DirectionalLight3D
var _fill: DirectionalLight3D
var _env: Environment
var _sky: ProceduralSkyMaterial
var _night := false


func setup(m: Node3D) -> void:
	main = m
	_sun = m.sun
	_fill = m.fill_light
	_env = m.world_env.environment
	_sky = m.sky_material
	Game.day_night = self
	_apply()


func _process(delta: float) -> void:
	if not Settings.day_night_enabled:
		return
	time = fmod(time + delta / maxf(Settings.day_length, 60.0), 1.0)
	_apply()


func is_daylight() -> bool:
	return time > 0.27 and time < 0.73


func _apply() -> void:
	if _sun == null:
		return
	# day progress 0..1 between sunrise and sunset
	var day := clampf((time - 0.25) / 0.5, 0.0, 1.0)
	var night := time < 0.25 or time > 0.75
	_night = night

	var elev := 0.0
	var col := Color.WHITE
	var energy := 1.0
	var sky_top := Color(0.30, 0.55, 0.92)
	var sky_hor := Color(0.72, 0.86, 1.0)
	var ground := Color(0.35, 0.45, 0.40)
	var ambient := 0.42

	if night:
		# gentle moonlight
		var nt := 0.0
		if time > 0.75:
			nt = (time - 0.75) / 0.25
		else:
			nt = time / 0.25
		elev = 0.35 + 0.25 * sin(nt * PI)
		col = Color(0.62, 0.72, 1.0)
		energy = 0.46
		sky_top = Color(0.09, 0.14, 0.34)
		sky_hor = Color(0.22, 0.32, 0.56)
		ground = Color(0.08, 0.10, 0.18)
		ambient = 0.34
	else:
		elev = 0.18 + 0.82 * sin(day * PI)
		if day < 0.18:
			var k := day / 0.18
			col = Color(1.0, 0.72, 0.52).lerp(Color(1.0, 0.96, 0.88), k)
			energy = lerpf(0.75, 1.1, k)
			sky_top = Color(0.42, 0.52, 0.86).lerp(Color(0.30, 0.55, 0.92), k)
			sky_hor = Color(1.0, 0.78, 0.62).lerp(Color(0.72, 0.86, 1.0), k)
			ambient = lerpf(0.34, 0.42, k)
		elif day > 0.82:
			var k2 := (day - 0.82) / 0.18
			col = Color(1.0, 0.96, 0.88).lerp(Color(1.0, 0.58, 0.38), k2)
			energy = lerpf(1.1, 0.7, k2)
			sky_top = Color(0.30, 0.55, 0.92).lerp(Color(0.36, 0.34, 0.66), k2)
			sky_hor = Color(0.72, 0.86, 1.0).lerp(Color(1.0, 0.66, 0.46), k2)
			ambient = lerpf(0.42, 0.32, k2)
		else:
			col = Color(1.0, 0.98, 0.92)
			energy = 1.15
			ambient = 0.42

	# sun sweeps across the sky in the X/Y plane
	var ang := lerpf(0.22, PI - 0.22, day)
	if night:
		ang = lerpf(0.6, PI - 0.6, clampf((time - 0.75) / 0.5 if time > 0.75 else time / 0.25, 0.0, 1.0))
	var dir := Vector3(cos(ang), -maxf(elev, 0.12), -0.42).normalized()
	_sun.transform.basis = Basis.looking_at(dir, Vector3.UP)
	_sun.light_color = col
	_sun.light_energy = energy

	if _fill:
		_fill.light_energy = 0.42 if not night else 0.16
		_fill.light_color = Color(0.85, 0.92, 1.0) if not night else Color(0.55, 0.65, 1.0)

	if _env:
		_env.ambient_light_energy = ambient
	if _sky:
		_sky.sky_top_color = sky_top
		_sky.sky_horizon_color = sky_hor
		_sky.ground_horizon_color = sky_hor
		_sky.ground_bottom_color = ground

	# windows and street lamps
	var wm := MeshFactory.window_mat()
	wm.emission_energy_multiplier = 0.0 if not night else 1.25
	var lm := MeshFactory.lamp_mat()
	lm.emission_energy_multiplier = 0.15 if not night else 2.2

	if Game.truck and Game.truck.visuals:
		Game.truck.visuals.set_night(night)


func set_time(t: float) -> void:
	time = fmod(t, 1.0)
	_apply()
