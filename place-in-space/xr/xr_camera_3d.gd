extends XRCamera3D

@onready var menu: XRToolsViewport2DIn3D = $MainMenu
@onready var tooltip: XRToolsViewport2DIn3D = $Tooltip

func _ready() -> void:
	# deletes the tooltip after 16 seconds
	var timer := get_tree().create_timer(16.0)
	await timer.timeout
	tooltip.queue_free()

func _on_left_hand_button_pressed(action_name: String) -> void:
	# Toggle main menu
	if action_name == "menu_button":
		print("Menu button pressed")
		if menu.visible == true:
			menu.hide()
		else:
			menu.show()
