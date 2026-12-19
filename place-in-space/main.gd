extends Node3D

var xr_interface: XRInterface
@onready var vehicles: Node3D = $Content/Vehicles
@onready var key: Node3D = $Interactables/Key
@onready var pizza: Node3D = $Interactables/Pizza
@onready var player_origin: XROrigin3D = $XROrigin3D
@onready var game_label: Label3D = $XROrigin3D/GameHintLabel
@onready var arrow: Node3D = $XROrigin3D/GuideArrow
@onready var glow: Material = preload("res://glow.tres")
var controller: XRController3D
var target_car: Node3D

const HOVER_VEHICLE_SCRIPT = preload("res://hover_vehicle.gd")
const SPIN_SPEED: float = 0.8

enum Gamestate { NOT_PLAYING, PLAYING_GET_KEYS, PLAYING_GET_PIZZA, PLAYING_GUESS_DIRECTION, PLAYING_ENDING}
var state: Gamestate = Gamestate.NOT_PLAYING

@export var min_distance: float = 80.0
var arrow_target: Node3D
var rotating_pizza: bool

func _ready() -> void:
	xr_interface = XRServer.find_interface("OpenXR")
	
	if xr_interface and xr_interface.is_initialized():
		print("OpenXR initialised successfully")
		
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		
		get_viewport().use_xr = true
	else:
		print("OpenXR not initialised, please check if your headset is connected")
	
	# loops over ever vehicle and attaches script to connect signal
	# it is necessary to enable collision on a ui layer for the glow effect to happen
	for vehicle in get_tree().get_nodes_in_group("cars"):
		vehicle.set_script(HOVER_VEHICLE_SCRIPT)
		vehicle.set_collision_layer_value(21, true)
		vehicle.pointer_event.connect(_on_pointer_event)
	
	Events.game_started.connect(_start_game)
	Events.right_hand_button_pressed.connect(_on_button_pressed)
	key.picked_up.connect(_on_keys_picked_up)
	rotating_pizza = true
	pizza.picked_up.connect(_on_pizza_picked_up)
	pizza.hide()
	key.show()
	arrow.hide()
	arrow_target = key

func _process(delta: float) -> void:
	key.get_child(0).rotate_y(SPIN_SPEED * delta)
	if rotating_pizza:
		pizza.get_child(0).rotate_y(SPIN_SPEED * delta)
	arrow.look_at(arrow_target.global_position)

func _start_game() -> void:
	print("game started")
	game_label.text = "Game started. Get your keys from your car. Remember where your car is!"
	
	# if restarting game, resets glow on previous car before assigning new one
	if target_car:
		_set_glow(target_car, false)
	target_car = get_tree().get_nodes_in_group("vehicles").pick_random()
	key.global_position = target_car.global_position + Vector3(2, 2, 2)
	print("key position = " + str(key.global_position))
	
	arrow_target = key
	arrow.show()
	key.show()
	
	state = Gamestate.PLAYING_GET_KEYS

func _on_keys_picked_up(_pickable) -> void:
	if state != Gamestate.PLAYING_GET_KEYS:
		return
	
	key.hide()
	
	print("keys picked up, getting pizza")
	game_label.text = "Go get the pizza!"
	
	arrow_target = pizza
	
	var distance := get_tree().get_nodes_in_group("pizza_spots").filter(
		func(s): return s.global_position.distance_to(target_car.global_position) > min_distance
	)
	pizza.global_position = distance.pick_random().global_position
	pizza.show()
	state = Gamestate.PLAYING_GET_PIZZA

func _on_pizza_picked_up(_pickable) -> void:
	
	if state != Gamestate.PLAYING_GET_PIZZA:
		return
	
	print("pizza picked up")
	game_label.text = "Now pull the right trigger in the direction your car is in"
	
	rotating_pizza = false
	arrow.hide()
	state = Gamestate.PLAYING_GUESS_DIRECTION

func _on_button_pressed(controller_transform: Transform3D) -> void:
	if state != Gamestate.PLAYING_GUESS_DIRECTION:
		return
	var player_guess := -controller_transform.basis.z
	var car_direction := target_car.global_position - controller_transform.origin
	player_guess.y = 0.0
	car_direction.y = 0.0
	var guess_error: int = int(rad_to_deg(player_guess.angle_to(car_direction)))
	
	if guess_error == 0:
		game_label.text = "You guessed perfectly! Congrats. Open the menu and start again!"
	else:
		game_label.text = "You were off by %d degrees. Open the menu and try again!" % guess_error
	
	_set_glow(target_car, true)
	state = Gamestate.NOT_PLAYING

func _on_pointer_event(event: XRToolsPointerEvent) -> void:
	if state >= Gamestate.PLAYING_GET_PIZZA:
		return
	print("pointer pointed at " + str(event.target.get_parent()))
	match event.event_type:
		XRToolsPointerEvent.Type.ENTERED:
			_set_glow(event.target, true)
		XRToolsPointerEvent.Type.EXITED:
			_set_glow(event.target, false)

func _set_glow(vehicle: Node3D, glow_on: bool) -> void:
	var nodes := vehicle.find_children("*", "MeshInstance3D", true, false)
	
	if glow_on == true:
		for node in nodes:
			# this sets the material to glow when the pointer enters the area, and stop glowing when it leaves
			node.material_overlay = glow
	else:
		for node in nodes:
			node.material_overlay = null
