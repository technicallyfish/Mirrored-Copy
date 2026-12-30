extends Node

@onready var mirror_grid = $Camera2D/mirrorGrid
@onready var player_grid = $Camera2D/playerGrid

@onready var mirror = $mirror

var total_blocks = 4

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_grid.grid_updated.connect(_on_player_grid_updated)
	new_game()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# level functions
func new_game():
	player_grid.clear_grid()
	mirror_grid.clear_grid()
	mirror_grid.generate_mirror(mirror)
	mirror_grid.generate_blocks(total_blocks)
	
func _on_player_grid_updated() -> void:
	if player_grid.grid_data == mirror_grid.mirrored_grid_data:
		print("yay we have a winner")
		await get_tree().create_timer(0.5).timeout
		# remember to add a way to stop clicks between levels
		new_game()
