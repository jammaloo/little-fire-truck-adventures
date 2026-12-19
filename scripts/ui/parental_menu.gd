extends Control
## Parental settings menu. Opened with Options / Escape. Everything is saved
## locally. Restart and Quit require a deliberate hold.

signal closed

var _root: VBoxContainer
var _first_focus: Control
var _hold_button: Button
var _hold_progress: ProgressBar
var _hold_time := 0.0
var _hold_action := ""
var _holding := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_fit()
	get_viewport().size_changed.connect(_fit)
	_build()


func _fit() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.07, 0.14, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(560, 0)
	panel.position = Vector2(0, 0)
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(520, 520)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)

	_root = VBoxContainer.new()
	_root.add_theme_constant_override("separation", 8)
	_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_root)

	_add_title("Little Fire Truck - Grown-ups")
	_add_button("Resume playing", _on_resume)

	_add_title("Sound")
	_add_slider("Music", Settings.music_volume, 0.0, 1.0, 0.05,
		func(v): Settings.music_volume = v; Settings.apply_audio())
	_add_slider("Sound effects", Settings.sfx_volume, 0.0, 1.0, 0.05,
		func(v): Settings.sfx_volume = v; Settings.apply_audio())
	_add_slider("Sirens", Settings.siren_volume, 0.0, 1.0, 0.05,
		func(v): Settings.siren_volume = v; Settings.apply_audio())

	_add_title("Controls")
	_add_slider("Stick sensitivity", Settings.sensitivity, 0.4, 2.0, 0.05,
		func(v): Settings.sensitivity = v)
	_add_slider("Stick dead zone", Settings.deadzone, 0.05, 0.45, 0.01,
		func(v): Settings.deadzone = v)
	_add_slider("Aim assistance", Settings.aim_assist, 0.0, 1.0, 0.05,
		func(v): Settings.aim_assist = v)

	_add_title("Game")
	_add_slider("Driving speed", Settings.drive_speed, 0.4, 1.8, 0.05,
		func(v): Settings.drive_speed = v)
	_add_slider("Emergency frequency", Settings.emergency_frequency, 0.2, 2.5, 0.1,
		func(v): Settings.emergency_frequency = v)
	_add_slider("Camera zoom", Settings.camera_zoom, 0.6, 1.6, 0.05,
		func(v):
			Settings.camera_zoom = v
			if Game.camera:
				Game.camera.set_zoom_multiplier(v))

	_add_title("World")
	_add_toggle("Day and night cycle", Settings.day_night_enabled,
		func(v): Settings.day_night_enabled = v)
	_add_toggle("Weather", Settings.weather_enabled,
		func(v): Settings.weather_enabled = v)
	_add_toggle("Reduced flashing lights", Settings.reduced_flashing,
		func(v): Settings.reduced_flashing = v)
	_add_toggle("Fullscreen", Settings.fullscreen,
		func(v): Settings.fullscreen = v; Settings.apply_display())

	_add_title("Danger zone")
	_add_hold_button("Restart world", "restart")
	_add_hold_button("Quit game", "quit")

	_hold_progress = ProgressBar.new()
	_hold_progress.max_value = 1.0
	_hold_progress.value = 0.0
	_hold_progress.show_percentage = false
	_hold_progress.custom_minimum_size = Vector2(0, 8)
	_hold_progress.visible = false
	_root.add_child(_hold_progress)


func _add_title(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	l.custom_minimum_size = Vector2(0, 30)
	_root.add_child(l)


func _add_slider(label: String, value: float, min_v: float, max_v: float, step: float, cb: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(230, 0)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = min_v
	s.max_value = max_v
	s.step = step
	s.value = value
	s.custom_minimum_size = Vector2(240, 26)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.focus_mode = Control.FOCUS_ALL
	s.value_changed.connect(func(v): cb.call(v); Settings.save_settings())
	row.add_child(s)
	_root.add_child(row)
	if _first_focus == null:
		_first_focus = s


func _add_toggle(label: String, value: bool, cb: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(230, 0)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	var c := CheckButton.new()
	c.button_pressed = value
	c.focus_mode = Control.FOCUS_ALL
	c.toggled.connect(func(v): cb.call(v); Settings.save_settings())
	row.add_child(c)
	_root.add_child(row)
	if _first_focus == null:
		_first_focus = c


func _add_button(label: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(0, 38)
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(cb)
	_root.add_child(b)
	if _first_focus == null:
		_first_focus = b


func _add_hold_button(label: String, action: String) -> void:
	var b := Button.new()
	b.text = "%s  (hold)" % label
	b.custom_minimum_size = Vector2(0, 38)
	b.focus_mode = Control.FOCUS_ALL
	b.button_down.connect(func(): _holding = true; _hold_action = action; _hold_time = 0.0)
	b.button_up.connect(func(): _holding = false; _hold_time = 0.0; _hold_progress.visible = false)
	_root.add_child(b)


func open() -> void:
	visible = true
	_hold_time = 0.0
	_holding = false
	if _first_focus:
		_first_focus.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func _on_resume() -> void:
	close()


func _process(delta: float) -> void:
	if not visible:
		return
	if _holding:
		_hold_time += delta
		_hold_progress.visible = true
		_hold_progress.value = clampf(_hold_time / 1.6, 0.0, 1.0)
		if _hold_time >= 1.6:
			_holding = false
			_hold_progress.visible = false
			if _hold_action == "restart":
				Settings.save_settings()
				Game.restart_world()
			elif _hold_action == "quit":
				Game.quit_game()
			_hold_action = ""
