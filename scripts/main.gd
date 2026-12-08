extends Node2D


@export_enum("Partida rápida", "Tutorial - Nivel 1")
var game_mode := GameConfig.MODE_QUICK_MATCH

@onready var game_manager: GameManager = $manager

@onready var board_state = $boardState

@onready var full_tile: TileMapLayer = $boardState/groundTile
@onready var obstacle_tile: TileMapLayer = $boardState/obstacleTile
@onready var destroyed_tile: TileMapLayer = $boardState/destroyedTile
@onready var empty_tile: TileMapLayer = $boardState/mouseTile
@onready var select_tile: TileMapLayer = $boardState/movesTile

@onready var paladin: Character = $characters/Paladin
@onready var ninja: Character = $characters/Ninja
@onready var sumo: Character = $characters/Sumo
@onready var robot: Character = $characters/Robot

@onready var enemy_container: Node2D = $enemy

@export var torreta_ortogonal_scene: PackedScene
@export var torreta_diagonal_scene: PackedScene
@export var guerrero_ortogonal_scene: PackedScene
@export var guerrero_diagonal_scene: PackedScene
@export var jefe_scene: PackedScene

@onready var scroll: Scroll = $items/pergamino


# Conecta tablero, unidades, gestores y escenas al iniciar la partida.
func _ready():

	var characters: Array[Character]
	if game_mode == GameConfig.MODE_TUTORIAL_LEVEL_1:
		characters = [paladin]
		ninja.queue_free()
		sumo.queue_free()
		robot.queue_free()
	else:
		characters = [ninja, paladin, sumo, robot]

	var config := GameConfig.new()
	config.game_mode = game_mode
	config.board_state = board_state
	config.ground_tile = full_tile
	config.obstacle_tile = obstacle_tile
	config.destroyed_tile = destroyed_tile
	config.mouse_tile = empty_tile as MouseTile
	config.moves_tile = select_tile
	config.characters = characters
	config.scroll = scroll
	config.enemy_container = enemy_container
	config.torreta_ortogonal_scene = torreta_ortogonal_scene
	config.torreta_diagonal_scene = torreta_diagonal_scene
	config.guerrero_ortogonal_scene = guerrero_ortogonal_scene
	config.guerrero_diagonal_scene = guerrero_diagonal_scene
	config.jefe_scene = jefe_scene

	game_manager.setup(config)
