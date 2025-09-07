extends Node2D

@onready var GameTimer = $game_timer
@onready var TopUI = $top_ui
@onready var GridGame = $grid

var turns = 25
var time = 10

func _ready():
	GridGame.played_turn.connect(_on_turn_played)
	if Globals.game_mode == "turnos":
		TopUI.set_counter("%d"%turns)
	elif Globals.game_mode == "tiempo":
		TopUI.set_counter("%d"%time)
		GridGame.grid_ready.connect(_on_grid_ready)
		GameTimer.start(1)
		

func _on_game_timer_timeout() -> void:
	time-=1
	print("Tiempito antes de... por ahora nada: %d"%time)
	TopUI.set_counter("%d"%time)
	if (time == 0):
		GameTimer.stop()
		_handle_end_game()
	
func _on_turn_played():
	if Globals.game_mode == "turnos":
		turns-=1
		print("Turnos antes de...por ahora nada: %d"%turns)
		TopUI.set_counter("%d"%turns)
		if (turns == 0):
			_handle_end_game()
	elif Globals.game_mode == "tiempo":
		GameTimer.paused = true
		
func _on_grid_ready():
	if Globals.game_mode == "tiempo":
		print("OLAA")
		GameTimer.paused = false
		
func _handle_end_game():
	get_tree().change_scene_to_file("res://scenes/endgame.tscn")
