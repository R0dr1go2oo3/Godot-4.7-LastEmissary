# Last Emissary

Prototipo táctico por turnos creado con Godot 4.7. El jugador guía a un equipo por un tablero que se reduce, recoge y transmite un pergamino, y debe llevarlo hasta el extremo opuesto mientras sobrevive a los enemigos.

> **Estado del proyecto:** la partida táctica actual es jugable. La campaña de nueve niveles descrita más abajo es el plan de diseño; su progresión y sus desbloqueos todavía no están implementados.

## Ejecutar

Abre `project.godot` con Godot 4.7. El juego inicia en `main_menu.tscn`: **Partida rápida** abre `main.tscn`; **Campaña** abre el menú de tutorial y mundos; **Salir** cierra el juego. El tutorial muestra una cuadrícula 3 × 3: el nivel 1 abre su mapa fijo con el Paladín en una de cuatro posiciones aleatorias, mientras los niveles restantes todavía no inician partidas. Los tres mundos aparecen bloqueados.

## Partida actual

### Tablero y objetivo

- El tablero tiene 25 columnas y 10 filas. Las coordenadas empiezan en `(0, 0)` y terminan en `(24, 9)`.
- Los obstáculos se generan al azar. El generador intenta crear un tablero en el que todos los personajes tengan una ruta hasta el final; permite hasta 100 intentos antes de informar un error.
- En la partida actual aparecen Paladín, Ninja, Sumo y Robot. Empiezan en la columna `x = 0`.
- El pergamino aparece en una casilla libre entre `x = 9` y `x = 14` (columnas 10–15 para el jugador). Se recoge al entrar en su casilla o mediante la interacción cercana.
- Cualquier personaje que lleve el pergamino gana al llegar a `x = 24`. Después de recogerlo, la derrota ocurre si mueren todos sus portadores.
- **Mostrar** transmite copias del mensaje a los aliados vivos adyacentes que todavía no lo tienen. El portador original conserva el suyo. La acción se consume si otro aliado recibe el mensaje.

### Turnos, acciones y temporizador

- Cada aliado puede realizar una acción de movimiento por turno. El Robot dispone de tres; Sobrecarga puede elevar su límite a cuatro.
- Las habilidades se activan por separado del contador de acciones de movimiento. Cada personaje aplica sus propias reglas de disponibilidad y recarga.
- El jugador puede terminar el turno desde el botón del HUD. Después actúan los enemigos y comienza el siguiente turno del jugador.
- En los modos con reloj, el turno del jugador dura 15 segundos por cada aliado vivo: cuatro aliados dan 60 segundos. Si un aliado muere durante la cuenta regresiva, se restan 15 segundos. El reloj se detiene durante el turno enemigo y el turno termina automáticamente al agotarse el tiempo. El nivel 1 del tutorial no usa temporizador.
- Al terminar los turnos 4, 8, 12 y sucesivos, se destruyen las dos columnas más a la izquierda. Se eliminan las unidades, los enemigos, los obstáculos y el pergamino que estuvieran allí.

### Aliados

| Aliado | Movimiento | Habilidad |
| --- | --- | --- |
| Paladín | Avanza hasta dos casillas en direcciones ortogonales. | Protección da un escudo al propio Paladín y a los aliados cercanos; cada escudo bloquea un golpe. |
| Ninja | Avanza hasta dos casillas en diagonal. | Sigilo lo oculta de los objetivos enemigos hasta que vuelva a moverse. |
| Sumo | Se mueve en ocho direcciones y puede saltar sobre una unidad u obstáculo. | Pisotón destruye obstáculos y elimina enemigos en las ocho casillas vecinas. |
| Robot | Se desplaza en ocho direcciones y dispone de tres acciones por turno. | Sobrecarga aumenta a cuatro sus acciones disponibles durante el turno. |

Las recargas de Paladín, Ninja y Sumo avanzan con sus movimientos. La recarga de Sobrecarga se gestiona al cerrar el turno del Robot.

### Enemigos

La partida actual intenta generar 10 torretas ortogonales, 10 torretas diagonales, 5 guerreros ortogonales, 5 guerreros diagonales y 2 generales de tropa. Si no quedan casillas libres, omite las apariciones restantes y lo indica en el registro.

- **Torretas ortogonales y diagonales:** no se mueven; disparan por líneas de hasta dos casillas en su orientación y pueden alcanzar a varios aliados.
- **Guerreros ortogonales y diagonales:** se mueven una casilla en su orientación y atacan a corta distancia.
- **General de tropa** (`jefe.gd` en el código): se mueve y ataca en ocho direcciones, con alcance de hasta dos casillas. Es el enemigo de la partida rápida, no el jefe final planeado para la campaña.
- La IA ataca si ya tiene un objetivo o puede alcanzar uno en el turno. Si no, elige un movimiento aleatorio y prefiere las casillas fuera del alcance inmediato de los aliados.

## Controles

- **Clic izquierdo:** seleccionar un aliado o moverlo a una casilla resaltada.
- **Clic derecho:** recoger un pergamino cercano o usar **Mostrar** para transmitirlo.
- **Q:** activar la habilidad del aliado seleccionado.
- **Espacio:** terminar el turno.
- **Fin de turno:** cerrar el turno del jugador antes de que se agote el tiempo.
- **Menú principal:** salir de la partida actual y volver al menú.

El HUD muestra el turno, las acciones y habilidades de los aliados y el registro de eventos. En los modos con reloj, el temporizador aparece en la esquina superior derecha.

## Plan de campaña: nueve niveles

La campaña está pensada para presentar las reglas de forma gradual y aprovechar los personajes y enemigos actuales. El calendario de desbloqueos forma parte del plan acordado; los enfoques de misión son una propuesta para desarrollarlo y se pueden ajustar durante las pruebas.

| Nivel | Equipo disponible | Progresión y enfoque sugerido |
| --- | --- | --- |
| 1 | Paladín | Presentar movimiento, obstáculos, pergamino y objetivo. |
| 2 | Paladín | Completar el tramo inicial en solitario; al superar el nivel se desbloquea el Ninja. |
| 3 | Paladín y Ninja | Introducir Sigilo, movimiento diagonal y rutas alternativas. |
| 4 | Paladín y Ninja | Poner a prueba la coordinación entre ambos; al superar el nivel se desbloquea el Sumo. |
| 5 | Paladín, Ninja y Sumo | Introducir Pisotón para despejar obstáculos y amenazas cercanas. |
| 6 | Paladín, Ninja y Sumo | Combinar sus habilidades bajo más presión; al superar el nivel se desbloquea el Robot. |
| 7 | Equipo completo | Presentar Sobrecarga y decisiones entre los cuatro estilos de juego. |
| 8 | Equipo completo | Preparar el enfrentamiento final con enemigos y colapso del tablero combinados. |
| 9 | Equipo completo | Nivel final centrado en el jefe de campaña. |

### Tutorial: nivel 1

El nivel usa un tablero fijo de 25 × 10. Las bandas de rocas empiezan en `x = 4` para `y = 0` y `y = 9`, en `x = 6` para `y = 1` y `y = 8`, y en `x = 8` para `y = 2` y `y = 7`; ocupan el resto de cada fila hasta `x = 24`. El Paladín aparece al azar en `(0, 0)`, `(0, 3)`, `(0, 6)` o `(0, 9)`.

| Enemigo | Casillas `(x, y)` |
| --- | --- |
| Torreta diagonal | `(5, 3)`, `(5, 6)` |
| Torreta ortogonal | `(9, 3)`, `(9, 6)` |
| Guerrero ortogonal | `(13, 4)` |
| Guerrero diagonal | `(18, 5)` |

El general de tropa no aparece en este nivel. El pergamino conserva su aparición aleatoria en las columnas 10–15 para el jugador, en una casilla libre.

**Ritmo del temporizador:** el nivel 1 del tutorial no tiene límite de tiempo para facilitar el aprendizaje. Si el nivel 2 mantiene la regla general, dará 15 segundos por turno al Paladín en solitario; el tiempo aumentará a medida que se desbloquee el equipo.

La partida rápida sigue iniciando una partida aleatoria con los cuatro aliados. El nivel 1 del tutorial usa un mapa fijo y solo el Paladín; los demás niveles todavía no cargan escenarios. Aún faltan implementar la disponibilidad progresiva de personajes y guardar el avance. Para construir la campaña con los recursos existentes, se pueden variar el diseño o la semilla del tablero, las posiciones iniciales, la composición de enemigos, la presencia de aliados y el ritmo del colapso antes de añadir nuevos objetos o enemigos.

## Organización del código

| Archivo | Responsabilidad |
| --- | --- |
| `mainMenu.gd` | Gestiona los menús principal, de campaña y tutorial, además de la partida rápida y la salida. |
| `main.gd` | Construye la configuración inicial y selecciona el equipo según el modo de juego. |
| `gameConfig.gd` | Agrupa dependencias y el modo de juego para preparar la partida. |
| `manager.gd` | Prepara los sistemas del juego y sincroniza los cambios con el HUD. |
| `playerController.gd` | Procesa clics y habilidad, selección de aliados, movimiento e interacción con el pergamino. |
| `gameFlow.gd` | Controla victoria, derrota, final de turno, fase enemiga y temporizador. |
| `turnManager.gd` | Controla acciones, disponibilidad de aliados, recargas y colapso del tablero. |
| `gameSetup.gd` | Genera un tablero válido y coloca aliados, pergamino y enemigos. |
| `boardState.gd` | Mantiene el estado lógico del tablero, ocupación, obstáculos, rutas y columnas destruidas. |
| `boardRenderer.gd` | Dibuja el tablero y convierte entre coordenadas de celdas y posiciones visuales. |
| `character.gd` | Define vida, movimiento, acciones y transporte del pergamino compartidos por los aliados. |
| `ninja.gd`, `paladin.gd`, `sumo.gd`, `robot.gd` | Implementan movimiento y habilidades particulares de cada aliado. |
| `messageManager.gd` | Gestiona la recogida y transmisión del pergamino. |
| `enemy.gd` | Define vida, movimiento, alcance, objetivos y daño comunes de los enemigos. |
| `enemyAI.gd` | Prioriza ataques posibles y, si no los hay, elige un movimiento seguro. |
| `enemyManager.gd` | Genera los enemigos aleatorios de partida rápida o las posiciones fijas del nivel 1; conserva su registro y ejecuta sus turnos. |
| `torretaOrtogonal.gd`, `torretaDiagonal.gd` | Definen las líneas de ataque de las torretas. |
| `guerreroOrtogonal.gd`, `guerreroDiagonal.gd`, `jefe.gd` | Definen los guerreros móviles y el general de tropa. |
| `hud.gd`, `logManager.gd` | Presentan turno, acciones, temporizador, registro y botones. |
| `mouseTile.gd`, `movesTile.gd` | Dibujan la casilla bajo el cursor y los movimientos disponibles. |
| `pergamino.gd` | Controla la posición y visibilidad del objeto de misión. |

## Escenas y recursos

- `main_menu.tscn` contiene los menús principal, de campaña y tutorial sobre el fondo gris. `main.tscn` contiene la partida rápida; `tutorial_level_1.tscn` reutiliza esa escena con la configuración fija del mapa y el equipo de un solo Paladín.
- Las demás escenas `.tscn` contienen instancias reutilizables de aliados, enemigos y pergamino.
- `sprites/` contiene las texturas de terreno, obstáculos, unidades, enemigos y resaltados. Los archivos `.import` son metadatos de importación de Godot; los `.uid` identifican recursos del proyecto.
- `.godot/` contiene caché local del editor y está excluida del control de versiones.

## Configuración

- `project.godot`: nombre del proyecto, controles de entrada y escena de inicio.
- `export_presets.cfg`: perfiles de exportación para macOS y Windows.
- `.gitignore`, `.gitattributes` y `.editorconfig`: exclusiones y convenciones del repositorio.
