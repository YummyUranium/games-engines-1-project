extends Control

@export var start_btn: Button
@export var quit_btn: Button

func _ready() -> void:
	start_btn.pressed.connect(Events.game_started.emit)

func _on_quit_button_pressed() -> void:
	print("Quit button pressed")
	get_tree().quit()

# TODO: add music in future
