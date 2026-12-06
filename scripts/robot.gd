extends Character

class_name Robot

# ----------------------------
# Sobrecarga
# ----------------------------

var overload_active := false
var cooldown_turns := 1


func can_use_overload() -> bool:

	return !overload_active


func get_max_actions_per_turn() -> int:
	return actions_per_turn + (1 if overload_active else 0)


func is_recharging() -> bool:
	return cooldown_turns > 0


# Expone Sobrecarga mediante la interfaz común de habilidades.
func can_use_ability() -> bool:
	return can_use_overload()


# Activa Sobrecarga y registra el resultado en el log.
func activate_ability() -> bool:
	if activate_overload():
		board.add_log("Robot activa Sobrecarga.")
		return true

	if is_recharging():
		board.add_log("Robot está recargando.")
	else:
		board.add_log(get_overload_status())

	return false


# Devuelve el estado de Sobrecarga para el HUD común.
func get_ability_status() -> String:
	return get_overload_status()


# Activa el modo que aumenta las acciones disponibles del Robot este turno.
func activate_overload() -> bool:

	if !can_use_overload():
		return false

	overload_active = true

	return true


# Aplica recarga según las acciones usadas y termina la Sobrecarga.
func finish_turn(actions_used: int) -> void:
	if actions_used > 0:
		cooldown_turns = 3 if overload_active else 2

	overload_active = false

	if cooldown_turns > 0:
		cooldown_turns -= 1

	super.finish_turn(actions_used)


func get_overload_status() -> String:

	if overload_active:

		return "Sobrecarga activa"

	return "Sobrecarga lista"


# El Robot puede moverse a cualquier casilla vecina libre.
func get_possible_moves_from(
	cell: Vector2i,
	ignore_units := false
) -> Array[Vector2i]:

	var moves: Array[Vector2i] = []

	var directions := [
		Vector2i(-1, -1),
		Vector2i(0, -1),
		Vector2i(1, -1),
		Vector2i(-1, 0),
		Vector2i(1, 0),
		Vector2i(-1, 1),
		Vector2i(0, 1),
		Vector2i(1, 1)
	]

	for dir: Vector2i in directions:

		var target := cell + dir

		if !board.is_inside_board(target):
			continue

		if board.is_destroyed(target):
			continue

		if board.has_obstacle(target):
			continue

		if !ignore_units and board.is_occupied(target):
			continue

		moves.append(target)

	return moves
