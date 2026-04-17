extends Node2D

@export var tilemap_width: int = 50
@export var tilemap_height: int = 50
@export var tile_size: int = 32

var tiles: Array[Vector2i] = []
var tile_dict: Dictionary = {}  # For fast lookup
var pings: Array[Dictionary] = []  # Array of {id, emitters, visited}
var next_ping_id: int = 0
var visible_sound_tiles: Dictionary = {}  # pos -> {strength, created_time}
var material_propagatability: Dictionary = {}  # pos -> 0.0-1.0

var propagation_interval: float = 0.05  # seconds between propagation ticks
var decay_interval: float = 0.1  # seconds between decay ticks
var decay_duration: float = 2.0  # seconds before tiles fade away
var last_propagation_time: float = 0.0
var last_decay_time: float = 0.0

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
			material_propagatability[pos] = 0.8  # Default propagatability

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
	var ping_id = next_ping_id
	next_ping_id += 1

	pings.append({
		"id": ping_id,
		"emitters_by_depth": {0: [{"pos": tile_pos, "strength": 1.0}]},
		"visited": {tile_pos: true},
		"current_depth": 0
	})

func world_to_tile(world_pos: Vector2) -> Vector2i:
	return Vector2i(world_pos / tile_size).clamp(Vector2i.ZERO, Vector2i(tilemap_width - 1, tilemap_height - 1))

func tile_to_world(tile_pos: Vector2i) -> Vector2:
	return Vector2(tile_pos) * tile_size

func _process(delta):
	var current_time = Time.get_ticks_msec() / 1000.0

	# Propagate on interval
	if current_time - last_propagation_time >= propagation_interval:
		propagate_sound()
		last_propagation_time = current_time

	# Decay on interval
	if current_time - last_decay_time >= decay_interval:
		decay_sound()
		last_decay_time = current_time

	queue_redraw()

	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().quit()

func propagate_sound():
	var active_pings: Array[Dictionary] = []

	for ping in pings:
		if ping["current_depth"] not in ping["emitters_by_depth"]:
			continue

		var emitters_at_depth = ping["emitters_by_depth"][ping["current_depth"]]
		if emitters_at_depth.is_empty():
			continue

		active_pings.append(ping)

		# Process all emitters at this depth
		for emitter in emitters_at_depth:
			var pos = emitter["pos"]
			var strength = emitter["strength"]

			# Add to visible tiles (additive strength)
			if pos in visible_sound_tiles:
				visible_sound_tiles[pos]["strength"] += strength
			else:
				visible_sound_tiles[pos] = {
					"strength": strength,
					"created_time": Time.get_ticks_msec() / 1000.0
				}

			# Queue neighbors for next depth
			if strength > 0.1:
				var neighbors = get_neighbors(pos)

				for neighbor_pos in neighbors:
					if neighbor_pos not in ping["visited"]:
						ping["visited"][neighbor_pos] = true
						var propagatability = material_propagatability[neighbor_pos]
						var offset = neighbor_pos - pos

						# Determine if cardinal or diagonal
						var is_diagonal = offset.x != 0 and offset.y != 0
						var next_depth: int
						var strength_multiplier: float

						if is_diagonal:
							next_depth = ping["current_depth"] + 2
							strength_multiplier = 0.7
						else:
							next_depth = ping["current_depth"] + 1
							strength_multiplier = 1.0

						if next_depth not in ping["emitters_by_depth"]:
							ping["emitters_by_depth"][next_depth] = []

						var new_strength = strength * propagatability * strength_multiplier
						ping["emitters_by_depth"][next_depth].append({"pos": neighbor_pos, "strength": new_strength})

		# Advance to next depth
		ping["current_depth"] += 1

	pings = active_pings

func decay_sound():
	var current_time = Time.get_ticks_msec() / 1000.0
	var tiles_to_remove = []

	for tile_pos in visible_sound_tiles:
		var tile_data = visible_sound_tiles[tile_pos]
		var age = current_time - tile_data["created_time"]

		if age >= decay_duration:
			tiles_to_remove.append(tile_pos)
		else:
			var fade = 1.0 - (age / decay_duration)
			tile_data["strength"] *= fade

	for tile_pos in tiles_to_remove:
		visible_sound_tiles.erase(tile_pos)

func get_neighbors(pos: Vector2i) -> Array[Vector2i]:
	var neighbors: Array[Vector2i] = []
	var directions = [
		Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT,
		Vector2i.UP + Vector2i.LEFT, Vector2i.UP + Vector2i.RIGHT,
		Vector2i.DOWN + Vector2i.LEFT, Vector2i.DOWN + Vector2i.RIGHT
	]

	for dir in directions:
		var neighbor = pos + dir
		if neighbor in tile_dict:
			neighbors.append(neighbor)

	return neighbors

func _draw():
	# Draw darkness (black background)
	draw_rect(Rect2(Vector2.ZERO, Vector2(tilemap_width, tilemap_height) * tile_size), Color.BLACK)

	# Draw visible tiles with strength-based coloring
	for tile_pos in visible_sound_tiles:
		var tile_data = visible_sound_tiles[tile_pos]
		var strength = tile_data["strength"]
		var tile_world_pos = tile_to_world(tile_pos)
		var color = Color.GRAY
		color.a = strength  # Alpha based on sound strength
		draw_rect(Rect2(tile_world_pos, Vector2(tile_size, tile_size)), color)

	# Draw player (yellow circle)
	if has_node("Player"):
		var player = get_node("Player")
		draw_circle(player.position + Vector2(tile_size / 2, tile_size / 2), 3, Color.YELLOW)
