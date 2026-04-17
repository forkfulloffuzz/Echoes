extends CharacterBody2D

@export var movement_speed: float = 200.0

var direction: Vector2 = Vector2.ZERO

func _ready():
	# Create collision shape if not already present
	if get_child_count() == 0:
		var collision_shape = CollisionShape2D.new()
		var circle_shape = CircleShape2D.new()
		circle_shape.radius = 8.0
		collision_shape.shape = circle_shape
		add_child(collision_shape)

func _process(delta):
	handle_input()
	update_position(delta)

func handle_input():
	direction = Vector2.ZERO

	if Input.is_action_pressed("ui_right"):
		direction.x += 1
	if Input.is_action_pressed("ui_left"):
		direction.x -= 1
	if Input.is_action_pressed("ui_down"):
		direction.y += 1
	if Input.is_action_pressed("ui_up"):
		direction.y -= 1

	if direction.length() > 0:
		direction = direction.normalized()

func update_position(delta):
	velocity = direction * movement_speed
	move_and_slide()

	# Clamp to level bounds
	var level_size = Vector2(20, 15) * 32
	position = position.clamp(Vector2.ZERO, level_size)
