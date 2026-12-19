extends CanvasLayer
## Gameplay UI. The world is the interface, so during play this layer is empty
## apart from the optional controller demonstration. Options opens the
## parental menu.

var demo: Control
var menu: Control


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS

	demo = preload("res://scripts/ui/controller_demo.gd").new()
	demo.name = "ControllerDemo"
	add_child(demo)

	menu = preload("res://scripts/ui/parental_menu.gd").new()
	menu.name = "ParentalMenu"
	add_child(menu)
	menu.closed.connect(_on_menu_closed)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		if menu.visible:
			menu.close()
		else:
			menu.open()
			Game.set_paused(true)


func _on_menu_closed() -> void:
	Game.set_paused(false)


func is_menu_open() -> bool:
	return menu != null and menu.visible
