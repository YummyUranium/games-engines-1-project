extends Node3D

var xr_interface: XRInterface
@onready var vehicles: Node3D = $Content/Vehicles

const GLOW = preload("res://glow.tres")
const HOVER_VEHICLE_SCRIPT = preload("res://hover_vehicle.gd")

func _ready() -> void:
	xr_interface = XRServer.find_interface("OpenXR")
	
	if xr_interface and xr_interface.is_initialized():
		print("OpenXR initialised successfully")
		
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		
		get_viewport().use_xr = true
	else:
		print("OpenXR not initialised, please check if your headset is connected")
	
	# loops over ever vehicle and attaches script to connect signal
	for vehicle in vehicles.find_children("*", "StaticBody3D", true, false):
		vehicle.set_script(HOVER_VEHICLE_SCRIPT)
		vehicle.pointer_event.connect(_on_pointer_event)

func _on_pointer_event(event: XRToolsPointerEvent) -> void:
	print("pointer pointed")
	match event.event_type:
		XRToolsPointerEvent.Type.ENTERED:
			_set_glow(event.target, GLOW)
		XRToolsPointerEvent.Type.EXITED:
			_set_glow(event.target, null)

func _set_glow(vehicle: Node3D, m: Material) -> void:
	var root := vehicle.get_parent()
	var nodes := root.find_children("*", "MeshInstance3D", true, false)
	nodes.append(root)
	for n in nodes:
		if n is MeshInstance3D:
			print("attempting to glow")
			n.material_overlay = m
