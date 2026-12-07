extends Node

class_name BoardRenderer

var board: BoardState
var ground_tile: TileMapLayer
var obstacle_tile: TileMapLayer
var destroyed_tile: TileMapLayer


# Conecta el estado del tablero con las capas que lo dibujan.
func setup(
	board_state: BoardState,
	ground_layer: TileMapLayer,
	obstacle_layer: TileMapLayer,
	destroyed_layer: TileMapLayer
) -> void:
	board = board_state
	ground_tile = ground_layer
	obstacle_tile = obstacle_layer
	destroyed_tile = destroyed_layer

	board.board_created.connect(render_board)
	board.obstacles_cleared.connect(_on_obstacles_cleared)
	board.obstacle_added.connect(_on_obstacle_added)
	board.obstacle_removed.connect(_on_obstacle_removed)
	board.cell_destroyed.connect(_on_cell_destroyed)


# Dibuja el terreno una vez creado el estado lógico de las celdas.
func render_board() -> void:
	ground_tile.clear()
	obstacle_tile.clear()
	destroyed_tile.clear()

	for x in range(BoardState.ROWS):
		for y in range(BoardState.COLUMNS):
			ground_tile.set_cell(
				Vector2i(x, y),
				0,
				Vector2i(randi_range(0, 31), 0),
				0
			)


# Dibuja un obstáculo registrado por BoardState.
func _on_obstacle_added(cell: Vector2i) -> void:
	if board.is_destroyed(cell) or !board.has_obstacle(cell):
		return

	var variants: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1, 0)]
	obstacle_tile.set_cell(cell, 3, variants.pick_random(), 0)


func _on_obstacle_removed(cell: Vector2i) -> void:
	obstacle_tile.erase_cell(cell)


func _on_obstacles_cleared() -> void:
	obstacle_tile.clear()


# Sustituye terreno y obstáculos por la apariencia de columna destruida.
func _on_cell_destroyed(cell: Vector2i) -> void:
	ground_tile.erase_cell(cell)
	obstacle_tile.erase_cell(cell)
	destroyed_tile.set_cell(cell, 4, Vector2i.ZERO, 0)


func cell_to_local(cell: Vector2i) -> Vector2:
	return ground_tile.map_to_local(cell)


func global_to_cell(global_position: Vector2) -> Vector2i:
	return ground_tile.local_to_map(ground_tile.to_local(global_position))
