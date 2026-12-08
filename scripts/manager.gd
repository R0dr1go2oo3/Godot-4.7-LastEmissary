extends Node

class_name GameManager

var characters: Array[Character] = []

@onready var turn_manager: TurnManager = $turnManager
@onready var message_manager: MessageManager = $messageManager
@onready var game_setup: GameSetup = $gameSetup
@onready var enemy_manager: EnemyManager = $enemyManager
@onready var board_renderer: BoardRenderer = $boardRenderer
@onready var player_controller: PlayerController = $playerController
@onready var game_flow: GameFlow = $gameFlow

# Como logManager es hermano de manager, no hijo.
@onready var log_manager: LogManager = $"../logManager"

# El HUD está en el CanvasLayer.
@onready var hud: HUD = $"../HUD"


# Configura los sistemas desde un objeto con dependencias nombradas.
func setup(config: GameConfig) -> void:
	if config == null:
		push_error("No se recibió la configuración de la partida.")
		return

	var board: BoardState = config.board_state
	characters = config.characters
	var scroll: Scroll = config.scroll
	var timer_enabled := config.game_mode != GameConfig.MODE_TUTORIAL_LEVEL_1

	config.mouse_tile.board = board
	board_renderer.setup(
		board,
		config.ground_tile,
		config.obstacle_tile,
		config.destroyed_tile
	)

	log_manager.setup(hud)
	board.setup_log_manager(log_manager)
	board.setup_characters(characters)

	turn_manager.setup(board, characters)
	message_manager.setup(board, scroll)
	enemy_manager.setup(
		board,
		board_renderer,
		config.enemy_container,
		config.torreta_ortogonal_scene,
		config.torreta_diagonal_scene,
		config.guerrero_ortogonal_scene,
		config.guerrero_diagonal_scene,
		config.jefe_scene
	)
	board.setup_enemy_manager(enemy_manager)
	board.setup_scroll(scroll)

	player_controller.setup(
		board,
		board_renderer,
		config.moves_tile,
		turn_manager,
		message_manager,
		game_flow
	)
	game_flow.setup(
		board,
		characters,
		scroll,
		turn_manager,
		enemy_manager,
		log_manager,
		timer_enabled
	)

	for character in characters:
		character.died.connect(game_flow.on_character_died)

	game_setup.setup(
		board,
		board_renderer,
		config.mouse_tile,
		scroll,
		characters,
		enemy_manager,
		config.game_mode
	)

	game_flow.state_changed.connect(update_hud)
	player_controller.state_changed.connect(update_hud)
	if hud != null:
		hud.end_turn_pressed.connect(game_flow.end_turn)
		game_flow.timer_updated.connect(hud.set_time_remaining)
		hud.set_timer_visible(timer_enabled)

	if !game_setup.start_game():
		var error_message := "No se pudo iniciar la partida. Pulsa Menú principal para volver."
		game_flow.finish_game(error_message, false)
		if hud != null:
			hud.set_turn(turn_manager.turn)
			hud.set_actions(error_message)
		return

	game_flow.start_player_turn_timer()
	update_hud()


# Refresca turno, acciones, habilidades y estado de los aliados.
func update_hud() -> void:
	if hud == null or turn_manager == null:
		return

	hud.set_turn(turn_manager.turn)
	var text := ""

	for character in characters:
		var display_name := character.get_display_name()
		if !character.alive:
			text += display_name + " : Muerto\n"
			continue

		text += display_name + " : " + character.get_turn_status(
			turn_manager.get_actions_used(character)
		)

		var ability_status := character.get_ability_status()
		if !ability_status.is_empty():
			text += " | " + ability_status
		if character.protection:
			text += " | Escudo"
		if character.is_carrier():
			text += " | Portador"

		text += "\n"

	hud.set_actions(text)


# Vuelve al menú principal.
func _on_main_menu_pressed() -> void:
	var error := get_tree().change_scene_to_file("res://main_menu.tscn")
	if error != OK:
		push_error("No se pudo volver al menú principal.")
