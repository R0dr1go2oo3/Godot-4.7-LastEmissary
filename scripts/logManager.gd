extends Node

class_name LogManager


const MAX_LINES := 15


var hud: HUD = null

var history: Array[String] = []

var enabled := true


func setup(hud_node: HUD):

	hud = hud_node
	enabled = true


# Guarda el evento, limita el historial y refresca el HUD.
func log(text: String):

	if !enabled:
		return

	print(text)

	history.append(text)

	while history.size() > MAX_LINES:

		history.remove_at(0)

	update_hud()


func disable():

	enabled = false


# Vuelve a pintar en el HUD las líneas conservadas.
func update_hud():

	if hud == null:
		return

	hud.clear_log()

	for line in history:

		hud.add_log(line)
