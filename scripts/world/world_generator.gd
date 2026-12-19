class_name WorldGenerator
extends Node3D
## Streams chunks in ahead of the player and unloads them behind. Chunk content
## is a pure function of the chunk index, so the city is identical every time
## you come back - and it works in both directions forever.

const AHEAD := 3
const BEHIND := 2
const MAX_SPAWNS_PER_FRAME := 1

var main: Node3D
var chunks: Dictionary = {}
var origin_offset := 0.0
var _center := 999999
var _pending: Array = []


func setup(m: Node3D) -> void:
	main = m
	origin_offset = m.origin_offset


func _process(_delta: float) -> void:
	if main == null or main.truck == null:
		return
	var px: float = main.truck.position.x + origin_offset
	var c := int(floor(px / WorldChunk.LENGTH))
	if c != _center:
		_center = c
		_refresh_list()
	if not _pending.is_empty():
		var n := mini(MAX_SPAWNS_PER_FRAME, _pending.size())
		for i in range(n):
			_spawn(_pending.pop_front())


func _refresh_list() -> void:
	for i in range(_center - BEHIND, _center + AHEAD + 1):
		if not chunks.has(i) and not _pending.has(i):
			_pending.append(i)
	for i in chunks.keys():
		if i < _center - BEHIND - 1 or i > _center + AHEAD + 1:
			_despawn(i)


func _spawn(i: int) -> void:
	if chunks.has(i):
		return
	var ch := WorldChunk.new()
	ch.name = "Chunk%d" % i
	ch.position = Vector3(i * WorldChunk.LENGTH - origin_offset, 0, 0)
	add_child(ch)
	ch.build(i, self)
	chunks[i] = ch


func _despawn(i: int) -> void:
	if not chunks.has(i):
		return
	var ch: WorldChunk = chunks[i]
	chunks.erase(i)
	ch.queue_free()


func on_origin_shift(s: float) -> void:
	origin_offset -= s
	for i in chunks:
		var ch: WorldChunk = chunks[i]
		ch.position.x = i * WorldChunk.LENGTH - origin_offset


## All fire sites within a world-x range, used by the emergency manager.
func fire_sites_near(world_x: float, radius: float) -> Array:
	var out: Array = []
	for i in chunks:
		var ch: WorldChunk = chunks[i]
		var cx: float = ch.position.x + origin_offset + WorldChunk.LENGTH * 0.5
		if absf(cx - world_x) > radius + WorldChunk.LENGTH:
			continue
		for site in ch.fire_site_positions():
			var p: Vector3 = site["pos"]
			if absf(p.x + origin_offset - world_x) <= radius:
				out.append(site)
	return out


func chunk_at(world_x: float) -> WorldChunk:
	var i := int(floor(world_x / WorldChunk.LENGTH))
	return chunks.get(i, null)


func active_chunk_count() -> int:
	return chunks.size()
