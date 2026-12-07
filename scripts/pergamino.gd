extends Node2D

class_name Scroll

var current_cell: Vector2i
var board: BoardState
var board_renderer: BoardRenderer


func setup(board_state: BoardState, renderer: BoardRenderer):

	board = board_state
	board_renderer = renderer


# Coloca y muestra el pergamino en la celda recibida.
func spawn(cell: Vector2i):

	current_cell = cell
	position = board_renderer.cell_to_local(cell)
	visible = true


# Oculta el objeto después de que alguien lo recoja.
func collect():

	visible = false
