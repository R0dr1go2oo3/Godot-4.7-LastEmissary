extends Node

class_name GameFlow

signal state_changed
signal clear_selection
signal selection_must_clear(character: Character)
signal timer_updated(seconds_left: int)


const SECONDS_PER_LIVING_CHARACTER := 15

var board: BoardState
var characters: Array[Character] = []
var scroll: Scroll
var turn_manager: TurnManager
var enemy_manager: EnemyManager
var log_manager: LogManager

var game_over := false
var seconds_left := 0
var player_timer_active := false
var timer_enabled := true
var end_turn_transition_active := false

@onready var turn_clock: Timer = $turnClock


func _ready() -> void:
	turn_clock.timeout.connect(_on_turn_clock_timeout)


# Conecta las reglas de victoria, derrota y avance de turno.
func setup(
	board_state: BoardState,
	character_list: Array[Character],
	scroll_node: Scroll,
	turns: TurnManager,
	enemies: EnemyManager,
	logs: LogManager,
	enable_timer: bool = true
) -> void:
	board = board_state
	characters = character_list
	scroll = scroll_node
	turn_manager = turns
	enemy_manager = enemies
	log_manager = logs
	timer_enabled = enable_timer
	game_over = false
	turn_clock.stop()
	seconds_left = 0
	player_timer_active = false
	end_turn_transition_active = false


# Inicia el tiempo del jugador según los aliados que siguen vivos.
func start_player_turn_timer() -> void:
	if game_over:
		return
	if !timer_enabled:
		player_timer_active = false
		turn_clock.stop()
		timer_updated.emit(-1)
		return

	var living_characters := 0
	for character in characters:
		if character != null and character.alive:
			living_characters += 1

	seconds_left = living_characters * SECONDS_PER_LIVING_CHARACTER
	player_timer_active = seconds_left > 0
	timer_updated.emit(seconds_left)

	if player_timer_active:
		turn_clock.start()


# Actualiza el contador y termina el turno si el tiempo se agota.
func _on_turn_clock_timeout() -> void:
	if !player_timer_active or game_over:
		return

	seconds_left = maxi(seconds_left - 1, 0)
	timer_updated.emit(seconds_left)

	if seconds_left == 0:
		_finish_turn_if_time_expired()


# Confirma que el tiempo siga agotado antes de cerrar un turno diferido.
func _finish_turn_if_time_expired() -> void:
	if !player_timer_active or game_over or seconds_left > 0:
		return

	board.add_log("Se agotó el tiempo; el turno termina automáticamente.")
	end_turn()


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
	if player_timer_active:
		seconds_left = maxi(seconds_left - SECONDS_PER_LIVING_CHARACTER, 0)
		timer_updated.emit(seconds_left)
		if seconds_left == 0:
			call_deferred("_finish_turn_if_time_expired")

	check_defeat()
	if !game_over:
		state_changed.emit()


# Resuelve el turno enemigo y avanza al siguiente turno del jugador.
func end_turn() -> void:
	if game_over or end_turn_transition_active:
		return

	end_turn_transition_active = true
	player_timer_active = false
	turn_clock.stop()
	timer_updated.emit(-1)
	clear_selection.emit()
	enemy_manager.enemy_turn()
	if game_over:
		call_deferred("_release_end_turn_transition")
		return

	turn_manager.end_turn()
	if game_over:
		call_deferred("_release_end_turn_transition")
		return
	start_player_turn_timer()
	state_changed.emit()
	call_deferred("_release_end_turn_transition")


# Libera el bloqueo después de procesar todas las entradas del mismo fotograma.
func _release_end_turn_transition() -> void:
	end_turn_transition_active = false


# Finaliza la partida y actualiza el registro.
func finish_game(message: String, disable_log := true) -> void:
	if game_over:
		return

	game_over = true
	player_timer_active = false
	turn_clock.stop()
	timer_updated.emit(-1)
	clear_selection.emit()
	board.add_log(message)
	if disable_log:
		log_manager.disable()
	state_changed.emit()
