extends Enemy

class_name GuerreroDiagonal


# El guerrero avanza una casilla en diagonal si el destino está libre.
func get_possible_moves_from(
	cell: Vector2i
) -> Array[Vector2i]:

	var moves: Array[Vector2i] = []
	var directions: Array[Vector2i] = [
		Vector2i(-1, -1),
		Vector2i(1, -1),
		Vector2i(-1, 1),
		Vector2i(1, 1)
	]

	for dir in directions:
		var target := cell + dir
		if can_move(target):
			moves.append(target)

	return moves


# Puede atacar a un personaje en una diagonal adyacente.
func get_attack_cells_from(
	cell: Vector2i
) -> Array[Vector2i]:

	var cells: Array[Vector2i] = []
	var directions: Array[Vector2i] = [
		Vector2i(-1, -1),
		Vector2i(1, -1),
		Vector2i(-1, 1),
		Vector2i(1, 1)
	]

	for dir in directions:
		var target := cell + dir
		if board.is_inside_board(target):
			cells.append(target)

	return cells
