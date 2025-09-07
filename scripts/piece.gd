extends Node2D

@onready var sprite: Sprite2D = $Sprite2D

@export_enum("blue", "green", "light_green", "orange", "pink", "yellow")

var color: String = "blue" 
var matched = false
var state = PowState.NONE

enum PowState { NONE, ROW, COLUMN, ADJACENT, RAINBOW }

const SPRITES = {
	"none": {
		"blue": "res://assets/pieces/Blue Piece.png",
		"green": "res://assets/pieces/Green Piece.png",
		"light_green": "res://assets/pieces/Light Green Piece.png",
		"orange": "res://assets/pieces/Orange Piece.png",
		"pink": "res://assets/pieces/Pink Piece.png",
		"yellow": "res://assets/pieces/Yellow Piece.png",
	},
	"row": {
		"blue": "res://assets/pieces/Blue Row.png",
		"green": "res://assets/pieces/Green Row.png",
		"light_green": "res://assets/pieces/Light Green Row.png",
		"orange": "res://assets/pieces/Orange Row.png",
		"pink": "res://assets/pieces/Pink Row.png",
		"yellow": "res://assets/pieces/Yellow Row.png",
	},
	"column": {
		"blue": "res://assets/pieces/Blue Column.png",
		"green": "res://assets/pieces/Green Column.png",
		"light_green": "res://assets/pieces/Light Green Column.png",
		"orange": "res://assets/pieces/Orange Column.png",
		"pink": "res://assets/pieces/Pink Column.png",
		"yellow": "res://assets/pieces/Yellow Column.png",
	},
	"adjacent": {
		"blue": "res://assets/pieces/Blue Adjacent.png",
		"green": "res://assets/pieces/Green Adjacent.png",
		"light_green": "res://assets/pieces/Light Green Adjacent.png",
		"orange": "res://assets/pieces/Orange Adjacent.png",
		"pink": "res://assets/pieces/Pink Adjacent.png",
		"yellow": "res://assets/pieces/Yellow Adjacent.png",
	},
	"rainbow": "res://assets/pieces/Rainbow.png"
}

func _ready():
	state = PowState.NONE
	var path = _get_path("none")
	#print(path)
	_set_sprite(path)
	
func _set_sprite(path: String) -> void:
	if path == "" : return
	var tex = load(path)
	sprite.texture = tex
	
func _get_path(type: String) -> String:
	if type == "rainbow" : return SPRITES[type]
	if !SPRITES.has(type) || !SPRITES[type].has(color):
		print("Fijate tu lista de sprites, algo raro hay ahi")
		print(color)
		print(type)
		return ""
	return SPRITES[type][color]
	
func set_row_power() -> void:
	state = PowState.ROW
	var path = _get_path("row")
	#print(path)
	_set_sprite(path)

func set_column_power() -> void:
	state = PowState.COLUMN
	var path = _get_path("column")
	#print(path)
	_set_sprite(path)
	
func set_adjacent_power() -> void:
	state = PowState.ADJACENT
	var path = _get_path("adjacent")
	#print(path)
	_set_sprite(path)

func set_rainbow_special(color: String) -> void:
	print("Rainbow wuuuuuu")
	print(color)
	state = PowState.RAINBOW
	var path = "res://assets/pieces/Rainbow.png"
	#print(path)
	_set_sprite(path)
	
func move(target):
	var move_tween = create_tween()
	move_tween.set_trans(Tween.TRANS_ELASTIC)
	move_tween.set_ease(Tween.EASE_OUT)
	move_tween.tween_property(self, "position", target, 0.4)

func dim():
	$Sprite2D.modulate = Color(1, 1, 1, 0.5)
	
func restore_dim():
	$Sprite2D.modulate = Color(1, 1, 1, 1)

func paint_rainbow(color: String):
	match color:
		"blue":
			$Sprite2D.modulate = Color(0.2, 0.4, 1)
		"green":
			$Sprite2D.modulate = Color(0.2, 1, 0.2)
		"light_green":
			$Sprite2D.modulate = Color(0.5, 1, 0.5)
		"orange":
			$Sprite2D.modulate = Color(1, 0.6, 0.2)
		"pink":
			$Sprite2D.modulate = Color(1, 0.4, 0.7)
		"yellow":
			$Sprite2D.modulate = Color(1, 1, 0.3)
	
