# Stepper - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Stepper** (ASCII, 1985) para MSX, un cartucho de 16 KB.

- **100 %** del binario explicado: 5.884 bytes de código y 10.500 de datos con nombre; ni un byte sin asignar.
- **42,1 %** de las instrucciones comentadas, 330 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Los 32 pisos y lo que hay en cada uno: [LOS PISOS](docs/es/LOS-PISOS.md).
- El editor que la portada no cuenta: [EL EDITOR](docs/es/EL-EDITOR.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/Stepper-disassembly/es/>
(en inglés: <https://antxiko.github.io/Stepper-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `stepper.rom` (sha1 `1fa73980...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
