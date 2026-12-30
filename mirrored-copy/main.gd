extends Node

@onready var grid = $Camera2D/grid

var grid_pos: Vector2i
var global_pos: Vector2i
var grid_size: int
var cell_size: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grid_size = $Camera2D/grid.texture.get_width()
	cell_size = grid_size / 3


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("place"):
		global_pos = grid.get_global_mouse_position()
		if (global_pos.x >= 0) and (global_pos.x < grid_size):
			grid_pos = Vector2i(global_pos / cell_size)
			print(grid_pos)
