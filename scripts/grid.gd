extends Node2D

# state machine
enum {WAIT, MOVE}
var state

# grid
@export var width: int
@export var height: int
@export var x_start: int
@export var y_start: int
@export var offset: int
@export var y_offset: int

# piece array - Quiza haya q moverlo
var possible_pieces = [
	preload("res://scenes/blue_piece.tscn"),
	preload("res://scenes/green_piece.tscn"),
	preload("res://scenes/light_green_piece.tscn"),
	preload("res://scenes/pink_piece.tscn"),
	preload("res://scenes/yellow_piece.tscn"),
	preload("res://scenes/orange_piece.tscn"),
]
enum PowState { NONE, ROW, COLUMN, ADJACENT, RAINBOW }
# current pieces in scene
var all_pieces = []

# swap back
var piece_one = null
var piece_two = null
var last_place = Vector2.ZERO
var last_direction = Vector2.ZERO
var move_checked = false

# touch variables
var first_touch = Vector2.ZERO
var final_touch = Vector2.ZERO
var is_controlling = false

# scoring variables and signals
signal score_changed

# counter variables and signals
signal played_turn
signal grid_ready

# Called when the node enters the scene tree for the first time.
func _ready():
	state = MOVE
	randomize()
	all_pieces = make_2d_array()
	spawn_pieces()

func make_2d_array():
	var array = []
	for i in width:
		array.append([])
		for j in height:
			array[i].append(null)
	return array
	
func grid_to_pixel(column, row):
	var new_x = x_start + offset * column
	var new_y = y_start - offset * row
	return Vector2(new_x, new_y)
	
func pixel_to_grid(pixel_x, pixel_y):
	var new_x = round((pixel_x - x_start) / offset)
	var new_y = round((pixel_y - y_start) / -offset)
	return Vector2(new_x, new_y)
	
func in_grid(column, row):
	return column >= 0 and column < width and row >= 0 and row < height
	
func spawn_pieces():
	for i in width:
		for j in height:
			# random number
			var rand = randi_range(0, possible_pieces.size() - 1)
			# instance 
			var piece = possible_pieces[rand].instantiate()
			# repeat until no matches
			var max_loops = 100
			var loops = 0
			while (match_at(i, j, piece.color) and loops < max_loops):
				rand = randi_range(0, possible_pieces.size() - 1)
				loops += 1
				piece = possible_pieces[rand].instantiate()
			add_child(piece)
			piece.position = grid_to_pixel(i, j)
			# fill array with pieces
			all_pieces[i][j] = piece

func match_at(i, j, color):
	# check left
	if i > 1:
		if all_pieces[i - 1][j] != null and all_pieces[i - 2][j] != null:
			if all_pieces[i - 1][j].color == color and all_pieces[i - 2][j].color == color:
				return true
	# check down
	if j> 1:
		if all_pieces[i][j - 1] != null and all_pieces[i][j - 2] != null:
			if all_pieces[i][j - 1].color == color and all_pieces[i][j - 2].color == color:
				return true

func touch_input():
	var mouse_pos = get_global_mouse_position()
	var grid_pos = pixel_to_grid(mouse_pos.x, mouse_pos.y)
	if Input.is_action_just_pressed("ui_touch") and in_grid(grid_pos.x, grid_pos.y):
		first_touch = grid_pos
		is_controlling = true
		
	# release button
	if Input.is_action_just_released("ui_touch") and in_grid(grid_pos.x, grid_pos.y) and is_controlling:
		is_controlling = false
		final_touch = grid_pos
		touch_difference(first_touch, final_touch)

func swap_pieces(column, row, direction: Vector2):
	var first_piece = all_pieces[column][row]
	var other_piece = all_pieces[column + direction.x][row + direction.y]
	if first_piece == null or other_piece == null:
		return
	# swap
	state = WAIT
	store_info(first_piece, other_piece, Vector2(column, row), direction)
	all_pieces[column][row] = other_piece
	all_pieces[column + direction.x][row + direction.y] = first_piece
	#first_piece.position = grid_to_pixel(column + direction.x, row + direction.y)
	#other_piece.position = grid_to_pixel(column, row)
	first_piece.move(grid_to_pixel(column + direction.x, row + direction.y))
	other_piece.move(grid_to_pixel(column, row))
	if not move_checked:
		find_matches()
		played_turn.emit()

func store_info(first_piece, other_piece, place, direction):
	piece_one = first_piece
	piece_two = other_piece
	last_place = place
	last_direction = direction

func swap_back():
	if piece_one != null and piece_two != null:
		swap_pieces(last_place.x, last_place.y, last_direction)
	state = MOVE
	move_checked = false

func touch_difference(grid_1, grid_2):
	var difference = grid_2 - grid_1
	# should move x or y?
	if abs(difference.x) > abs(difference.y):
		if difference.x > 0:
			swap_pieces(grid_1.x, grid_1.y, Vector2(1, 0))
		elif difference.x < 0:
			swap_pieces(grid_1.x, grid_1.y, Vector2(-1, 0))
	if abs(difference.y) > abs(difference.x):
		if difference.y > 0:
			swap_pieces(grid_1.x, grid_1.y, Vector2(0, 1))
		elif difference.y < 0:
			swap_pieces(grid_1.x, grid_1.y, Vector2(0, -1))

func _process(delta):
	if state == MOVE:
		touch_input()

func get_line_matches():
	var horizontal_matches = []
	var vertical_matches = []
	
	# Horizontal matches
	for j in height:
		var count = 1
		var last_color = ""
		var line_positions = []
		for i in width:
			var piece = all_pieces[i][j]
			if piece != null and piece.color == last_color and last_color != "":
				count += 1
				line_positions.append(Vector2(i, j))
			else:
				if count >= 3:
					horizontal_matches.append(line_positions.duplicate())
				count = 1
				line_positions = []
				if piece != null:
					line_positions.append(Vector2(i, j))
					last_color = piece.color
				else:
					last_color = ""
		if count >= 3:
			horizontal_matches.append(line_positions.duplicate())
	
	# Vertical matches
	for i in width:
		var count = 1
		var last_color = ""
		var line_positions = []
		for j in height:
			var piece = all_pieces[i][j]
			if piece != null and piece.color == last_color and last_color != "":
				count += 1
				line_positions.append(Vector2(i, j))
			else:
				if count >= 3:
					vertical_matches.append(line_positions.duplicate())
				count = 1
				line_positions = []
				if piece != null:
					line_positions.append(Vector2(i, j))
					last_color = piece.color
				else:
					last_color = ""
		if count >= 3:
			vertical_matches.append(line_positions.duplicate())
	
	return [horizontal_matches, vertical_matches]
	
func find_matches():
	var results = get_line_matches()
	var horizontal_matches = results[0]
	var vertical_matches = results[1]
	var matched_positions = {}
	var rainbow_created_positions = {}
	
	for line in horizontal_matches + vertical_matches:
		for pos in line:
			var piece = all_pieces[pos.x][pos.y]
			if piece != null:
				piece.matched = true
				piece.dim()
				matched_positions[pos] = true
	
	for h_line in horizontal_matches:
		for v_line in vertical_matches:
			for h_pos in h_line:
				for v_pos in v_line:
					if h_pos == v_pos:
						var piece = all_pieces[h_pos.x][h_pos.y]
						if piece != null and piece.color == all_pieces[v_pos.x][v_pos.y].color:
							if not rainbow_created_positions.has(h_pos):
								piece.state = PowState.RAINBOW
								piece.set_rainbow_special(piece.color)
								piece.paint_rainbow(piece.color)
								piece.matched = false
								rainbow_created_positions[h_pos] = true
	for line in horizontal_matches + vertical_matches:
		var skip = false
		for pos in line:
			if rainbow_created_positions.has(pos):
				skip = true
				break
		if skip: continue
		
		if line.size() == 4:
			var first = line[0]
			var second = line[1]
			var is_horizontal = (first.y == second.y)
			var power_pos = line[line.size() - 1]
			var power_piece = all_pieces[power_pos.x][power_pos.y]
			if power_piece != null:
				if is_horizontal:
					power_piece.set_row_power()
				else:
					power_piece.set_column_power()
				power_piece.matched = false
				power_piece.restore_dim()
		elif line.size() >= 5:
			var power_pos = line[line.size() / 2]
			var power_piece = all_pieces[power_pos.x][power_pos.y]
			if power_piece != null:
				power_piece.state = PowState.ADJACENT
				power_piece.set_adjacent_power()
				power_piece.matched = false
				power_piece.restore_dim()
	
	get_parent().get_node("destroy_timer").start()
	
func is_t_or_l(i: int, j: int, color: String) -> bool:
	if all_pieces[i][j] == null:
		return false
	var horz = false
	if i > 0 and i < width - 1:
		if all_pieces[i - 1][j] != null and all_pieces[i + 1][j] != null:
			if all_pieces[i - 1][j].color == color and all_pieces[i + 1][j].color == color:
				horz = true
	var vert = false
	if j > 0 and j < height - 1:
		if all_pieces[i][j - 1] != null and all_pieces[i][j + 1] != null:
			if all_pieces[i][j - 1].color == color and all_pieces[i][j + 1].color == color:
				vert = true
	return horz and vert
	
func destroy_matched():
	var was_matched = false
	var destroyed_count = 0
	var rainbow_triggered = false
	
	while true:
		var any_matched = false
		for i in width:
			for j in height:
				var piece = all_pieces[i][j]
				if piece != null and piece.matched:
					was_matched = true
					destroyed_count += 1
					any_matched = true
					
					match piece.state:
						PowState.ROW:
							for x in width:
								if all_pieces[x][j] != null and !all_pieces[x][j].matched:
									all_pieces[x][j].matched = true
									all_pieces[x][j].dim()
						PowState.COLUMN:
							for y in height:
								if all_pieces[i][y] != null and !all_pieces[i][y].matched:
									all_pieces[i][y].matched = true
									all_pieces[i][y].dim()
						PowState.ADJACENT:
							for x in width:
								if all_pieces[x][j] != null and !all_pieces[x][j].matched:
									all_pieces[x][j].matched = true
									all_pieces[x][j].dim()
							for y in height:
								if all_pieces[i][y] != null and !all_pieces[i][y].matched:
									all_pieces[i][y].matched = true
									all_pieces[i][y].dim()
						PowState.RAINBOW:
							for ix in width:
								for jy in height:
									if all_pieces[ix][jy] != null and !all_pieces[ix][jy].matched:
										all_pieces[ix][jy].matched = true
										all_pieces[ix][jy].dim()
							rainbow_triggered = true
					
					piece.queue_free()
					all_pieces[i][j] = null
		if not any_matched:
			break
	
	if destroyed_count > 0:
		var add_score = destroyed_count * 50
		Globals.actual_score += add_score
		score_changed.emit()
	
	move_checked = true
	if was_matched:
		get_parent().get_node("collapse_timer").start()
	else:
		swap_back()

func collapse_columns():
	for i in width:
		for j in height:
			if all_pieces[i][j] == null:
				#print(i, j)
				# look above
				for k in range(j + 1, height):
					if all_pieces[i][k] != null:
						all_pieces[i][k].move(grid_to_pixel(i, j))
						all_pieces[i][j] = all_pieces[i][k]
						all_pieces[i][k] = null
						break
	get_parent().get_node("refill_timer").start()

func refill_columns():
	
	for i in width:
		for j in height:
			if all_pieces[i][j] == null:
				# random number
				var rand = randi_range(0, possible_pieces.size() - 1)
				# instance 
				var piece = possible_pieces[rand].instantiate()
				# repeat until no matches
				var max_loops = 100
				var loops = 0
				while (match_at(i, j, piece.color) and loops < max_loops):
					rand = randi_range(0, possible_pieces.size() - 1)
					loops += 1
					piece = possible_pieces[rand].instantiate()
				add_child(piece)
				piece.position = grid_to_pixel(i, j - y_offset)
				piece.move(grid_to_pixel(i, j))
				# fill array with pieces
				all_pieces[i][j] = piece
				
	check_after_refill()

func check_after_refill():
	for i in width:
		for j in height:
			if all_pieces[i][j] != null and match_at(i, j, all_pieces[i][j].color):
				find_matches()
				get_parent().get_node("destroy_timer").start()
				return
	state = MOVE
	grid_ready.emit()
	
	move_checked = false

func _on_destroy_timer_timeout():
	print("destroy")
	destroy_matched()

func _on_collapse_timer_timeout():
	print("collapse")
	collapse_columns()

func _on_refill_timer_timeout():
	refill_columns()
	
func game_over():
	state = WAIT
	print("game over")
