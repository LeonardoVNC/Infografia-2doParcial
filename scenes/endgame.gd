extends TextureRect

@onready var ResetButton = $CenterContainer/VBoxContainer/BotoncitoReiniciar
@onready var ScoreLabel = $CenterContainer/VBoxContainer/CenterContainer/Score

func _ready() -> void:
	var msg = ""
	if (Globals.actual_score >= 10000):
		msg = "Fabuloso!\nGanaste la partida!!\n"
	else:
		msg = "Pues ni tan mal\nMás suerte la proxima\n"
	ScoreLabel.text = msg+"Score:\n%d"%Globals.actual_score
	ResetButton.pressed.connect(_on_reset_pressed)
	ResetButton.set_text("Volver a jugar")
	
func _on_reset_pressed():
	Globals.game_mode = ""
	Globals.actual_score = 0
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
