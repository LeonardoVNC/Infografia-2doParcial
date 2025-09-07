extends Node2D

func _ready():
	if Globals.game_mode == "turnos":
		print("Modo por turnos activado")
	elif Globals.game_mode == "tiempo":
		print("Modo por tiempo activado")
	else:
		print("No debería pasar esto... eh... turbio")
