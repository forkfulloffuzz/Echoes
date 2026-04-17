extends PointLight2D

@export var initial_energy: float = 10.0
@export var fade_duration: float = 4.0

func _ready():
	energy = initial_energy
	scale = Vector2(1.0, 1.0)
	texture_scale = 0.1

	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)

	# Fade energy to 0
	tween.tween_property(self, "energy", 0.0, fade_duration)
	# Expand texture scale outward
	tween.tween_property(self, "texture_scale", 3.0, fade_duration)

	tween.set_parallel(false)
	tween.tween_callback(queue_free)
