extends Node

class_name GameSetup


const MAX_BOARD_GENERATION_ATTEMPTS := 100


var board: BoardState
var board_renderer: BoardRenderer

var mouse_tile: TileMapLayer

var scroll: Scroll

var enemy_manager: EnemyManager

var characters: Array[Character] = []

var spawn_cells: Array[Vector2i] = [
	Vector2i(0, 0),
	Vector2i(0, 3),
	Vector2i(0, 6),
	Vector2i(0, 9)
]


func setup(
	board_state: BoardState,
	renderer: BoardRenderer,
	mouse_layer: TileMapLayer,
	scroll_node: Scroll,
	character_list: Array[Character],
	enemy_manager_node: EnemyManager
):

	board = board_state
	board_renderer = renderer
	mouse_tile = mouse_layer
	scroll = scroll_node
	characters = character_list
	enemy_manager = enemy_manager_node


# Prepara tablero, unidades, enemigos y pergamino al iniciar.
func start_game() -> bool:

	randomize()

	board.create_board()

	setup_characters()

	if !generate_valid_board():
		return false

	mouse_tile.ground_tile = board_renderer.ground_tile

	spawn_characters()

	if !spawn_scroll():
		return false

	enemy_manager.generate_enemies()

	board.add_log("La partida ha comenzado.")
	return true


func setup_characters():

	for character in characters:

		character.setup_board(board, board_renderer)


# Regenera obstáculos y apariciones hasta validar rutas para todos.
func generate_valid_board() -> bool:

	for _attempt in range(MAX_BOARD_GENERATION_ATTEMPTS):

		board.create_obstacles()

		spawn_cells.shuffle()

		board.clear_occupants()

		assign_spawn_cells()

		if board_is_valid():
			return true

	push_error(
		"No se pudo generar un tablero válido tras %d intentos."
		% MAX_BOARD_GENERATION_ATTEMPTS
	)
	return false


func assign_spawn_cells():

	for i in range(characters.size()):

		characters[i].current_cell = spawn_cells[i]

		board.set_occupant(
			spawn_cells[i],
			characters[i]
		)


# Confirma que cada aliado pueda alcanzar la columna final.
func board_is_valid() -> bool:

	for character in characters:

		if !board.can_reach_goal(character):
			return false

	return true


func spawn_characters():

	for character in characters:

		character.spawn(character.current_cell)

		board.set_occupant(
			character.current_cell,
			character
		)


# Coloca el pergamino en una celda libre del rango definido por el tablero.
func spawn_scroll() -> bool:

	scroll.setup(board, board_renderer)

	var cell := board.get_random_scroll_cell()
	if !board.is_cell_free(cell):
		push_error("No hay casillas libres para colocar el pergamino.")
		return false

	scroll.spawn(cell)

	board.add_log(
		"El pergamino apareció en " + str(cell) + "."
	)
	return true
