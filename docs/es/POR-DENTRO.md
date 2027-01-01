# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 5.884 bytes |
| Datos | 10.500 bytes |
| Instrucciones | 2.791 |
| Comentadas | 1.174, el 42,1 % |
| Rutinas y etiquetas | 330 |
| sha1 del volcado | `1fa7398005fb0bd7075141035e8d888197162030` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 433 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## Un piso en 256 bytes

Los pisos son **la mitad del cartucho**. Cada uno lleva veinte filas de 32 casillas **a dos bits por casilla**: nada, pared, puntito o escalera. Detrás va una lista con lo demás, a tres bytes por cosa: qué es y dónde (`despliega_los_pisos`, 0x82C9).

Al arrancar, los 32 se pasan a la RAM a cuatro bits por casilla, para que el editor pueda poner cualquier cosa en cualquier sitio.

## Todo se mira en el piso

No se mira la pantalla, sino una copia con **un byte por casilla**. Lo que hay en el centro del cuerpo decide qué pasa (`mira_lo_que_pisa`, 0x893E). Los enemigos **marcan la casilla que ocupan**, para no juntarse (`marca_la_casilla`, 0x8D84).

## El salto es una lista

Lo que se sube en cada vuelta está escrito, y el salto alto es **otra lista con cuatro pasos más** (`salta`, 0x8BA3).

## Las ranuras, en medio byte

Cada ranura guarda en una mitad el color que pide y en la otra el que se ha cogido. Para saber si están en orden, se dan la vuelta las dos mitades y **el byte tiene que quedar igual** (`mira_una_ranura`, 0x849F).

## Los dos lados, con un dibujo

Los dibujos que miran a la izquierda no están guardados: se vuelven al arrancar (`vuelve_un_sprite`, 0x960B).

![los sprites](../imagenes/sprites.png)

*Los sprites, en blanco, ya vueltos.*

## Qué se ha comprobado

- Las escenas se han montado escribiendo en la memoria el piso, el sitio del monigote y de los enemigos o la barra, y dejando luego correr el juego en nuestro emulador.
- Las estrellas en orden y sin orden, lo que salta la P, que el rojo no mata, que la manzana hace una escalera en la pared y que solo el morado se esconde.
- Hay otro volcado con la portada cambiada por otra firma. No lo hemos usado.
- No hemos probado a grabar y leer la cinta del editor, ni el juego en un MSX de verdad.
