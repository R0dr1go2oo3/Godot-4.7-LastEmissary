extends CanvasLayer

class_name HUD

signal end_turn_pressed


@onready var turn_label: Label = $PanelContainer/HBoxContainer/VBoxContainerL/turnLabel
@onready var actions_label: RichTextLabel = $PanelContainer/HBoxContainer/VBoxContainerL/actionsLabel
@onready var log_label: RichTextLabel = $PanelContainer/HBoxContainer/VBoxContainerC/log
@onready var end_turn_button: Button = $PanelContainer/HBoxContainer/VBoxContainerR/finTurno


func _ready() -> void:

	if turn_label == null:
		push_error("No se encontró turnLabel.")

	if actions_label == null:
		push_error("No se encontró actionsLabel.")

	if log_label == null:
		push_error("No se encontró log.")

	if end_turn_button == null:
		push_error("No se encontró finTurno.")


# Actualiza el indicador del turno actual.
func set_turn(turn: int) -> void:

	if turn_label == null:
		return

	turn_label.text = "Turno: " + str(turn)


# Muestra el estado y las acciones disponibles de cada aliado.
func set_actions(text: String) -> void:

	if actions_label == null:
		return

	actions_label.text = text


# Añade una línea y desplaza el historial hasta el evento más reciente.
func add_log(text: String) -> void:

	if log_label == null:
		return

	log_label.append_text(text + "\n")

	# Mantiene visible la última acción del historial.
	log_label.scroll_to_line(log_label.get_line_count())


func clear_log() -> void:

	if log_label == null:
		return

	log_label.clear()


# Notifica al gestor que el jugador quiere terminar el turno.
func _on_fin_turno_pressed() -> void:

	end_turn_pressed.emit()
