extends Control

@export var start_btn: Button
@export var quit_btn: Button

func _ready() -> void:
	pass

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_start_button_pressed() -> void:
	print("Game started")
	pass # Replace with function body.
