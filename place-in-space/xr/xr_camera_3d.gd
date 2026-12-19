extends XRCamera3D

@onready var menu: XRToolsViewport2DIn3D = $MainMenu
@onready var tooltip: XRToolsViewport2DIn3D = $Tooltip
@onready var right_hand: XRController3D = $"../RightHand"
@onready var left_hand: XRController3D = $"../LeftHand"

func _ready() -> void:
	right_hand.button_pressed.connect(_on_button_pressed)
	
	# this  hides the menu when the game starts
	Events.game_started.connect(
		func () :
			menu.hide()
	)
	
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

func _on_button_pressed(button: String) -> void:
	if button == "trigger_click":
		Events.right_hand_button_pressed.emit(right_hand.global_transform)
