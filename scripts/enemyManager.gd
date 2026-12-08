extends Node

class_name EnemyManager


const ORTHOGONAL_TURRETS :=  10
const DIAGONAL_TURRETS := 10

const ORTHOGONAL_WARRIORS := 5
const DIAGONAL_WARRIORS := 5

const BOSSES := 2


var board: BoardState
var board_renderer: BoardRenderer
var enemy_container: Node2D

var enemies: Array[Enemy] = []
# Detiene el resto de apariciones cuando se agota el espacio libre.
var spawn_capacity_exhausted := false

var torreta_ortogonal_scene: PackedScene
var torreta_diagonal_scene: PackedScene
var guerrero_ortogonal_scene: PackedScene
var guerrero_diagonal_scene: PackedScene
var jefe_scene: PackedScene


# =====================================
# SETUP
# =====================================

func setup(
	board_state: BoardState,
	renderer: BoardRenderer,
	container: Node2D,
	torreta_ortogonal: PackedScene,
	torreta_diagonal: PackedScene,
	guerrero_ortogonal: PackedScene,
	guerrero_diagonal: PackedScene,
	jefe: PackedScene
):

	board = board_state
	board_renderer = renderer
	enemy_container = container

	torreta_ortogonal_scene = torreta_ortogonal
	torreta_diagonal_scene = torreta_diagonal
	guerrero_ortogonal_scene = guerrero_ortogonal
	guerrero_diagonal_scene = guerrero_diagonal
	jefe_scene = jefe


# =====================================
# GENERACIÓN
# =====================================

# Genera las torretas, los guerreros y los jefes de la partida.
func generate_enemies():

	clear_enemies()
	spawn_capacity_exhausted = false

	spawn_orthogonal_turrets()
	if spawn_capacity_exhausted:
		return

	spawn_diagonal_turrets()
	if spawn_capacity_exhausted:
		return

	spawn_orthogonal_warriors()
	if spawn_capacity_exhausted:
		return

	spawn_diagonal_warriors()
	if spawn_capacity_exhausted:
		return

	generate_boss()


# Coloca el grupo fijo de enemigos del nivel 1 del tutorial.
func generate_tutorial_level_1_enemies() -> bool:
	clear_enemies()
	spawn_capacity_exhausted = false

	var placements: Array[Dictionary] = [
		{"scene": torreta_diagonal_scene, "cell": Vector2i(5, 3)},
		{"scene": torreta_diagonal_scene, "cell": Vector2i(5, 6)},
		{"scene": torreta_ortogonal_scene, "cell": Vector2i(9, 3)},
		{"scene": torreta_ortogonal_scene, "cell": Vector2i(9, 6)},
		{"scene": guerrero_ortogonal_scene, "cell": Vector2i(13, 4)},
		{"scene": guerrero_diagonal_scene, "cell": Vector2i(18, 5)}
	]

	for placement: Dictionary in placements:
		var scene: PackedScene = placement["scene"]
		var cell: Vector2i = placement["cell"]
		if spawn_enemy(scene, cell) == null:
			return false

	return true


func spawn_orthogonal_turrets() -> void:

	for i in ORTHOGONAL_TURRETS:
		if spawn_capacity_exhausted:
			return

		spawn_orthogonal_turret(
			board.get_random_free_cell(3, 23)
		)


func spawn_diagonal_turrets() -> void:

	for i in DIAGONAL_TURRETS:
		if spawn_capacity_exhausted:
			return

		spawn_diagonal_turret(
			board.get_random_free_cell(3, 23)
		)


func spawn_orthogonal_warriors() -> void:

	for i in ORTHOGONAL_WARRIORS:
		if spawn_capacity_exhausted:
			return

		spawn_orthogonal_warrior(
			board.get_random_free_cell(9, 23)
		)


func spawn_diagonal_warriors() -> void:

	for i in DIAGONAL_WARRIORS:
		if spawn_capacity_exhausted:
			return

		spawn_diagonal_warrior(
			board.get_random_free_cell(9, 23)
		)


func generate_boss() -> void:

	for i in BOSSES:
		if spawn_capacity_exhausted:
			return

		spawn_boss(
			board.get_random_free_cell(19, 24)
		)


# =====================================
# SPAWN
# =====================================

func spawn_orthogonal_turret(cell: Vector2i) -> Enemy:

	return spawn_enemy(
		torreta_ortogonal_scene,
		cell
	)


func spawn_diagonal_turret(cell: Vector2i) -> Enemy:

	return spawn_enemy(
		torreta_diagonal_scene,
		cell
	)


func spawn_orthogonal_warrior(cell: Vector2i) -> Enemy:

	return spawn_enemy(
		guerrero_ortogonal_scene,
		cell
	)


func spawn_diagonal_warrior(cell: Vector2i) -> Enemy:

	return spawn_enemy(
		guerrero_diagonal_scene,
		cell
	)


func spawn_boss(cell: Vector2i) -> Enemy:

	return spawn_enemy(
		jefe_scene,
		cell
	)


# Instancia un enemigo, lo registra y lo coloca en el tablero.
func spawn_enemy(
	scene: PackedScene,
	cell: Vector2i
) -> Enemy:

	if spawn_capacity_exhausted:
		return null

	if !board.is_cell_free(cell):
		spawn_capacity_exhausted = true
		board.add_log(
			"No quedan casillas libres; se omiten los enemigos restantes."
		)
		return null

	var enemy := scene.instantiate() as Enemy

	enemy.name += "_" + str(enemies.size())

	enemy_container.add_child(enemy)

	enemy.setup_board(board, board_renderer)
	enemy.spawn(cell)

	enemies.append(enemy)

	return enemy


# =====================================
# TURNO
# =====================================

# Ejecuta una vez el turno de cada enemigo que siga activo.
func enemy_turn():

	board.add_log("Comienza el turno enemigo.")

	var current_enemies: Array[Enemy] = enemies.duplicate()

	for enemy in current_enemies:

		if enemy == null:
			continue

		if !is_instance_valid(enemy):
			continue

		EnemyAI.take_turn(enemy)


# =====================================
# CONSULTAS
# =====================================

func get_enemy_at(cell: Vector2i) -> Enemy:

	for enemy in enemies:

		if enemy.current_cell == cell:
			return enemy

	return null


func has_enemy(cell: Vector2i) -> bool:

	return get_enemy_at(cell) != null


# =====================================
# GESTIÓN
# =====================================

# Quita al enemigo del registro y libera su nodo.
func remove_enemy(enemy: Enemy):

	if enemy == null:
		return

	enemies.erase(enemy)

	if is_instance_valid(enemy):

		enemy.queue_free()


func clear_enemies():

	for enemy in enemies:

		if enemy != null and is_instance_valid(enemy):

			enemy.queue_free()

	enemies.clear()
