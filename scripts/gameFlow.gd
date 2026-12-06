extends Node

class_name GameFlow

signal state_changed
signal clear_selection
signal selection_must_clear(character: Character)

var board: BoardState
var characters: Array[Character] = []
var scroll: Scroll
var turn_manager: TurnManager
var enemy_manager: EnemyManager
var log_manager: LogManager

var game_over := false


# Conecta las reglas de victoria, derrota y avance de turno.
func setup(
	board_state: BoardState,
	character_list: Array[Character],
	scroll_node: Scroll,
	turns: TurnManager,
	enemies: EnemyManager,
	logs: LogManager
) -> void:
	board = board_state
	characters = character_list
	scroll = scroll_node
	turn_manager = turns
	enemy_manager = enemies
	log_manager = logs
	game_over = false


# Gana quien lleve el mensaje hasta la última columna.
func check_victory(character: Character) -> void:
	if game_over or !character.is_carrier():
		return
	if character.current_cell.x != BoardState.ROWS - 1:
		return

	finish_game("¡Victoria!")


# Termina la partida si no quedan aliados o portadores vivos.
func check_defeat() -> void:
	if game_over:
		return

	if characters.is_empty():
		finish_game("¡Derrota!")
		return

	if scroll.visible:
		return

	if !has_living_carrier():
		finish_game("¡Derrota!")


# Comprueba si aún vive algún aliado que lleve el mensaje.
func has_living_carrier() -> bool:
	for character in characters:
		if character.alive and character.is_carrier():
			return true

	return false


# Retira al aliado derrotado y comprueba si la partida terminó.
func on_character_died(character: Character) -> void:
	selection_must_clear.emit(character)

	characters.erase(character)
	turn_manager.remove_character(character)
	character.queue_free()
	check_defeat()
	if !game_over:
		state_changed.emit()


# Resuelve el turno enemigo y avanza al siguiente turno del jugador.
func end_turn() -> void:
	if game_over:
		return

	clear_selection.emit()
	enemy_manager.enemy_turn()
	if game_over:
		return

	turn_manager.end_turn()
	state_changed.emit()


# Finaliza la partida y actualiza el registro.
func finish_game(message: String, disable_log := true) -> void:
	if game_over:
		return

	game_over = true
	clear_selection.emit()
	board.add_log(message)
	if disable_log:
		log_manager.disable()
	state_changed.emit()
