extends PointLight2D

@export var initial_energy: float = 10.0
@export var fade_duration: float = 1.5

func _ready():
	energy = initial_energy

	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "energy", 0.0, fade_duration)
	tween.tween_callback(queue_free)
