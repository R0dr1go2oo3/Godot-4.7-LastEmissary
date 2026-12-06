extends Enemy

class_name Jefe


# El jefe se mueve una casilla en cualquiera de las ocho direcciones.
func get_possible_moves_from(
	cell: Vector2i
) -> Array[Vector2i]:

	var moves: Array[Vector2i] = []
	var directions: Array[Vector2i] = [
		Vector2i(-1, -1),
		Vector2i(0, -1),
		Vector2i(1, -1),
		Vector2i(-1, 0),
		Vector2i(1, 0),
		Vector2i(-1, 1),
		Vector2i(0, 1),
		Vector2i(1, 1)
	]

	for dir in directions:
		var target := cell + dir
		if can_move(target):
			moves.append(target)

	return moves


# Ataca a distancia hasta dos casillas en ocho direcciones.
func get_attack_cells_from(
	cell: Vector2i
) -> Array[Vector2i]:

	var directions: Array[Vector2i] = [
		Vector2i(-1, -1),
		Vector2i(0, -1),
		Vector2i(1, -1),
		Vector2i(-1, 0),
		Vector2i(1, 0),
		Vector2i(-1, 1),
		Vector2i(0, 1),
		Vector2i(1, 1)
	]

	return get_ray_attack_cells_from(cell, directions)
