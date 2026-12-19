class_name EmergencyManager
extends Node
## Generates firefighting opportunities ahead of the player, provides gentle
## aim assistance, and sends a helping fire truck when the player drives past
## an emergency without putting it out.

const SPAWN_MIN := 9.0
const SPAWN_MAX := 15.0
const MAX_ACTIVE := 5
const ASSIST_DELAY := 6.0

var fires: Array[FireController] = []
var _timer := 5.0
var _rng := RandomNumberGenerator.new()
var _busy_sites: Dictionary = {}
var _assistants: Array = []
var _pending_assist: Dictionary = {}


func _ready() -> void:
	Game.emergencies = self
	_rng.randomize()


func _process(delta: float) -> void:
	_timer -= delta * maxf(Settings.emergency_frequency, 0.05)
	if _timer <= 0.0:
		_timer = _rng.randf_range(SPAWN_MIN, SPAWN_MAX)
		_try_spawn()
	_update_lights()
	_cleanup()
	_update_assist_requests(delta)


# ----------------------------------------------------------------------
# spawning
# ----------------------------------------------------------------------

func _try_spawn() -> void:
	if fires.size() >= MAX_ACTIVE:
		return
	var truck = Game.truck
	var gen = Game.world_generator
	if truck == null or gen == null:
		return
	var abs_x: float = truck.position.x + gen.origin_offset
	var ahead := 1.0 if truck.facing > 0 else -1.0
	var target: float = abs_x + ahead * _rng.randf_range(22.0, 65.0)
	var sites: Array = gen.fire_sites_near(target, 26.0)
	if sites.is_empty():
		return
	# prefer sites the player has not already got a fire on
	var candidates: Array = []
	for s in sites:
		var node: Node = s["node"]
		if not _busy_sites.has(node.get_instance_id()):
			candidates.append(s)
	if candidates.is_empty():
		return
	var site: Dictionary = candidates[_rng.randi_range(0, candidates.size() - 1)]
	spawn_fire(site)


func spawn_fire(site: Dictionary) -> FireController:
	var node: Node3D = site["node"]
	var fire := FireController.new()
	fire.name = "Fire"
	fire.position = node.global_position + (site.get("anchor", Vector3.ZERO))
	# the site position already includes the anchor offset
	fire.position = site["pos"]
	fire.setup(node, float(site["size"]), _rng.randi())
	add_child(fire)
	fire.cleared.connect(_on_fire_cleared)
	fires.append(fire)
	_busy_sites[node.get_instance_id()] = fire
	Audio.play_at("crackle", fire.global_position, -14.0, _rng.randf_range(0.9, 1.1))
	return fire


func _on_fire_cleared(fire: FireController) -> void:
	if fire.site_node:
		_busy_sites.erase(fire.site_node.get_instance_id())
	Settings.session_fire_count += 1
	if Game.celebrations:
		Game.celebrations.celebrate(fire.global_position, Settings.session_fire_count)
	# remove from the active list shortly after the celebration
	var tw := create_tween()
	tw.tween_interval(2.5)
	tw.tween_callback(func():
		fires.erase(fire)
		if is_instance_valid(fire):
			fire.queue_free())


func _cleanup() -> void:
	for i in range(fires.size() - 1, -1, -1):
		var f: FireController = fires[i]
		if not is_instance_valid(f):
			fires.remove_at(i)
			continue
		# fires far behind the player are quietly retired
		var gen = Game.world_generator
		if gen and Game.truck:
			var abs_x: float = f.global_position.x + gen.origin_offset
			var player_abs: float = Game.truck.position.x + gen.origin_offset
			if absf(abs_x - player_abs) > 220.0:
				if f.site_node:
					_busy_sites.erase(f.site_node.get_instance_id())
				fires.remove_at(i)
				f.queue_free()


func _update_lights() -> void:
	# only the few fires nearest the camera keep a dynamic light
	var cam := Game.camera
	if cam == null:
		return
	var sorted := fires.duplicate()
	sorted.sort_custom(func(a, b):
		return a.global_position.distance_squared_to(cam.global_position) < \
			b.global_position.distance_squared_to(cam.global_position))
	for i in range(sorted.size()):
		var f: FireController = sorted[i]
		if is_instance_valid(f):
			f.set_lights_enabled(i < 3)


# ----------------------------------------------------------------------
# aim assistance
# ----------------------------------------------------------------------

func assist_direction(origin: Vector3, dir: Vector3, strength: float) -> Vector3:
	if strength <= 0.01:
		return dir
	var best := Vector3.ZERO
	var best_score := -1.0
	for f in fires:
		if not is_instance_valid(f):
			continue
		for flame in f.flames:
			if not is_instance_valid(flame) or flame.out:
				continue
			var to: Vector3 = flame.global_position - origin
			var d := to.length()
			if d > 34.0 or d < 0.4:
				continue
			var n := to / d
			var dot := dir.dot(n)
			if dot < 0.72:
				continue
			var score := dot - d * 0.008
			if score > best_score:
				best_score = score
				best = n
	if best_score < 0.0:
		return dir
	var blend := clampf(strength, 0.0, 1.0) * 0.5
	return dir.lerp(best, blend).normalized()


# ----------------------------------------------------------------------
# helping fire trucks
# ----------------------------------------------------------------------

func _update_assist_requests(delta: float) -> void:
	var gen = Game.world_generator
	var truck = Game.truck
	if gen == null or truck == null:
		return
	var player_abs: float = truck.position.x + gen.origin_offset
	for f in fires:
		if not is_instance_valid(f) or f.is_cleared or f.assisted:
			continue
		var fire_abs: float = f.global_position.x + gen.origin_offset
		var behind := (player_abs - fire_abs) * float(truck.facing)
		if behind > 18.0:
			if not _pending_assist.has(f.get_instance_id()):
				_pending_assist[f.get_instance_id()] = ASSIST_DELAY
			else:
				_pending_assist[f.get_instance_id()] -= delta
				if float(_pending_assist[f.get_instance_id()]) <= 0.0:
					_pending_assist.erase(f.get_instance_id())
					_send_assistant(f)
		else:
			_pending_assist.erase(f.get_instance_id())


func _send_assistant(fire: FireController) -> void:
	if not is_instance_valid(fire) or fire.is_cleared:
		return
	fire.assisted = true
	var a := AssistantTruck.new()
	add_child(a)
	a.setup(fire)
	_assistants.append(a)


func active_fire_count() -> int:
	return fires.size()
