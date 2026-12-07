extends RefCounted

class_name EnemyAI


# Ejecuta la política común de ataque, persecución y movimiento seguro.
static func take_turn(enemy: Enemy) -> void:
	if !enemy.alive:
		return

	if enemy.has_target():
		enemy.attack()
		return

	if move_for_attack(enemy):
		return

	move_random(enemy)

	if enemy.has_target():
		enemy.attack()


# Busca un destino desde el que pueda atacar en el mismo turno.
static func move_for_attack(enemy: Enemy) -> bool:
	for move in enemy.get_possible_moves():
		for cell in enemy.get_attack_cells_from(move):
			var character: Character = enemy.board.get_occupant(cell)
			if !enemy.is_valid_target(character):
				continue

			enemy.move_to(move)
			enemy.attack()
			return true

	return false


# Prefiere movimientos fuera del alcance inmediato de los aliados.
static func move_random(enemy: Enemy) -> void:
	var moves := enemy.get_possible_moves()
	if moves.is_empty():
		return

	var safe_moves: Array[Vector2i] = []
	for move in moves:
		if !enemy.board.is_dangerous_for_enemies(move):
			safe_moves.append(move)

	if !safe_moves.is_empty():
		safe_moves.shuffle()
		enemy.move_to(safe_moves[0])
		return

	moves.shuffle()
	enemy.move_to(moves[0])
