extends Control

class_name MainMenu


const QUICK_GAME_SCENE := "res://main.tscn"
const TUTORIAL_LEVEL_1_SCENE := "res://tutorial_level_1.tscn"

@onready var main_menu_panel: CenterContainer = $CenterContainer
@onready var campaign_menu_panel: CenterContainer = $CampaignMenuPanel
@onready var tutorial_levels_panel: CenterContainer = $TutorialLevelsPanel
@onready var quick_game_button: Button = $CenterContainer/MenuLayout/QuickGameButton
@onready var campaign_tutorial_button: Button = $CampaignMenuPanel/CampaignLayout/TutorialButton
@onready var tutorial_level_grid: GridContainer = $TutorialLevelsPanel/TutorialLayout/LevelGrid
@onready var first_tutorial_level_button: Button = $TutorialLevelsPanel/TutorialLayout/LevelGrid/Level1Button
@onready var level_notice_dialog: AcceptDialog = $LevelNoticeDialog


func _ready() -> void:
	quick_game_button.grab_focus()

	for level_number in range(1, 10):
		var level_button := tutorial_level_grid.get_node(
			"Level%dButton" % level_number
		) as Button
		level_button.pressed.connect(
			_on_tutorial_level_pressed.bind(level_number)
		)


# Abre la partida táctica actual.
func _on_quick_game_pressed() -> void:
	var error := get_tree().change_scene_to_file(QUICK_GAME_SCENE)
	if error != OK:
		push_error("No se pudo abrir la partida rápida.")


# Abre el menú con las opciones de campaña.
func _on_campaign_pressed() -> void:
	main_menu_panel.hide()
	campaign_menu_panel.show()
	campaign_tutorial_button.grab_focus()


# Abre la cuadrícula de niveles del tutorial.
func _on_tutorial_pressed() -> void:
	campaign_menu_panel.hide()
	tutorial_levels_panel.show()
	first_tutorial_level_button.grab_focus()


# Vuelve desde campaña al menú principal.
func _on_campaign_back_pressed() -> void:
	campaign_menu_panel.hide()
	main_menu_panel.show()
	quick_game_button.grab_focus()


# Vuelve desde los niveles al menú de campaña.
func _on_tutorial_back_pressed() -> void:
	tutorial_levels_panel.hide()
	campaign_menu_panel.show()
	campaign_tutorial_button.grab_focus()


# Mantiene los botones de nivel como marcadores hasta implementar las partidas.
func _on_tutorial_level_pressed(level_number: int) -> void:
	if level_number == 1:
		var error := get_tree().change_scene_to_file(TUTORIAL_LEVEL_1_SCENE)
		if error != OK:
			push_error("No se pudo abrir el nivel 1 del tutorial.")
		return

	level_notice_dialog.dialog_text = (
		"El nivel %d todavía no está implementado." % level_number
	)
	level_notice_dialog.popup_centered()


# Cierra el juego.
func _on_exit_pressed() -> void:
	get_tree().quit()
