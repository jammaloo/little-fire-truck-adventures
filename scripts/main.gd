extends Node3D
## Entry point. Builds the environment, the player truck, the camera and every
## gameplay system, then hands control to them.

var world: Node3D
var truck: FireTruck
var camera: CameraController
var water: WaterSystem
var interactions: WaterInteractionSystem
var sun: DirectionalLight3D
var fill_light: DirectionalLight3D
var world_env: WorldEnvironment
var sky_material: ProceduralSkyMaterial

var origin_offset := 0.0

const ORIGIN_LIMIT := 8000.0
const ORIGIN_SHIFT := 8000.0

# development / automated-test hooks (see README)
var _autotest := false
var _test_night := false
var _test_menu := false
var _test_rain := false
var _firetest := false
var _mousetest := false
var _firetest_shot := false
var _test_t := 0.0
var _shot_frames := -1
var _shot_path := "user://shot.png"
var _frame := 0


func _ready() -> void:
	Game.register_main(self)
	_parse_args()
	if _autotest:
		_shot_frames = 1400 if _firetest else 420
	_build_environment()

	interactions = WaterInteractionSystem.new()
	interactions.name = "WaterInteractions"
	add_child(interactions)
	Game.water_interactions = interactions

	water = WaterSystem.new()
	water.name = "Water"
	water.interactions = interactions
	add_child(water)
	Game.water = water

	truck = FireTruck.new()
	truck.name = "FireTruck"
	truck.position = Vector3(6, 0, 0)
	add_child(truck)
	Game.truck = truck

	world = Node3D.new()
	world.name = "World"
	add_child(world)
	Game.world = world
	_build_world()

	camera = CameraController.new()
	camera.name = "Camera"
	add_child(camera)
	camera.target = truck
	camera.make_current()
	camera.snap_to_target()
	Game.camera = camera

	var traffic := TrafficManager.new()
	traffic.name = "Traffic"
	add_child(traffic)

	var peds := PedestrianManager.new()
	peds.name = "Pedestrians"
	add_child(peds)

	var celeb := CelebrationManager.new()
	celeb.name = "Celebrations"
	add_child(celeb)

	var emergencies := EmergencyManager.new()
	emergencies.name = "Emergencies"
	add_child(emergencies)

	var dn := DayNightManager.new()
	dn.name = "DayNight"
	add_child(dn)
	dn.setup(self)

	var weather := WeatherManager.new()
	weather.name = "Weather"
	add_child(weather)
	weather.setup(self)

	_build_ui()
	Audio.start_music()

	if not _autotest:
		get_tree().create_timer(1.4).timeout.connect(_spawn_welcome_fire)
	if _test_night and Game.day_night:
		Game.day_night.set_time(0.88)
	if _test_rain and Game.weather:
		Game.weather.kind = WeatherManager.Kind.RAIN
		Game.weather._timer = 999.0
	if _test_menu and Game.hud:
		Game.hud.menu.open()
	if _autotest:
		truck.test_mode = true


func _spawn_welcome_fire() -> void:
	# a small, easily reachable fire near the start, as the brief asks for
	if Game.emergencies == null or Game.world_generator == null or truck == null:
		return
	if not Game.emergencies.fires.is_empty():
		return
	var abs_x: float = truck.position.x + Game.world_generator.origin_offset
	var sites: Array = Game.world_generator.fire_sites_near(abs_x + 15.0, 13.0)
	if not sites.is_empty():
		Game.emergencies.spawn_fire(sites[0])


func _parse_args() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			_shot_path = a.substr(7)
			_shot_frames = 90
		elif a == "--shot":
			_shot_frames = 90
		elif a == "--autotest":
			_autotest = true
		elif a == "--night":
			_test_night = true
		elif a == "--menu":
			_test_menu = true
		elif a == "--rain":
			_test_rain = true
		elif a == "--mousetest":
			_mousetest = true
			_shot_frames = 200
		elif a == "--firetest":
			_autotest = true
			_firetest = true


func _build_environment() -> void:
	world_env = WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_material = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.30, 0.55, 0.92)
	sky_material.sky_horizon_color = Color(0.72, 0.86, 1.0)
	sky_material.ground_bottom_color = Color(0.35, 0.45, 0.40)
	sky_material.ground_horizon_color = Color(0.72, 0.86, 1.0)
	sky_material.sun_angle_max = 12.0
	sky.sky_material = sky_material
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.42
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.0
	e.fog_enabled = false
	world_env.environment = e
	add_child(world_env)

	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_energy = 1.15
	sun.light_color = Color(1.0, 0.97, 0.90)
	sun.shadow_enabled = false
	add_child(sun)
	sun.look_at_from_position(Vector3(-8, 22, -16), Vector3.ZERO, Vector3.UP)

	fill_light = DirectionalLight3D.new()
	fill_light.name = "Fill"
	fill_light.light_energy = 0.42
	fill_light.light_color = Color(0.85, 0.92, 1.0)
	fill_light.shadow_enabled = false
	add_child(fill_light)
	fill_light.look_at_from_position(Vector3(6, 9, 24), Vector3.ZERO, Vector3.UP)


func _build_world() -> void:
	var gen := WorldGenerator.new()
	gen.name = "WorldGenerator"
	world.add_child(gen)
	gen.setup(self)
	Game.world_generator = gen


func _build_ui() -> void:
	var ui := preload("res://scripts/ui/hud.gd").new()
	ui.name = "HUD"
	add_child(ui)
	Game.hud = ui


func _process(delta: float) -> void:
	_frame += 1
	_check_floating_origin()
	if _mousetest:
		_run_mousetest()
	if _autotest:
		_run_autotest(delta)
	if _shot_frames > 0:
		_shot_frames -= 1
		if _shot_frames == 0:
			_take_shot()


func _check_floating_origin() -> void:
	if truck == null:
		return
	if absf(truck.position.x) < ORIGIN_LIMIT:
		return
	var s := -signf(truck.position.x) * ORIGIN_SHIFT
	truck.position.x += s
	origin_offset -= s
	if Game.world_generator:
		Game.world_generator.on_origin_shift(s)
	if water:
		water.clear_all()


func _take_shot() -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(_shot_path)
	print("SHOT SAVED: ", _shot_path, " ", img.get_size())
	if OS.get_cmdline_user_args().has("--quit-after-shot"):
		get_tree().quit()


# ----------------------------------------------------------------------
# automated tests (development only)
# ----------------------------------------------------------------------

func _run_mousetest() -> void:
	# inject mouse motion so the mouse-aim path can be verified headlessly
	var vp := get_viewport().get_visible_rect().size
	if _frame == 40 or _frame == 55 or _frame == 70:
		var ev := InputEventMouseMotion.new()
		ev.position = Vector2(vp.x * (0.55 + 0.09 * (_frame / 15)), vp.y * (0.50 - 0.11 * (_frame / 15)))
		ev.relative = Vector2(40, -30)
		Input.parse_input_event(ev)
	elif _frame == 80:
		print("MOUSETEST mode=", InputManager.mouse_mode, " active=", InputManager.mouse_aim_active())


func _run_autotest(delta: float) -> void:
	_test_t += delta
	truck.test_drive = 0.0 if _firetest else 0.55
	truck.test_aim = Vector2(0.4, 0.5)
	if _firetest:
		_run_firetest()
		return
	if _test_t < 2.0:
		return
	if Game.emergencies and Game.emergencies.fires.is_empty() and _test_t > 2.5:
		var gen = Game.world_generator
		if gen:
			var abs_x: float = truck.position.x + gen.origin_offset
			var sites: Array = gen.fire_sites_near(abs_x + 26.0, 30.0)
			if not sites.is_empty():
				Game.emergencies.spawn_fire(sites[0])
	if Game.emergencies and not Game.emergencies.fires.is_empty():
		var fire: FireController = Game.emergencies.fires[0]
		_aim_at(fire.nearest_flame_position())


func _aim_at(target: Vector3) -> void:
	var to: Vector3 = target - truck.cannon.global_position
	var right := camera.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()
	var up := camera.global_transform.basis.y.normalized()
	var d := to.normalized()
	truck.test_aim = Vector2(d.dot(right), d.dot(up))


func _run_firetest() -> void:
	if Game.emergencies == null or Game.world_generator == null:
		return
	if Game.emergencies.fires.is_empty():
		if _test_t > 1.0:
			var gen = Game.world_generator
			var abs_x: float = truck.position.x + gen.origin_offset
			var sites: Array = gen.fire_sites_near(abs_x + 13.0, 16.0)
			if not sites.is_empty():
				Game.emergencies.spawn_fire(sites[0])
		return
	var fire: FireController = Game.emergencies.fires[0]
	if fire.is_cleared:
		if not _firetest_shot:
			_firetest_shot = true
			_shot_frames = 40
			print("FIRETEST: fire cleared at t=", _test_t)
		return
	_aim_at(fire.nearest_flame_position())
