extends Node2D

@onready var GameTimer = $game_timer
@onready var TopUI = $top_ui
@onready var GridGame = $grid

var turns = 40
var time = 80

func _ready():
	GridGame.played_turn.connect(_on_turn_played)
	GridGame.grid_ready.connect(_on_grid_ready)
	GridGame.score_changed.connect(_on_score_change)
	if Globals.game_mode == "turnos":
		TopUI.set_counter("%d"%turns)
	elif Globals.game_mode == "tiempo":
		TopUI.set_counter("%d"%time)
		GameTimer.start(1)
		

func _on_game_timer_timeout() -> void:
	time-=1
	print("Tiempo antes de terminar la partida: %d"%time)
	TopUI.set_counter("%d"%time)
	if (time == 0):
		GameTimer.stop()
		_handle_end_game()
	
func _on_turn_played():
	if Globals.game_mode == "turnos":
		turns-=1
		print("Turnos antes de terminar la partida: %d"%turns)
		TopUI.set_counter("%d"%turns)
		
	elif Globals.game_mode == "tiempo":
		GameTimer.paused = true
		
func _on_grid_ready():
	if Globals.game_mode == "tiempo":
		GameTimer.paused = false
	elif Globals.game_mode == "turnos" and	turns == 0:
		_handle_end_game()	
		
func _on_score_change():
	TopUI.set_score("%d"%Globals.actual_score)
		
func _handle_end_game():
	get_tree().change_scene_to_file("res://scenes/endgame.tscn")
