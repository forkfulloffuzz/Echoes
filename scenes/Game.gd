extends Node2D

const TILE_SIZE = 32
const LEVEL_WIDTH = 20
const LEVEL_HEIGHT = 15

var player: Node2D
var rooms: Array[Rect2i] = []

func _ready():
	create_level()
	create_player()

func create_level():
	# Define rooms as rectangles (x, y, width, height)
	rooms = [
		Rect2i(1, 1, 4, 4),      # Top-left room
		Rect2i(8, 1, 4, 4),      # Top-middle room
		Rect2i(15, 1, 4, 4),     # Top-right room
		Rect2i(1, 8, 4, 4),      # Middle-left room
		Rect2i(8, 8, 4, 4),      # Middle room
		Rect2i(15, 8, 4, 4),     # Middle-right room
		Rect2i(1, 12, 4, 2),     # Bottom-left room
		Rect2i(8, 12, 4, 2),     # Bottom-middle room
		Rect2i(15, 12, 4, 2),    # Bottom-right room
	]

	# Create collision bodies for each room
	for room in rooms:
		var static_body = StaticBody2D.new()
		var collision_shape = CollisionShape2D.new()
		var rect_shape = RectangleShape2D.new()

		var room_rect = Rect2(Vector2(room.position) * TILE_SIZE, Vector2(room.size) * TILE_SIZE)
		rect_shape.size = room_rect.size

		collision_shape.shape = rect_shape
		collision_shape.position = room_rect.get_center()

		static_body.add_child(collision_shape)
		static_body.position = Vector2.ZERO
		add_child(static_body)

func create_player():
	player = CharacterBody2D.new()
	var script = load("res://scenes/Player.gd")
	player.set_script(script)
	player.position = Vector2(TILE_SIZE * 10, TILE_SIZE * 7)
	add_child(player)

func _process(delta):
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().quit()

	queue_redraw()

func _draw():
	# Draw background
	draw_rect(Rect2(Vector2.ZERO, Vector2(LEVEL_WIDTH, LEVEL_HEIGHT) * TILE_SIZE), Color.BLACK)

	# Draw rooms as boxes
	for room in rooms:
		var rect = Rect2(Vector2(room.position) * TILE_SIZE, Vector2(room.size) * TILE_SIZE)
		draw_rect(rect, Color.DIM_GRAY)
		draw_rect(rect, Color.WHITE, false, 2.0)

	# Draw player
	var player_size = 8
	draw_circle(player.position, player_size, Color.YELLOW)
