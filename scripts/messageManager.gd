extends Node

class_name MessageManager


var board: BoardState

var scroll: Scroll


func setup(
	board_state: BoardState,
	scroll_node: Scroll
):

	board = board_state
	scroll = scroll_node


# =====================================
# PERGAMINO
# =====================================

# Recoge automáticamente el pergamino al entrar en su casilla.
func check_scroll(character: Character):

	if !character.alive:
		return

	if character.current_cell != scroll.current_cell:
		return

	if character.pick_message():

		scroll.collect()

		board.add_log(
			character.name + " ahora es portador."
		)


# Permite recoger el pergamino desde una casilla adyacente.
func use_collect(character: Character) -> bool:

	if !character.alive:
		return false

	if character.is_carrier():

		board.add_log(
			character.name + " ya es portador."
		)

		return false

	for cell in board.get_adjacent_cells(character.current_cell):

		if !board.has_scroll(cell):
			continue

		if character.pick_message():

			scroll.collect()

			board.add_log(
				character.name + " recogió el pergamino."
			)

			return true

	board.add_log(
		"No hay ningún pergamino cercano."
	)

	return false


# =====================================
# MOSTRAR
# =====================================

# Recoge el pergamino o lo copia a aliados adyacentes sin perder el original.
func use_show(character: Character) -> bool:

	if !character.alive:
		return false

	# Antes de ser portador,
	# el botón funciona como Recoger.
	if !character.is_carrier():

		return use_collect(character)

	if !character.show_message():
		return false

	var transmitted := false

	for cell in board.get_adjacent_cells(character.current_cell):

		var target: Character = board.get_occupant(cell)

		if target == null:
			continue

		if !target.alive:
			continue

		if target == character:
			continue

		if target.pick_message():

			transmitted = true

			board.add_log(
				target.name + " recibió el mensaje."
			)

	if !transmitted:

		board.add_log(
			"Ningún personaje recibió el mensaje."
		)

		return false

	board.add_log(
		character.name + " utilizó Mostrar."
	)

	return true
