extends CanvasLayer

@onready var slider: ColorRect = $Background/TimerSlider
@onready var bg: ColorRect = $Background
@onready var label: Label = $Background/Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(slider, "size", Vector2(0.0, 12.0), 15.0)
	tween.tween_interval(15.0)
	tween.parallel().tween_property(bg, "color", Color.TRANSPARENT, 1.0)
	tween.parallel().tween_property(slider, "color", Color.TRANSPARENT, 0.5)
	tween.parallel().tween_property(label, "modulate", Color.TRANSPARENT, 0.5)
	tween.tween_callback(self.queue_free)
