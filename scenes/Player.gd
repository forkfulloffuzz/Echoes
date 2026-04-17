extends Node2D

@export var movement_speed: float = 100.0
@export var stealth_crawl_speed: float = 30.0

var velocity: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.ZERO
var is_crawling: bool = false
var game_manager: Node2D

func _ready():
	game_manager = get_parent()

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

	# Normalize direction for consistent diagonal movement
	if direction.length() > 0:
		direction = direction.normalized()

	# Toggle stealth crawl with Shift
	if Input.is_action_just_pressed("ui_shift"):
		is_crawling = !is_crawling

	# Ping (spacebar) - triggers sound ripple from player position
	if Input.is_action_just_pressed("ui_select"):
		if game_manager:
			game_manager.trigger_ping(position)

func update_position(delta):
	var current_speed = stealth_crawl_speed if is_crawling else movement_speed
	velocity = direction * current_speed
	position += velocity * delta

	# Clamp to tilemap bounds
	var tilemap_size = Vector2(game_manager.tilemap_width, game_manager.tilemap_height) * game_manager.tile_size
	position = position.clamp(Vector2.ZERO, tilemap_size - Vector2(game_manager.tile_size, game_manager.tile_size))
