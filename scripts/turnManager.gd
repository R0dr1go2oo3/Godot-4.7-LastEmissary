extends Node

class_name TurnManager

var turn := 1

var board: BoardState = null
var characters: Array[Character] = []
var actions_used: Dictionary = {}


# Prepara el seguimiento de acciones para todos los aliados.
func setup(board_state: BoardState, character_list: Array[Character]) -> void:
	board = board_state
	characters = character_list
	turn = 1
	_reset_actions()


# Permite seleccionar aliados con movimiento disponible o habilidad lista.
func can_select(piece: Character) -> bool:
	if piece == null or !piece.alive:
		return false

	return can_act(piece) or piece.can_use_ability()


# Comprueba el límite de acciones y la recarga propia de cada aliado.
func can_act(piece: Character) -> bool:
	if piece == null or !piece.alive or piece.is_recharging():
		return false

	return get_actions_used(piece) < piece.get_max_actions_per_turn()


# Registra una acción consumida por un aliado vivo.
func register_action(piece: Character) -> void:
	if piece == null or !piece.alive:
		return

	actions_used[piece] = get_actions_used(piece) + 1


func remove_character(piece: Character) -> void:
	if piece == null:
		return

	actions_used.erase(piece)
	characters.erase(piece)


# Cierra efectos, actualiza recargas, colapsa el tablero y cambia el turno.
func end_turn() -> void:
	for character in characters:
		if character == null or !character.alive:
			continue

		character.finish_turn(get_actions_used(character))

	board.cleanup_destroyed_cells()

	if turn % 4 == 0:
		board.destroy_next_columns(2)

	turn += 1
	_reset_actions()
	board.add_log("Comienza el turno " + str(turn) + ".")


func _reset_actions() -> void:
	actions_used.clear()
	for character in characters:
		if character != null:
			actions_used[character] = 0


# Devuelve las acciones consumidas por un aliado en el turno actual.
func get_actions_used(character: Character) -> int:
	if character == null:
		return 0

	return int(actions_used.get(character, 0))
