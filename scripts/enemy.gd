extends Node2D

class_name Enemy


@export var max_health := 1


const MOVE_TIME := 0.18


var health := 0
var alive := true

var board: BoardState = null
var current_cell: Vector2i


func setup_board(board_state: BoardState):

	board = board_state


func spawn(cell: Vector2i):

	current_cell = cell

	health = max_health
	alive = true

	update_position()


func update_position():

	if board == null:
		return

	position = board.ground_tile.map_to_local(current_cell)


func animate_to_position():

	if board == null:
		return

	var target := board.ground_tile.map_to_local(current_cell)

	var tween := create_tween()

	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		self,
		"position",
		target,
		MOVE_TIME
	)


# Rechaza destinos fuera del tablero, bloqueados u ocupados.
func can_move(cell: Vector2i) -> bool:

	if !alive:
		return false

	if board == null:
		return false

	if !board.is_inside_board(cell):
		return false

	# No puede entrar en casillas destruidas.
	if board.is_destroyed(cell):
		return false

	if board.has_obstacle(cell):
		return false

	if board.is_occupied(cell):
		return false

	if board.has_enemy(cell):
		return false

	return true


func move_to(cell: Vector2i) -> bool:

	if !can_move(cell):
		return false

	current_cell = cell

	animate_to_position()

	return true


func get_possible_moves() -> Array[Vector2i]:

	return get_possible_moves_from(current_cell)


func get_possible_moves_from(
	_cell: Vector2i
) -> Array[Vector2i]:

	return []


func get_attack_cells() -> Array[Vector2i]:

	return get_attack_cells_from(current_cell)


func get_attack_cells_from(
	_cell: Vector2i
) -> Array[Vector2i]:

	return []


# =====================================
# OBJETIVOS
# =====================================

# Excluye objetivos muertos y al Ninja mientras permanece oculto.
func is_valid_target(character: Character) -> bool:

	if character == null:
		return false

	if !character.alive:
		return false

	if character is Ninja:

		var ninja := character as Ninja

		if ninja.is_hidden():

			return false

	return true


func has_target() -> bool:

	for cell in get_attack_cells():

		var character: Character = board.get_occupant(cell)

		if is_valid_target(character):

			return true

	return false


# Ataca al primer personaje válido en el alcance.
func attack():

	if !alive:
		return

	for cell in get_attack_cells():

		var character: Character = board.get_occupant(cell)

		if !is_valid_target(character):
			continue

		board.add_log(name + " atacó a " + character.name + ".")
		character.take_damage(1)
		return


# Variante para torretas: ataca a cada personaje válido alcanzado.
func attack_all_targets():

	if !alive:
		return

	for cell in get_attack_cells():

		var character: Character = board.get_occupant(cell)

		if !is_valid_target(character):
			continue

		board.add_log(name + " atacó a " + character.name + ".")
		character.take_damage(1)


# Calcula rayos de ataque que se detienen ante obstáculos o unidades.
func get_ray_attack_cells_from(
	cell: Vector2i,
	directions: Array[Vector2i],
	max_distance := 2
) -> Array[Vector2i]:

	var cells: Array[Vector2i] = []

	for dir: Vector2i in directions:

		for distance in range(1, max_distance + 1):

			var target := cell + dir * distance

			if !board.is_inside_board(target):
				break

			cells.append(target)

			if board.has_obstacle(target):
				break

			if board.is_occupied(target):
				break

			if board.has_enemy(target):
				break

	return cells


# Prefiere movimientos fuera del alcance inmediato de los aliados.
func move_random():

	var moves := get_possible_moves()

	if moves.is_empty():
		return

	var safe_moves: Array[Vector2i] = []

	for move in moves:
		if !board.is_dangerous_for_enemies(move):
			safe_moves.append(move)

	if !safe_moves.is_empty():
		safe_moves.shuffle()
		move_to(safe_moves[0])
		return

	moves.shuffle()
	move_to(moves[0])


# Busca una casilla desde la que pueda atacar en el mismo turno.
func move_for_attack() -> bool:

	for move in get_possible_moves():

		for cell in get_attack_cells_from(move):

			var character: Character = board.get_occupant(cell)

			if !is_valid_target(character):
				continue

			move_to(move)
			attack()
			return true

	return false


# IA común: ataca, busca alcance y, si no puede, se mueve con cautela.
func take_turn():

	if !alive:
		return

	if has_target():
		attack()
		return

	if move_for_attack():
		return

	move_random()

	if has_target():
		attack()


func take_damage(amount: int):

	if !alive:
		return

	health -= amount

	if health <= 0:

		die()


func die():

	if !alive:
		return

	alive = false

	if board != null:

		var enemy := board.get_enemy(current_cell)

		if enemy != null:

			board.enemy_manager.remove_enemy(enemy)

		board.add_log(name + " ha muerto.")
