extends Node

@onready var mirror_grid1 = $Camera2D/mirrorGrid
@onready var mirror_grid2 = $Camera2D/mirrorGridNW
@onready var mirror_grid3 = $Camera2D/mirrorGridN
@onready var mirror_grid4 = $Camera2D/mirrorGridNE
@onready var mirror_grid5 = $Camera2D/mirrorGridE
@onready var mirror_grid6 = $Camera2D/mirrorGridSE
@onready var mirror_grid7 = $Camera2D/mirrorGridS
@onready var mirror_grid8 = $Camera2D/mirrorGridSW

@onready var player_grid = $Camera2D/playerGrid

@onready var mirror = $mirror

var mirror_grids = []
var mirror_grid
var total_blocks = 4
var grid_location = 0

var mirror_location

var grid_mirror_match : bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	mirror_grids = [mirror_grid1, mirror_grid2, mirror_grid3, mirror_grid4, mirror_grid5, mirror_grid6, mirror_grid7, mirror_grid8]
	player_grid.grid_updated.connect(_on_player_grid_updated)
	new_game()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# level functions
func new_game():
	grid_location = randi() % 8
	mirror_grid = mirror_grids[grid_location]
	
	mirror_location = randi() % 8
	
	if grid_location == mirror_location:
		grid_mirror_match = true
	else:
		grid_mirror_match = false
	
	player_grid.clear_grid()
	for grid in mirror_grids: 
		grid.change_texture(true)
		grid.clear_grid()
	mirror_grids[mirror_location].change_texture(false)
	mirror_grid.generate_mirror(mirror, mirror_location)
	mirror_grid.generate_blocks(total_blocks, grid_mirror_match)
	
func _on_player_grid_updated() -> void:
	if player_grid.grid_data == mirror_grid.mirrored_grid_data:
		print("yay we have a winner")
		await get_tree().create_timer(0.5).timeout
		# remember to add a way to stop clicks between levels
		new_game()
