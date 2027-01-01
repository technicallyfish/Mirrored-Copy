extends Sprite2D

signal grid_updated

@export var single_mirror_mode : bool = true

@export var is_player_grid : bool

@export var is_x_grid : bool
@export var is_y_grid : bool
@export var is_xy_pos_grid : bool
@export var is_xy_neg_grid : bool

@export var target_block_scene : PackedScene
@export var mirror_block_scene : PackedScene
@export var player_block_scene : PackedScene

@export var default_grid_texture : Texture2D
@export var mirror_grid_texture : Texture2D

#@export var default_block_texture : Texture2D
#@export var mirror_block_texture : Texture2D

var grid_data : Array
var grid_coords : Array
var mirrored_grid_data : Array
var grid_pos : Vector2i
var global_pos : Vector2i
var grid_size : int
var cell_size : int

#var mirror_location

var placed = 1
var empty = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if single_mirror_mode:
		is_x_grid = false
		is_y_grid = false
		is_xy_pos_grid = false
		is_xy_neg_grid = false
	grid_size = texture.get_width()
	cell_size = grid_size / 3
	clear_grid()

func change_texture(clear: bool) -> void:
	if clear:
		texture = default_grid_texture
	else:
		texture = mirror_grid_texture

func generate_mirror(mirror, mirror_location) -> void:
	#if not single_mirror_mode: 
		#return;
	#mirror_location = randi() % 8
	print(mirror_location)
	# start left, move clockwise
	if mirror_location == 0 or mirror_location == 4:
		is_x_grid = true
		if mirror_location == 0:
			mirror.rotation_degrees = 0
			mirror.position = Vector2(-25, 300)
		else:
			mirror.rotation_degrees = 0
			mirror.position = Vector2(625, 300)
	elif mirror_location == 2 or mirror_location == 6:
		is_y_grid = true
		if mirror_location == 2:
			mirror.rotation_degrees = 90
			mirror.position = Vector2(300, -25)
		else:
			mirror.rotation_degrees = 90
			mirror.position = Vector2(300, 625)
	elif mirror_location == 1 or mirror_location == 5:
		is_xy_pos_grid = true
		if mirror_location == 1:
			mirror.rotation_degrees = 45
			mirror.position = Vector2(-25, -25)
		else:
			mirror.rotation_degrees = 45
			mirror.position = Vector2(625, 625)
	else:
		is_xy_neg_grid = true
		if mirror_location == 3:
			mirror.rotation_degrees = 135
			mirror.position = Vector2(625, -25)
		else:
			mirror.rotation_degrees = 135
			mirror.position = Vector2(-25, 625)

# level functions
func clear_grid():
	if single_mirror_mode:
		is_x_grid = false
		is_y_grid = false
		is_xy_pos_grid = false
		is_xy_neg_grid = false
	grid_data = [[0, 0, 0], [0, 0, 0], [0, 0, 0]]
	for child in get_children():
		child.queue_free()

func generate_blocks(total_blocks, grid_mirror_match):
	if is_player_grid:
		return
	
	var blocks_placed_count = 0
	
	while blocks_placed_count < total_blocks:
		var grid_x = randi() % 3 
		var grid_y = randi() % 3
		
		if grid_data[grid_y][grid_x] == empty:
			grid_data[grid_y][grid_x] = placed
			place_block(Vector2i(grid_x * cell_size, grid_y * cell_size), grid_mirror_match)
			blocks_placed_count += 1
	generate_mirrored_grid_data()

func generate_mirrored_grid_data():
	mirrored_grid_data = grid_data.duplicate(true)
	if is_xy_neg_grid || is_xy_pos_grid:
		for grid_y in range(3):
			for grid_x in range(3):
				mirrored_grid_data[grid_x][grid_y] = grid_data[grid_y][grid_x]
					
	if is_x_grid || is_xy_pos_grid:
		for grid_y in range(3):
			var og_left = mirrored_grid_data[grid_y][0]
			mirrored_grid_data[grid_y][0] = mirrored_grid_data[grid_y][2]
			mirrored_grid_data[grid_y][2] = og_left
			
	if is_y_grid || is_xy_pos_grid:
		for grid_x in range(3):
			var og_top = mirrored_grid_data[0][grid_x]
			mirrored_grid_data[0][grid_x] = mirrored_grid_data[2][grid_x]
			mirrored_grid_data[2][grid_x] = og_top
		
# player functions
func _input(event: InputEvent) -> void:
	if not is_player_grid:
		return
	
	if event.is_action_pressed("place"):
		global_pos = get_global_mouse_position()
		if (global_pos.x >= 0) and (global_pos.x < grid_size) and (global_pos.y >= 0) and (global_pos.y < grid_size):
			grid_pos = Vector2i(global_pos / cell_size)
			if grid_data[grid_pos.y][grid_pos.x] == empty:
				grid_data[grid_pos.y][grid_pos.x] = placed
				place_block(grid_pos * cell_size, false)
				print(grid_data)
			else:
				grid_data[grid_pos.y][grid_pos.x] = empty
				remove_block(grid_pos * cell_size)
				print(grid_data)
			grid_updated.emit()
	
func place_block(position, grid_mirror_match):
	var block
	if is_player_grid:
		block = player_block_scene.instantiate()
	elif grid_mirror_match: 
		block = mirror_block_scene.instantiate()
	else:
		block = target_block_scene.instantiate()
	block.name = "block_%d_%d" % [position.x, position. y]
	block.position = position - Vector2i(cell_size, cell_size)
	add_child(block)
		
func remove_block(position):
	var placed_block = get_node_or_null("block_%d_%d" % [position.x, position. y])
	if placed_block:
		placed_block.queue_free()
