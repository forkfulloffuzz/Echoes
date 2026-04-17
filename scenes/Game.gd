extends Node2D

@export var tilemap_width: int = 50
@export var tilemap_height: int = 50
@export var tile_size: int = 32

var tiles: Array[Vector2i] = []
var tile_dict: Dictionary = {}  # For fast lookup
var ripples: Array[Ripple] = []

class Ripple:
	var origin: Vector2i
	var current_radius: float
	var max_radius: float
	var expansion_speed: float
	var color: Color
	var start_time: float
	var decay_duration: float

	func _init(origin: Vector2i, max_radius: float, expansion_speed: float, color: Color, decay_duration: float):
		self.origin = origin
		self.current_radius = 0.0
		self.max_radius = max_radius
		self.expansion_speed = expansion_speed
		self.color = color
		self.start_time = Time.get_ticks_msec() / 1000.0
		self.decay_duration = decay_duration

	func is_active() -> bool:
		var elapsed = (Time.get_ticks_msec() / 1000.0) - start_time
		return elapsed < decay_duration

	func get_alpha() -> float:
		var elapsed = (Time.get_ticks_msec() / 1000.0) - start_time
		return max(0.0, 1.0 - (elapsed / decay_duration))

func _ready():
	tile_size = maxi(1, roundi(get_viewport().get_visible_rect().size.x / tilemap_width))
	create_level()
	add_child(create_player())

func create_level():
	# Create a grid of tiles
	for x in range(tilemap_width):
		for y in range(tilemap_height):
			var pos = Vector2i(x, y)
			tiles.append(pos)
			tile_dict[pos] = true

	# Create simple layout: rooms and hallways
	# Room 1: (5-15, 5-15) - left room
	add_room(5, 5, 11, 11)
	# Room 2: (35-45, 5-15) - right room
	add_room(35, 5, 11, 11)
	# Room 3: (5-15, 35-45) - bottom left
	add_room(5, 35, 11, 11)
	# Horizontal hallway connecting rooms
	add_hallway(15, 8, 35, 8)
	# Vertical hallway
	add_hallway(8, 15, 8, 35)

func add_room(x: int, y: int, width: int, height: int):
	for rx in range(x, x + width):
		for ry in range(y, y + height):
			if rx < tilemap_width and ry < tilemap_height:
				var pos = Vector2i(rx, ry)
				if pos not in tile_dict:
					tiles.append(pos)
					tile_dict[pos] = true

func add_hallway(x1: int, y1: int, x2: int, y2: int):
	# Draw a line of tiles from (x1,y1) to (x2,y2)
	var diff = Vector2i(x2 - x1, y2 - y1)
	var steps = maxi(abs(diff.x), abs(diff.y))

	if steps == 0:
		return

	var step = diff / steps
	var current = Vector2i(x1, y1)

	for i in range(steps):
		if current.x >= 0 and current.x < tilemap_width and current.y >= 0 and current.y < tilemap_height:
			if current not in tile_dict:
				tiles.append(current)
				tile_dict[current] = true
		current += step

func create_player() -> Node2D:
	var player_scene = load("res://scenes/Player.tscn")
	if player_scene:
		return player_scene.instantiate()

	# Fallback: create player script directly
	var player = Node2D.new()
	var script = load("res://scenes/Player.gd")
	player.set_script(script)
	player.position = Vector2(tilemap_width / 2 * tile_size, tilemap_height / 2 * tile_size)
	return player

func trigger_ping(world_pos: Vector2):
	var tile_pos = world_to_tile(world_pos)
	var ripple = Ripple.new(
		tile_pos,
		20.0,  # max_radius in tiles
		15.0,  # expansion_speed in tiles/sec
		Color.CYAN,  # color
		1.0    # decay_duration in seconds
	)
	ripples.append(ripple)

func world_to_tile(world_pos: Vector2) -> Vector2i:
	return Vector2i(world_pos / tile_size).clamp(Vector2i.ZERO, Vector2i(tilemap_width - 1, tilemap_height - 1))

func tile_to_world(tile_pos: Vector2i) -> Vector2:
	return Vector2(tile_pos) * tile_size

func _process(delta):
	# Update ripples - remove inactive ones
	var active_ripples: Array[Ripple] = []
	for ripple in ripples:
		if ripple.is_active():
			active_ripples.append(ripple)
	ripples = active_ripples

	# Calculate tile visibility
	var visible_tiles = calculate_visible_tiles()
	queue_redraw()

	# Debug info
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().quit()

func calculate_visible_tiles() -> Array[Vector2i]:
	var visible: Array[Vector2i] = []

	for ripple in ripples:
		var elapsed = (Time.get_ticks_msec() / 1000.0) - ripple.start_time
		ripple.current_radius = min(ripple.max_radius, elapsed * ripple.expansion_speed)

		for tile_pos in tiles:
			var distance = tile_pos.distance_to(ripple.origin)
			if distance <= ripple.current_radius + 1.0:  # +1.0 for ripple width
				if tile_pos not in visible:
					visible.append(tile_pos)

	return visible

func _draw():
	# Draw darkness (black background)
	draw_rect(Rect2(Vector2.ZERO, Vector2(tilemap_width, tilemap_height) * tile_size), Color.BLACK)

	# Draw visible tiles
	var visible = calculate_visible_tiles()
	for tile_pos in visible:
		var tile_world_pos = tile_to_world(tile_pos)
		draw_rect(Rect2(tile_world_pos, Vector2(tile_size, tile_size)), Color.GRAY)

	# Draw ripples
	for ripple in ripples:
		var elapsed = (Time.get_ticks_msec() / 1000.0) - ripple.start_time
		ripple.current_radius = min(ripple.max_radius, elapsed * ripple.expansion_speed)

		var ripple_world_pos = tile_to_world(ripple.origin)
		var ripple_radius = ripple.current_radius * tile_size
		var ripple_color = ripple.color
		ripple_color.a = ripple.get_alpha() * 0.6

		draw_circle(ripple_world_pos + Vector2(tile_size / 2, tile_size / 2), ripple_radius, ripple_color)
	
	# Draw player (yellow circle)
	if has_node("Player"):
		var player = get_node("Player")
		draw_circle(player.position + Vector2(tile_size / 2, tile_size / 2), 3, Color.YELLOW)
