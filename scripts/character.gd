extends Node2D

class_name Character

signal died(character: Character)


@export var max_health := 1
@export var actions_per_turn := 1
@export var can_carry_message := true


@export_range(50.0, 1000.0, 10.0)
var pixels_per_second := 350.0


var health := 0
var has_message := false

# Protección temporal contra el siguiente golpe.
var protection: bool = false

var board: BoardState = null
var board_renderer: BoardRenderer = null
var current_cell: Vector2i

var selected := false
var alive := true


func setup_board(board_state: BoardState, renderer: BoardRenderer):

	board = board_state
	board_renderer = renderer


# Coloca al personaje y reinicia su estado para una partida nueva.
func spawn(cell: Vector2i):

	current_cell = cell

	health = max_health
	alive = true
	has_message = false
	protection = false

	update_position()


func update_position():

	if board_renderer == null:
		return

	position = board_renderer.cell_to_local(current_cell)


func animate_to_position():

	if board_renderer == null:
		return

	var target := board_renderer.cell_to_local(current_cell)

	var distance := position.distance_to(target)

	var duration := distance / pixels_per_second

	var tween := create_tween()

	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		self,
		"position",
		target,
		duration
	)


# Valida el destino, actualiza la celda y anima el desplazamiento.
func move_to(cell: Vector2i) -> bool:

	if !alive:
		return false

	if board == null:
		return false

	if !board.is_inside_board(cell):
		return false

	if board.is_destroyed(cell):
		board.add_log("No puedes moverte sobre una columna destruida.")
		return false

	if board.has_obstacle(cell):

		board.add_log("No puedes moverte sobre un obstáculo.")
		return false

	if board.is_occupied(cell):

		board.add_log("Casilla ocupada.")
		return false

	if cell not in get_possible_moves():

		board.add_log("Movimiento inválido.")
		return false

	current_cell = cell

	animate_to_position()

	board.add_log(
		name + " movido a " + str(cell)
	)

	return true


func get_possible_moves() -> Array[Vector2i]:

	return get_possible_moves_from(current_cell)


func get_possible_moves_from(
	_cell: Vector2i,
	_ignore_units := false
) -> Array[Vector2i]:

	return []


# Métodos comunes que cada aliado puede especializar.
func get_max_actions_per_turn() -> int:
	return actions_per_turn


func is_recharging() -> bool:
	return false


func can_use_ability() -> bool:
	return false


func activate_ability() -> bool:
	return false


func get_ability_status() -> String:
	return ""


func get_display_name() -> String:
	return name


func deselect_after_ability() -> bool:
	return false


func get_turn_status(actions_used: int) -> String:
	if is_recharging():
		return "Recargando"

	var max_actions := get_max_actions_per_turn()
	if max_actions > 1:
		return "%d/%d acciones" % [actions_used, max_actions]

	if actions_used >= max_actions:
		return "Ya actuó"

	return "Disponible"


func finish_move() -> void:
	pass


func finish_turn(_actions_used: int) -> void:
	protection = false


# Comparte el movimiento de uno o dos pasos de Ninja y Paladín.
func get_leap_moves_from(
	cell: Vector2i,
	directions: Array[Vector2i],
	ignore_units := false
) -> Array[Vector2i]:

	var moves: Array[Vector2i] = []

	for dir: Vector2i in directions:

		var middle := cell + dir

		if !board.is_inside_board(middle):
			continue

		if board.has_obstacle(middle) or board.is_destroyed(middle):
			continue

		if !ignore_units and board.is_occupied(middle):
			continue

		if board.has_enemy(middle):
			moves.append(middle)
			continue

		moves.append(middle)

		var target := cell + dir * 2

		# Permitir un salto reducido hacia la meta final.
		if dir.x == 1 and target.x == BoardState.ROWS:
			target = Vector2i(BoardState.ROWS - 1, target.y)

		if !board.is_inside_board(target):
			continue

		if board.has_obstacle(target) or board.is_destroyed(target):
			continue

		if !ignore_units and board.is_occupied(target):
			continue

		moves.append(target)

	return moves


# =====================================
# VIDA
# =====================================

# Aplica daño; la protección bloquea un único golpe.
func take_damage(amount: int):

	if !alive:
		return

	if protection:

		protection = false

		board.add_log(
			name + " bloqueó el ataque."
		)

		return

	health -= amount

	board.add_log(
		name + " recibe "
		+ str(amount)
		+ " de daño. Vida: "
		+ str(health)
	)

	if health <= 0:

		die()


# Marca la muerte, libera la casilla y suelta el mensaje.
func die():

	if !alive:
		return

	alive = false
	protection = false

	drop_message()

	if board != null:

		board.remove_occupant(current_cell)

	selected = false

	board.add_log(
		name + " ha muerto."
	)

	died.emit(self)


# =====================================
# MENSAJE
# =====================================

func is_carrier() -> bool:

	return has_message


# Recoge el mensaje si este personaje puede transportarlo.
func pick_message() -> bool:

	if !can_carry_message:
		return false

	if has_message:
		return false

	has_message = true

	return true


func drop_message() -> bool:

	if !has_message:
		return false

	has_message = false

	return true


# Confirma que el personaje tiene un mensaje que transmitir.
func show_message() -> bool:

	if !has_message:

		board.add_log(
			name + " no es portador."
		)

		return false

	return true
