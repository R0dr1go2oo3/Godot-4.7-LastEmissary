extends Node

class_name PlayerController

signal state_changed

var board: BoardState
var board_renderer: BoardRenderer
var moves_tile: TileMapLayer
var turn_manager: TurnManager
var message_manager: MessageManager
var game_flow: GameFlow

var selected_character: Character = null


# Recibe los sistemas que necesita el control del jugador.
func setup(
	board_state: BoardState,
	renderer: BoardRenderer,
	moves_layer: TileMapLayer,
	turns: TurnManager,
	messages: MessageManager,
	flow: GameFlow
) -> void:
	board = board_state
	board_renderer = renderer
	moves_tile = moves_layer
	turn_manager = turns
	message_manager = messages
	game_flow = flow
	game_flow.clear_selection.connect(deselect)
	game_flow.selection_must_clear.connect(_on_character_removed)


# Procesa clics, habilidad y la tecla para terminar el turno.
func _unhandled_input(event: InputEvent) -> void:
	if game_flow == null or game_flow.game_over:
		return

	if event.is_action_pressed("end_turn"):
		game_flow.end_turn()
		return

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var cell := board_renderer.global_to_cell(
				board_renderer.ground_tile.get_global_mouse_position()
			)
			handle_click(cell)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			handle_right_click()
		return

	if event.is_action_pressed("useHability"):
		use_selected_ability()


# Selecciona un aliado o mueve el aliado seleccionado.
func handle_click(cell: Vector2i) -> void:
	if game_flow.game_over:
		return

	var piece: Character = board.get_occupant(cell)

	if selected_character == null:
		if piece != null and turn_manager.can_select(piece):
			select_piece(piece)
		return

	if piece == selected_character:
		deselect()
		return

	if piece != null:
		if turn_manager.can_select(piece):
			select_piece(piece)
		return

	move_selected(cell)


# Recoge o transmite el mensaje y consume una acción.
func handle_right_click() -> void:
	if game_flow.game_over or selected_character == null:
		return
	if !turn_manager.can_act(selected_character):
		return
	if !message_manager.use_show(selected_character):
		return

	turn_manager.register_action(selected_character)
	deselect()
	state_changed.emit()


# Activa la habilidad del aliado seleccionado.
func use_selected_ability() -> void:
	if selected_character == null or !selected_character.activate_ability():
		return

	if selected_character.deselect_after_ability():
		deselect()

	state_changed.emit()


# Selecciona el aliado y muestra sus movimientos disponibles.
func select_piece(piece: Character) -> void:
	if selected_character != null:
		selected_character.selected = false

	selected_character = piece
	selected_character.selected = true

	if turn_manager.can_act(piece):
		moves_tile.show_moves(piece.current_cell, piece.get_possible_moves())
	else:
		var empty_moves: Array[Vector2i] = []
		moves_tile.show_moves(piece.current_cell, empty_moves)

	board.add_log(piece.name + " seleccionado.")


# Quita la selección y limpia la capa de movimientos.
func deselect() -> void:
	if selected_character == null:
		return

	selected_character.selected = false
	selected_character = null
	moves_tile.clear_moves()


# Limpia la selección si murió el aliado elegido.
func _on_character_removed(character: Character) -> void:
	if selected_character == character:
		deselect()


# Ejecuta el movimiento, los efectos de la casilla y el gasto de acción.
func move_selected(cell: Vector2i) -> void:
	if !turn_manager.can_act(selected_character):
		deselect()
		return
	if !(cell in selected_character.get_possible_moves()):
		deselect()
		return

	var moved_character := selected_character
	var old_cell := moved_character.current_cell
	if !moved_character.move_to(cell):
		return

	board.move_occupant(old_cell, moved_character.current_cell)

	var enemy: Enemy = board.get_enemy(moved_character.current_cell)
	if enemy != null:
		enemy.take_damage(enemy.health)

	moved_character.finish_move()
	message_manager.check_scroll(moved_character)
	game_flow.check_victory(moved_character)
	if game_flow.game_over:
		return

	game_flow.check_defeat()
	if game_flow.game_over:
		return

	turn_manager.register_action(moved_character)
	deselect()
	state_changed.emit()
