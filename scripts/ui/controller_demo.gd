extends Control
## Optional, icon-only controller demonstration shown on launch. It disappears
## the moment the child touches anything - no reading required.

var _t := 0.0
var _visible_demo := true


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit()
	get_viewport().size_changed.connect(_fit)


func _fit() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	_t += delta
	if _visible_demo and InputManager.any_gameplay_input():
		hide_demo()
	queue_redraw()


func hide_demo() -> void:
	if not _visible_demo:
		return
	_visible_demo = false
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func(): visible = false)


func _draw() -> void:
	if not _visible_demo:
		return
	var vp := size
	var center := Vector2(vp.x * 0.5, vp.y * 0.78)
	var s := minf(vp.x, vp.y) / 560.0
	var pulse := 0.5 + 0.5 * sin(_t * 3.0)

	# soft backdrop
	draw_rect(Rect2(Vector2.ZERO, vp), Color(0.05, 0.10, 0.20, 0.28))

	# controller body
	var body := Rect2(center - Vector2(150, 46) * s, Vector2(300, 92) * s)
	draw_style_box(_rounded(Color(0.16, 0.18, 0.24, 0.92), 26 * s), body)

	# left stick (drive)
	var ls := center + Vector2(-78, 6) * s
	_draw_stick(ls, 26 * s, Color(0.35, 0.85, 1.0), pulse, true)
	# right stick (water)
	var rs := center + Vector2(78, -14) * s
	_draw_stick(rs, 26 * s, Color(0.45, 0.75, 1.0), fmod(pulse + 0.4, 1.0), false)

	# face buttons
	var btn_cols := [Color(0.4, 0.8, 1.0), Color(1.0, 0.45, 0.45), Color(1.0, 0.55, 0.85), Color(0.5, 0.95, 0.6)]
	var btn_pos := [Vector2(112, 18), Vector2(140, -2), Vector2(84, -2), Vector2(112, -22)]
	for i in range(4):
		var p: Vector2 = center + btn_pos[i] * s
		var glow := 0.5 + 0.5 * sin(_t * 2.2 + i * 1.4)
		draw_circle(p, (11 + glow * 3) * s, Color(btn_cols[i].r, btn_cols[i].g, btn_cols[i].b, 0.35 + glow * 0.4))
		draw_circle(p, 8 * s, btn_cols[i])

	# shoulder buttons
	draw_style_box(_rounded(Color(0.95, 0.75, 0.25, 0.85), 8 * s),
		Rect2(center + Vector2(-140, -62) * s, Vector2(52, 18) * s))
	draw_style_box(_rounded(Color(0.95, 0.75, 0.25, 0.85), 8 * s),
		Rect2(center + Vector2(88, -62) * s, Vector2(52, 18) * s))

	# motion arrows around the sticks
	_draw_arrow(ls + Vector2(-46, 0) * s, Vector2.LEFT, Color(0.5, 0.9, 1.0, 0.5 + pulse * 0.5), s)
	_draw_arrow(ls + Vector2(46, 0) * s, Vector2.RIGHT, Color(0.5, 0.9, 1.0, 0.5 + pulse * 0.5), s)
	for i in range(4):
		var a := TAU * i / 4.0 + _t * 1.2
		var dir := Vector2(cos(a), sin(a))
		_draw_arrow(rs + dir * 48 * s, dir, Color(0.55, 0.8, 1.0, 0.35 + 0.4 * pulse), s)

	# water droplets flying from the right stick
	for i in range(5):
		var k := fmod(_t * 0.7 + i * 0.2, 1.0)
		var p := rs + Vector2(60 + k * 150, -40 - sin(k * PI) * 90) * s
		draw_circle(p, (5 - k * 3) * s, Color(0.45, 0.8, 1.0, 1.0 - k))


func _draw_stick(c: Vector2, r: float, col: Color, pulse: float, horizontal: bool) -> void:
	draw_circle(c, r * (1.15 + pulse * 0.12), Color(col.r, col.g, col.b, 0.18 + pulse * 0.18))
	draw_circle(c, r, Color(0.10, 0.12, 0.16))
	draw_circle(c, r * 0.72, col)
	var off := Vector2(sin(_t * 2.0) * r * 0.35, 0) if horizontal else Vector2(cos(_t * 2.4), sin(_t * 2.4)) * r * 0.3
	draw_circle(c + off, r * 0.34, Color(1, 1, 1, 0.85))


func _draw_arrow(p: Vector2, dir: Vector2, col: Color, s: float) -> void:
	var tip := p + dir * 14 * s
	var side := Vector2(-dir.y, dir.x) * 8 * s
	draw_colored_polygon(PackedVector2Array([tip, p + side, p - side]), col)


func _rounded(col: Color, radius: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.corner_radius_top_left = int(radius)
	sb.corner_radius_top_right = int(radius)
	sb.corner_radius_bottom_left = int(radius)
	sb.corner_radius_bottom_right = int(radius)
	return sb
