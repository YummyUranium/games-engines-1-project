extends XRCamera3D

@onready var menu: XRToolsViewport2DIn3D = $MainMenu

func _on_left_hand_button_pressed(action_name: String) -> void:
	# Toggle main menu
	if action_name == "menu_button":
		print("Menu button pressed")
		if menu.visible == true:
			menu.hide()
		else:
			menu.show()


func _on_function_pointer_pointing_event(event: Variant) -> void:
	print("pointer pointing")
	print(event.target)
	pass # Replace with function body.
