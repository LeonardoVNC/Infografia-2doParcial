extends TextureRect

@onready var ResetButton = $CenterContainer/VBoxContainer/BotoncitoReiniciar
@onready var ScoreLabel = $CenterContainer/VBoxContainer/CenterContainer/Score

func _ready() -> void:
	ScoreLabel.text = "Score\nCreo"
	ResetButton.pressed.connect(_on_reset_pressed)
	ResetButton.set_text("Volver a jugar")
	
func _on_reset_pressed():
	Globals.game_mode = ""
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
