extends RefCounted

class_name GameConfig

const MODE_QUICK_MATCH := 0
const MODE_TUTORIAL_LEVEL_1 := 1

# Referencias de escena agrupadas para configurar la partida por nombre.
var game_mode := MODE_QUICK_MATCH
var board_state: BoardState
var ground_tile: TileMapLayer
var obstacle_tile: TileMapLayer
var destroyed_tile: TileMapLayer
var mouse_tile: MouseTile
var moves_tile: TileMapLayer
var characters: Array[Character] = []
var scroll: Scroll
var enemy_container: Node2D

var torreta_ortogonal_scene: PackedScene
var torreta_diagonal_scene: PackedScene
var guerrero_ortogonal_scene: PackedScene
var guerrero_diagonal_scene: PackedScene
var jefe_scene: PackedScene
