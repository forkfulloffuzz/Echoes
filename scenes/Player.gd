extends CharacterBody2D

@export var movement_speed: float = 200.0
@export var light_energy: float = 10.0
@export var light_fade_duration: float = 1.5
@export var show_constant_light: bool = false

var direction: Vector2 = Vector2.ZERO
var light_node: PointLight2D

func _ready():
	light_node = get_node("Light2D")
	if light_node == null:
		push_error("Light2D not found as child of Player")
	else:
		light_node.visible = show_constant_light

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
		if light_node:
			light_node.visible = show_constant_light

func create_ping_light():
	var light = PointLight2D.new()
	light.energy = light_energy
	light.color = Color.WHITE
	light.shadow_enabled = true
	light.global_position = global_position

	get_parent().add_child(light)

	var tween = light.create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(light, "energy", 0.0, light_fade_duration)
	tween.tween_callback(light.queue_free)

func update_position(delta):
	velocity = direction * movement_speed
	move_and_slide()

	# Clamp to level bounds
	var level_size = Vector2(20, 15) * 32
	position = position.clamp(Vector2.ZERO, level_size)
