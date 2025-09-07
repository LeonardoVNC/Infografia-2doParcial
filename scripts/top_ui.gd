extends TextureRect

@onready var score_label = $MarginContainer/HBoxContainer/score_label
@onready var counter_label = $MarginContainer/HBoxContainer/counter_label

func set_counter(text: String):
	counter_label.text = text
	
func set_score(text: String):
	score_label.text = text
