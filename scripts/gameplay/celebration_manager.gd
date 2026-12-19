class_name CelebrationManager
extends Node3D
## Short, joyful rewards. They never take control away from the player and
## never block the view for long.

const POOL := 6

var _bursts: Array[CPUParticles3D] = []
var _idx := 0
var _stars: Array = []
var _star_tex: ImageTexture
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	Game.celebrations = self
	_rng.randomize()
	_star_tex = _make_star_texture()
	for i in range(POOL):
		var p := CPUParticles3D.new()
		p.emitting = false
		p.one_shot = true
		p.amount = 26
		p.lifetime = 1.8
		p.explosiveness = 0.95
		p.direction = Vector3(0, 1, 0)
		p.spread = 55.0
		p.initial_velocity_min = 3.0
		p.initial_velocity_max = 7.0
		p.gravity = Vector3(0, -7.0, 0)
		p.scale_amount_min = 0.6
		p.scale_amount_max = 1.3
		p.angular_velocity_min = -180.0
		p.angular_velocity_max = 180.0
		var q := QuadMesh.new()
		q.size = Vector2(0.22, 0.14)
		p.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.vertex_color_use_as_albedo = true
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		p.material_override = m
		var grad := Gradient.new()
		grad.set_color(0, Color(1, 0.3, 0.3))
		grad.set_color(1, Color(0.3, 0.6, 1))
		grad.add_point(0.33, Color(1, 0.9, 0.3))
		grad.add_point(0.66, Color(0.4, 0.95, 0.5))
		p.color_initial_ramp = grad
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(p)
		_bursts.append(p)


func _make_star_texture() -> ImageTexture:
	var size := 48
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size * 0.5, size * 0.5)
	for y in range(size):
		for x in range(size):
			var d := Vector2(x + 0.5, y + 0.5) - c
			var r := d.length() / (size * 0.5)
			var a := atan2(d.y, d.x)
			var edge := 0.55 + 0.45 * cos(5.0 * a)
			var alpha := clampf((edge - r) * 6.0, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, alpha))
	return ImageTexture.create_from_image(img)


# ----------------------------------------------------------------------

func celebrate(pos: Vector3, count: int) -> void:
	_burst(pos + Vector3(0, 1.2, 0), 1.0)
	_spawn_stars(pos + Vector3(0, 1.0, 0), 7)
	Audio.play("jingle", -6.0, _rng.randf_range(0.97, 1.05))
	if count > 0 and count % 4 == 0:
		# occasional bigger celebration
		Audio.play("fanfare", -5.0)
		for i in range(3):
			var p := pos + Vector3(_rng.randf_range(-6, 6), _rng.randf_range(5, 9), _rng.randf_range(-3, 3))
			_burst(p, 1.6)
		_spawn_stars(pos + Vector3(0, 2.0, 0), 12)


func small_celebration(pos: Vector3) -> void:
	_burst(pos, 0.55)
	_spawn_stars(pos, 3)
	Audio.play("pop", -8.0, 1.5)


func sparkle(pos: Vector3) -> void:
	_spawn_stars(pos, 2)


func _burst(pos: Vector3, scale_f: float) -> void:
	var p := _bursts[_idx]
	_idx = (_idx + 1) % _bursts.size()
	p.global_position = pos
	p.amount = int(26 * scale_f)
	p.initial_velocity_max = 7.0 * scale_f
	p.restart()
	p.emitting = true


func _spawn_stars(pos: Vector3, count: int) -> void:
	for i in range(count):
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.5, 0.5)
		mi.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = _star_tex
		m.albedo_color = Color(1.0, 0.86, 0.30)
		m.emission_enabled = true
		m.emission = Color(1.0, 0.85, 0.3)
		m.emission_energy_multiplier = 0.8
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mi.global_position = pos + Vector3(_rng.randf_range(-1.5, 1.5), _rng.randf_range(0, 1.0),
			_rng.randf_range(-0.8, 0.8))
		var tw := mi.create_tween()
		tw.set_parallel(true)
		tw.tween_property(mi, "position:y", mi.position.y + _rng.randf_range(1.6, 3.0), 1.6) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(mi, "position:x", mi.position.x + _rng.randf_range(-1.0, 1.0), 1.6)
		tw.tween_property(mi, "scale", Vector3.ONE * 1.6, 0.5)
		tw.chain().tween_property(mi, "transparency", 1.0, 0.7)
		tw.chain().tween_callback(mi.queue_free)
