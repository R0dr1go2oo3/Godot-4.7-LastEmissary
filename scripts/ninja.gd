extends Character

class_name Ninja

const STEALTH_COOLDOWN := 3

# ---------------------------------
# Sigilo
# ---------------------------------

# Puede volver a usar la habilidad.
var stealth_ready := true

# Se activó la habilidad.
# El siguiente movimiento entrará en Sigilo.
var stealth_prepared := false

# El Ninja está oculto.
# Permanece así hasta realizar otro movimiento.
var stealth_active := false

# Movimientos restantes para recuperar la habilidad.
var stealth_steps_left := 0


# La habilidad está disponible si el Ninja no la preparó ni está oculto.
func can_use_stealth() -> bool:

	return stealth_ready \
		and !stealth_prepared \
		and !stealth_active


# Expone Sigilo mediante la interfaz común de habilidades.
func can_use_ability() -> bool:
	return can_use_stealth()


# Prepara Sigilo y registra el resultado en el log.
func activate_ability() -> bool:
	if activate_stealth():
		board.add_log("Ninja prepara el Sigilo.")
		return true

	board.add_log(get_stealth_status())
	return false


# Devuelve el estado de Sigilo para el HUD común.
func get_ability_status() -> String:
	return get_stealth_status()


# Prepara el Sigilo; se activa cuando el Ninja realiza su siguiente movimiento.
func activate_stealth() -> bool:

	if !can_use_stealth():
		return false

	stealth_ready = false
	stealth_prepared = true

	return true


# Actualiza el Sigilo y su recarga después de cada movimiento.
func finish_move() -> void:

	# ---------------------------------
	# Entrar en Sigilo
	# ---------------------------------

	if stealth_prepared:

		stealth_prepared = false
		stealth_active = true
		board.add_log("Ninja entra en Sigilo.")

		return

	# ---------------------------------
	# Salir del Sigilo
	# ---------------------------------

	if stealth_active:

		stealth_active = false
		stealth_steps_left = STEALTH_COOLDOWN
		board.add_log("Ninja sale del Sigilo.")

		return

	# ---------------------------------
	# Reducir recarga
	# ---------------------------------

	if stealth_steps_left > 0:

		stealth_steps_left -= 1

		if stealth_steps_left == 0:

			stealth_ready = true


func is_hidden() -> bool:

	return stealth_active


func get_stealth_status() -> String:

	if stealth_active:

		return "Oculto"

	if stealth_prepared:

		return "Sigilo preparado"

	if stealth_ready:

		return "Sigilo listo"

	return "Sigilo listo en %d pasos" % stealth_steps_left


# Usa el salto compartido de uno o dos pasos en direcciones diagonales.
func get_possible_moves_from(
	cell: Vector2i,
	ignore_units := false
) -> Array[Vector2i]:

	var directions: Array[Vector2i] = [
		Vector2i(1, 1),
		Vector2i(1, -1),
		Vector2i(-1, 1),
		Vector2i(-1, -1)
	]

	return get_leap_moves_from(cell, directions, ignore_units)
