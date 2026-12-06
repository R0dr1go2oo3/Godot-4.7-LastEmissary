extends Enemy

class_name TorretaOrtogonal


# Calcula las líneas de tiro horizontales y verticales.
func get_attack_cells_from(
	cell: Vector2i
) -> Array[Vector2i]:

	var directions: Array[Vector2i] = [
		Vector2i(1, 0),
		Vector2i(-1, 0),
		Vector2i(0, 1),
		Vector2i(0, -1)
	]

	return get_ray_attack_cells_from(cell, directions)


# Dispara a todos los objetivos válidos dentro de sus líneas de tiro.
func attack():

	attack_all_targets()


# Permanece inmóvil y dispara solo si tiene un objetivo.
func take_turn():

	if alive and has_target():
		attack()
