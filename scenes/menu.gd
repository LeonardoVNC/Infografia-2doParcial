extends Node2D

@onready var TurnButton = $VBoxContainer/BotoncitoTurn
@onready var TimeButton = $VBoxContainer/BotoncitoTime
@onready var ExitButton = $VBoxContainer/BotoncitoExit

func _ready() -> void:
	#$VBoxContainer/TurnMode.pressed.connect(_on_turn_pressed)
	TurnButton.set_text("Juego por turnos")
	TimeButton.set_text("Juego por tiempo")
	ExitButton.set_text("Salir")
	TurnButton.pressed.connect(_on_turn_pressed)
	TimeButton.pressed.connect(_on_time_pressed)
	ExitButton.pressed.connect(_on_exit_pressed)
	
func _on_turn_pressed():
	print("Iniciando jueguito por turnos")
	_start_game("turnos")
	
func _on_time_pressed():
	print("Iniciando jueguito por tiempo")
	_start_game("tiempo")
	
func _on_exit_pressed():
	print("En caso de que no compile, buenos días, buenas tardes y buenas noches ;)")
	get_tree().quit()
	
func _start_game(mode: String):
	Globals.game_mode = mode
	get_tree().change_scene_to_file("res://scenes/game.tscn")
