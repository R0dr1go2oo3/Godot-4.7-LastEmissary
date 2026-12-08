extends CanvasLayer

class_name HUD

signal end_turn_pressed


@onready var turn_label: Label = $PanelContainer/HBoxContainer/VBoxContainerL/turnLabel
@onready var timer_label: Label = $TimerPanel/timerLabel
@onready var timer_panel: PanelContainer = $TimerPanel
@onready var actions_label: RichTextLabel = $PanelContainer/HBoxContainer/VBoxContainerL/actionsLabel
@onready var log_label: RichTextLabel = $PanelContainer/HBoxContainer/VBoxContainerC/log
@onready var end_turn_button: Button = $PanelContainer/HBoxContainer/VBoxContainerR/finTurno


func _ready() -> void:

	if turn_label == null:
		push_error("No se encontró turnLabel.")

	if timer_label == null:
		push_error("No se encontró timerLabel.")

	if timer_panel == null:
		push_error("No se encontró TimerPanel.")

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


# Muestra u oculta el reloj según el modo de juego.
func set_timer_visible(visible: bool) -> void:
	if timer_panel != null:
		timer_panel.visible = visible


# Muestra el tiempo restante o indica que el reloj está pausado.
func set_time_remaining(seconds: int) -> void:
	if timer_label == null:
		return

	if seconds < 0:
		timer_label.text = "Tiempo: --:--"
		timer_label.add_theme_color_override("font_color", Color.BLACK)
		return

	var minutes := seconds / 60
	var remaining_seconds := seconds % 60
	timer_label.text = "Tiempo: %02d:%02d" % [minutes, remaining_seconds]
	timer_label.add_theme_color_override(
		"font_color",
		Color.RED if seconds <= 10 else Color.BLACK
	)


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
