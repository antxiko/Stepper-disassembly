#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Stepper'
EDITOR = 'ASCII'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/Stepper-disassembly'
SHA1 = '1fa7398005fb0bd7075141035e8d888197162030'
TAM = 16384
CODIGO = 5884
DATOS = 10500
RUTINAS = 330
INSTRUCCIONES = 2791
COMENTARIOS = 1174


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Stepper</em> es un juego de ASCII de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Stepper</em> is a 1985 ASCII game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Stepper - desensamblado comentado',
        'claim': 'Cuatro estrellas por piso, y cogerlas en su orden vale 5000 puntos. Aqu&iacute; est&aacute;n <b>los 32 '
                 'pisos</b>, el mensaje del final traducido y <b>el editor de pisos que la portada no cuenta</b>.',
        'ficha': ['<b>ASCII, 1985</b>',
                  '<b>De Isoco</b>',
                  '32 pisos',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>1fa73980...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Stepper - commented disassembly',
        'claim': 'Four stars on each floor, and taking them in order is worth 5000 points. Here are <b>the 32 floors</b>, the '
                 'final message translated and <b>the floor editor the title screen does not mention</b>.',
        'ficha': ['<b>ASCII, 1985</b>', '<b>By Isoco</b>', '32 floors', '<b>16 KB</b>', '<b>MSX</b>', 'Dump <b>1fa73980...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html', 'EL-JUEGO.html', 'The game', 'El juego', 'stars, apples and enemies', 'estrellas, manzanas y enemigos'),
  ('THE-FLOORS.html', 'LOS-PISOS.html', 'The floors', 'Los pisos', 'all 32, and the ending', 'los 32, y el final'),
  ('THE-EDITOR.html',
   'EL-EDITOR.html',
   'The editor',
   'El editor',
   'how to get in and its keys',
   'c&oacute;mo se entra y sus teclas'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'eleven, in MP3', 'once, en MP3')],
 [('SECRETS.html', 'SECRETOS.html', 'Secrets', 'Secretos', 'the apple opens walls', 'la manzana abre paredes')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'a floor in 256 bytes', 'un piso en 256 bytes')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
