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

@onready var complete_round_ui = $complete_round_ui
@onready var round_time_label = $round_ui/Panel/time_label
@onready var rounds_completed_label = $round_ui/Panel/score_label

var time_elapsed = 0.0
var rounds_completed = 0

var round_over = false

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
	if not round_over:
		time_elapsed += delta
		var minutes = int(time_elapsed / 60)
		var seconds = int(time_elapsed) % 60
		round_time_label.text = "%02d:%02d" % [minutes, seconds]

# level functions
func new_game():
	round_over = false
	complete_round_ui.hide() 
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
		round_over = true
		complete_round_ui.show()
		print("yay we have a winner")
		rounds_completed += 1
		rounds_completed_label.text = "%d/10" % [rounds_completed]
		
		await $complete_round_ui/Panel/Button.pressed
		#await get_tree().create_timer(0.5).timeout
		# remember to add a way to stop clicks between levels
		new_game()
