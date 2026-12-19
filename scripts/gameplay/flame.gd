class_name Flame
extends WaterInteractive
## One stylised, cheerful flame. Spraying it fills a wetness meter over about
## 2.5 seconds; progress is kept if the child stops spraying.

const EXTINGUISH_TIME := 2.5

var size := 1.0
var wetness := 0.0
var out := false

var _visual: Node3D
var _puffs: Array[MeshInstance3D] = []
var _base_y: Array[float] = []
var _t := 0.0
var _spray_timer := 0.0
var _light: OmniLight3D
var _smoke: CPUParticles3D
var _embers: CPUParticles3D
var _steam: CPUParticles3D
var _seed := 0.0

signal extinguished(flame)


func setup_flame(p_size: float, p_seed: float) -> void:
	size = p_size
	_seed = p_seed
	hit_radius = 0.75 * size


func _ready() -> void:
	host = self
	_build()
	super._ready()


func _build() -> void:
	_visual = Node3D.new()
	add_child(_visual)
	var cols := [Color(1.0, 0.42, 0.10), Color(1.0, 0.72, 0.16), Color(1.0, 0.95, 0.55)]
	var radii := [0.34, 0.26, 0.16]
	var heights := [0.16, 0.44, 0.68]
	for i in range(3):
		var m := StandardMaterial3D.new()
		m.albedo_color = cols[i]
		m.emission_enabled = true
		m.emission = cols[i]
		m.emission_energy_multiplier = 1.1 - i * 0.15
		m.roughness = 0.4
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var mi := MeshInstance3D.new()
		mi.mesh = MeshFactory.sphere(radii[i] * size, 12, 8)
		mi.material_override = m
		mi.position = Vector3(0, heights[i] * size, 0)
		mi.scale = Vector3(1, 1.25, 1)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_visual.add_child(mi)
		_puffs.append(mi)
		_base_y.append(mi.position.y)

	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.62, 0.25)
	_light.light_energy = 1.4
	_light.omni_range = 5.0 * size
	_light.position = Vector3(0, 0.6 * size, 0.4)
	add_child(_light)

	_smoke = _make_particles(Color(0.72, 0.72, 0.75, 0.5), 0.34 * size, 1.6, Vector3(0, 1.4, 0))
	_embers = _make_particles(Color(1.0, 0.75, 0.3), 0.07 * size, 0.9, Vector3(0, 2.2, 0))
	_steam = _make_particles(Color(0.95, 0.97, 1.0, 0.7), 0.3 * size, 1.1, Vector3(0, 1.8, 0))
	_steam.emitting = false


func _make_particles(col: Color, r: float, life: float, dir: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 6
	p.lifetime = life
	p.direction = dir
	p.spread = 22.0
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 1.1
	p.gravity = Vector3(0, 0.5, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	p.mesh = MeshFactory.sphere(r, 8, 6)
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	p.material_override = m
	p.position = Vector3(0, 0.7 * size, 0)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	return p


func on_water_hit(point: Vector3, strength: float, _is_bubble: bool) -> void:
	if out:
		return
	_spray_timer = 0.3
	if _steam and not _steam.emitting:
		_steam.emitting = true
		Audio.play_at("sizzle", point, -12.0, randf_range(0.9, 1.2))


func _process(delta: float) -> void:
	if out:
		return
	_t += delta
	_spray_timer = maxf(0.0, _spray_timer - delta)
	if _spray_timer > 0.0:
		wetness = minf(1.0, wetness + delta / EXTINGUISH_TIME)
		if wetness >= 1.0:
			_extinguish()
			return
	# flicker
	var f := 1.0 - wetness * 0.85
	for i in range(_puffs.size()):
		var p := _puffs[i]
		var wob := sin(_t * (7.0 + i * 2.3) + _seed + i) * 0.09
		p.scale = Vector3(1.0 + wob, 1.25 + wob * 1.4, 1.0 + wob) * f * size
		p.position.y = _base_y[i] * (0.6 + 0.4 * f) + sin(_t * 5.0 + i * 1.7 + _seed) * 0.03
		p.position.x = sin(_t * 3.3 + i + _seed) * 0.05 * size
	if _light:
		_light.light_energy = (1.1 + 0.5 * sin(_t * 11.0 + _seed)) * f
	if _steam and _spray_timer <= 0.0:
		_steam.emitting = false


func _extinguish() -> void:
	out = true
	wetness = 1.0
	if _visual:
		_visual.visible = false
	if _light:
		_light.visible = false
	if _smoke:
		_smoke.emitting = false
	if _embers:
		_embers.emitting = false
	if _steam:
		_steam.emitting = true
	Audio.play_at("sizzle", global_position, -6.0, randf_range(0.85, 1.1))
	Audio.play_at("pop", global_position, -10.0, randf_range(1.2, 1.6))
	var tw := create_tween()
	tw.tween_interval(1.2)
	tw.tween_callback(queue_free)
	extinguished.emit(self)


## Used by the assisting fire truck (and any future helper).
func add_wetness(amount: float) -> void:
	if out:
		return
	_spray_timer = 0.3
	wetness = minf(1.0, wetness + amount)
	if wetness >= 1.0:
		_extinguish()


func set_light_enabled(v: bool) -> void:
	if _light:
		_light.visible = v and not out
