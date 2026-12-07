# Last Emissary

Prototipo táctico por turnos hecho con Godot 4.7. El jugador guía cuatro personajes por un tablero aleatorio, recoge y transmite un pergamino, evita enemigos y alcanza la última columna.

## Ejecutar

Abre `project.godot` con Godot 4.7 y ejecuta la escena principal `main.tscn`. La configuración de exportación está en `export_presets.cfg`.

## Juego

- El tablero mide 25 columnas por 10 filas. Las coordenadas son `(x, y)`, desde `(0, 0)` hasta `(24, 9)`.
- Paladín, Ninja, Sumo y Robot aparecen en la columna `x = 0`. Los obstáculos se generan al azar y el tablero se regenera hasta 100 veces para asegurar una ruta a la meta para cada personaje; si falla la generación o no hay espacio para el pergamino, muestra un error y permite reiniciar.
- El pergamino aparece en una casilla libre entre `x = 9` y `x = 14` (columnas 10–15 para el jugador). Al entrar en su casilla se recoge automáticamente. Un portador que llega a `x = 24` gana; si el pergamino ya se recogió y mueren todos sus portadores, la partida termina en derrota.
- **Mostrar** entrega copias del mensaje a los aliados vivos adyacentes que aún no lo tengan; quien lo transmite conserva el suyo.
- Cada personaje puede realizar una acción por turno; el Robot puede realizar hasta tres y la Sobrecarga aumenta ese límite a cuatro. El jugador puede terminar el turno desde el HUD; entonces actúan los enemigos.
- Al terminar cada cuarto turno se destruyen dos columnas desde la izquierda. Las unidades, enemigos, obstáculos y pergamino que estén allí se eliminan.
- La partida genera 10 torretas ortogonales, 10 diagonales, 5 guerreros de cada orientación y 2 jefes. Las torretas son inmóviles; los guerreros y jefes buscan acercarse y atacar al terminar el turno del jugador. Si se agotan las casillas, se omiten los enemigos restantes y se avisa en el registro.

### Controles

- Clic izquierdo: seleccionar una unidad o moverla a una casilla resaltada.
- Clic derecho: recoger un pergamino adyacente o usar **Mostrar** para transmitirlo a aliados adyacentes. Mostrar consume una acción cuando alguien recibe el mensaje.
- `Q`: habilidad de la unidad seleccionada.
- Botones del HUD: terminar el turno o reiniciar la partida.

## Código

`main.gd` conecta entrada, escena y dependencias; `manager.gd` coordina selección, acciones, victoria y derrota.

| Archivo | Responsabilidad |
| --- | --- |
| `boardState.gd` | Estado lógico del tablero, ocupación, obstáculos, celdas destruidas, rutas y consultas. |
| `boardRenderer.gd` | Dibujo de terreno, obstáculos y columnas destruidas; conversión entre celdas y posiciones. |
| `character.gd` | Estado, movimiento, vida y transporte del mensaje compartidos por aliados. |
| `turnManager.gd` | Acciones por turno, disponibilidad y recarga del Robot. |
| `gameSetup.gd` | Generación de un tablero válido y aparición de unidades y pergamino. |
| `messageManager.gd` | Recogida y transmisión del pergamino. |
| `enemy.gd` | Estado, movimiento válido, objetivos, alcance y daño comunes a enemigos. |
| `enemyAI.gd` | Política común para atacar, buscar alcance y elegir movimientos seguros. |
| `enemyManager.gd` | Aparición, registro y ejecución de turnos enemigos. |
| `logManager.gd` | Historial limitado de eventos y sincronización con el HUD. |
| `hud.gd` | Turno, acciones, historial y botones. |
| `mouseTile.gd` | Cursor y alcance de ataque bajo el puntero. |
| `movesTile.gd` | Resaltado de selección y movimientos posibles. |
| `pergamino.gd` | Posición y visibilidad del objeto de misión. |
| `ninja.gd` | Movimiento diagonal y Sigilo. |
| `paladin.gd` | Movimiento ortogonal y Protección. |
| `sumo.gd` | Movimiento en ocho direcciones y Pisotón. |
| `robot.gd` | Movimiento en ocho direcciones y Sobrecarga. |
| `torretaOrtogonal.gd`, `torretaDiagonal.gd` | Torretas que disparan en líneas rectas o diagonales. |
| `guerreroOrtogonal.gd`, `guerreroDiagonal.gd` | Guerreros que se desplazan y atacan en su eje. |
| `jefe.gd` | Enemigo que se desplaza y ataca en ocho direcciones. |

## Escenas y recursos

- `main.tscn` contiene el tablero, aliados, pergamino, gestores, HUD y cámara.
- Las demás escenas `.tscn` son instancias reutilizables de los cuatro aliados, cinco tipos de enemigo y el pergamino.
- `sprites/` contiene las texturas PNG de terreno, obstáculos, unidades, enemigos y resaltados. Los archivos `.import` son metadatos que Godot genera para importar esas texturas; los `.uid` identifican recursos del proyecto.
- `.godot/` es caché local del editor y está excluida del control de versiones.

## Configuración

- `project.godot`: escena de inicio, versión y controles de entrada.
- `export_presets.cfg`: perfiles de exportación para macOS y Windows.
- `.gitignore`, `.gitattributes` y `.editorconfig`: exclusiones y convenciones del repositorio.
