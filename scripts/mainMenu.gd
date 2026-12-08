extends Control

class_name MainMenu


const QUICK_GAME_SCENE := "res://main.tscn"

@onready var quick_game_button: Button = $CenterContainer/MenuLayout/QuickGameButton
@onready var campaign_dialog: AcceptDialog = $CampaignDialog


func _ready() -> void:
	quick_game_button.grab_focus()


# Abre la partida táctica actual.
func _on_quick_game_pressed() -> void:
	var error := get_tree().change_scene_to_file(QUICK_GAME_SCENE)
	if error != OK:
		push_error("No se pudo abrir la partida rápida.")


# Informa que la campaña planeada aún no está disponible.
func _on_campaign_pressed() -> void:
	campaign_dialog.popup_centered()


# Cierra el juego.
func _on_exit_pressed() -> void:
	get_tree().quit()
