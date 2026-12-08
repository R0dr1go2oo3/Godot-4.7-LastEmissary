extends Node

class_name GameSetup


const MAX_BOARD_GENERATION_ATTEMPTS := 100


var board: BoardState
var board_renderer: BoardRenderer

var mouse_tile: TileMapLayer

var scroll: Scroll

var enemy_manager: EnemyManager

var characters: Array[Character] = []
var game_mode := GameConfig.MODE_QUICK_MATCH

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
	enemy_manager_node: EnemyManager,
	selected_game_mode: int
):

	board = board_state
	board_renderer = renderer
	mouse_tile = mouse_layer
	scroll = scroll_node
	characters = character_list
	enemy_manager = enemy_manager_node
	game_mode = selected_game_mode


# Prepara tablero, unidades, enemigos y pergamino al iniciar.
func start_game() -> bool:

	randomize()

	board.create_board()

	setup_characters()
	if game_mode == GameConfig.MODE_TUTORIAL_LEVEL_1:
		return _start_tutorial_level_1()

	if !generate_valid_board():
		return false

	mouse_tile.ground_tile = board_renderer.ground_tile

	spawn_characters()

	if !spawn_scroll():
		return false

	enemy_manager.generate_enemies()

	board.add_log("La partida ha comenzado.")
	return true


# Construye el mapa fijo y la aparición aleatoria del Paladín del tutorial.
func _start_tutorial_level_1() -> bool:
	if characters.size() != 1 or !(characters[0] is Paladin):
		push_error("El nivel 1 del tutorial necesita solo al Paladín.")
		return false

	var obstacle_rows: Array[Vector2i] = [
		Vector2i(4, 0),
		Vector2i(6, 1),
		Vector2i(8, 2),
		Vector2i(8, 7),
		Vector2i(6, 8),
		Vector2i(4, 9)
	]
	for row_data: Vector2i in obstacle_rows:
		for column in range(row_data.x, BoardState.ROWS):
			board.add_obstacle(Vector2i(column, row_data.y))

	for spawn_cell in spawn_cells:
		characters[0].current_cell = spawn_cell
		if !board.can_reach_goal(characters[0]):
			push_error("Una aparición del tutorial no tiene ruta hasta la meta.")
			return false

	characters[0].current_cell = spawn_cells.pick_random()
	mouse_tile.ground_tile = board_renderer.ground_tile
	spawn_characters()

	if !enemy_manager.generate_tutorial_level_1_enemies():
		return false
	if !spawn_scroll():
		return false

	board.add_log("Comienza el tutorial, nivel 1.")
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
