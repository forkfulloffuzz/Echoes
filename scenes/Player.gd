extends CharacterBody2D

@export var movement_speed: float = 200.0
@export var light_energy: float = 10.0
@export var light_fade_duration: float = 1.5
@export var show_constant_light: bool = false

var direction: Vector2 = Vector2.ZERO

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

	# Ping with space
	if Input.is_action_just_pressed("ui_select"):
		create_ping_light()

	# Toggle constant light with L
	if Input.is_action_just_pressed("ui_focus_next"):
		show_constant_light = !show_constant_light

func create_ping_light():
	var ping_light_scene = load("res://scenes/PingLight.tscn")
	if ping_light_scene == null:
		push_error("PingLight scene not found")
		return

	var ping_light = ping_light_scene.instantiate()
	ping_light.initial_energy = light_energy
	ping_light.fade_duration = light_fade_duration
	ping_light.global_position = global_position
	ping_light.position = position

	get_parent().add_child(ping_light)

func update_position(delta):
	velocity = direction * movement_speed
	move_and_slide()

	# Clamp to level bounds
	var level_size = Vector2(20, 15) * 32
	position = position.clamp(Vector2.ZERO, level_size)
