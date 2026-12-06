extends Character

class_name Paladin


const PROTECTION_COOLDOWN := 3

# Puede usar el escudo cuando la habilidad está lista.
var protection_ready := true

# Movimientos restantes para recuperar la habilidad.
var protection_steps_left := 0


func can_use_protection() -> bool:

	return alive and protection_ready


# Expone Protección mediante la interfaz común de habilidades.
func can_use_ability() -> bool:
	return can_use_protection()


# Activa Protección y registra el resultado en el log.
func activate_ability() -> bool:
	if use_protection():
		board.add_log("Paladín protegió a los aliados cercanos.")
		return true

	if can_use_protection():
		board.add_log("No hay aliados cercanos para proteger.")
	else:
		board.add_log(get_protection_status())

	return false


# Devuelve el estado de Protección para el HUD común.
func get_ability_status() -> String:
	return get_protection_status()


func get_display_name() -> String:
	return "Paladín"


func deselect_after_ability() -> bool:
	return true


# Protege al propio Paladín y a los aliados adyacentes de un golpe.
func use_protection() -> bool:

	if !can_use_protection():
		return false

	var protected_someone := false

	var directions: Array[Vector2i] = [
		Vector2i.ZERO,
		Vector2i(-1, -1),
		Vector2i(0, -1),
		Vector2i(1, -1),
		Vector2i(-1, 0),
		Vector2i(1, 0),
		Vector2i(-1, 1),
		Vector2i(0, 1),
		Vector2i(1, 1)
	]

	for dir in directions:

		var cell := current_cell + dir

		if !board.is_inside_board(cell):
			continue

		var target := board.get_occupant(cell)

		if target == null:
			continue

		if !target.alive:
			continue

		target.protection = true
		protected_someone = true

		board.add_log(
			target.name + " recibió un escudo."
		)

	if protected_someone:

		protection_ready = false
		protection_steps_left = PROTECTION_COOLDOWN

	return protected_someone


# Reduce la recarga de Protección al completar un movimiento.
func finish_move() -> void:

	if protection_steps_left > 0:

		protection_steps_left -= 1

		if protection_steps_left == 0:

			protection_ready = true


func get_protection_status() -> String:

	if protection_ready:

		return "Escudo listo"

	return "Escudo listo en %d pasos" % protection_steps_left


# Usa el salto compartido de uno o dos pasos en direcciones ortogonales.
func get_possible_moves_from(
	cell: Vector2i,
	ignore_units := false
) -> Array[Vector2i]:

	var directions: Array[Vector2i] = [
		Vector2i(1, 0),
		Vector2i(-1, 0),
		Vector2i(0, 1),
		Vector2i(0, -1)
	]

	return get_leap_moves_from(cell, directions, ignore_units)
