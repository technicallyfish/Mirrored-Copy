extends Node

@onready var grid = $Camera2D/grid

@export var blue_block_scene : PackedScene
@export var yellow_block_scene : PackedScene

var grid_data : Array
var grid_pos : Vector2i
var global_pos : Vector2i
var grid_size : int
var cell_size : int

var placed
var empty

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grid_size = $Camera2D/grid.texture.get_width()
	cell_size = grid_size / 3
	new_game()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("place"):
		global_pos = grid.get_global_mouse_position()
		if (global_pos.x >= 0) and (global_pos.x < grid_size):
			grid_pos = Vector2i(global_pos / cell_size)
			if grid_data[grid_pos.y][grid_pos.x] == empty:
				grid_data[grid_pos.y][grid_pos.x] = placed
				place_block(grid_pos * cell_size)
				print(grid_data)
			else:
				grid_data[grid_pos.y][grid_pos.x] = empty
				remove_block(grid_pos * cell_size)
				print(grid_data)

func new_game():
	placed = 1
	empty = 0
	grid_data = [[0, 0, 0], [0, 0, 0], [0, 0, 0]]
	
func place_block(position):
		var blue_block = blue_block_scene.instantiate()
		blue_block.name = "block_%d_%d" % [position.x, position. y]
		blue_block.position = position - Vector2i(cell_size, cell_size)
		
		grid.add_child(blue_block)
		
func remove_block(position):
		var placed_block = grid.get_node_or_null("block_%d_%d" % [position.x, position. y])
		if placed_block:
			placed_block.queue_free()
