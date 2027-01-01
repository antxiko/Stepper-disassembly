#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Las escenas se montan escribiendo en memoria el piso, el sitio del jugador o la barra.
Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import ROM, Maquina, imagen  # noqa: E402
from PIL import Image  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))


JUEGO = (0, 24, 256, 192)


def casillas(p, *que):
    """Las casillas del piso con ese contenido: fila, columna y que hay."""
    return [((a - 0xED00) // 32, (a - 0xED00) % 32, p.m.mem[a]) for a in range(0xED00, 0xEF60) if p.m.mem[a] in que]


def pon(p, fila, columna):
    """El jugador, a media casilla de una, para que de el paso que le falta."""
    m = p.m.mem
    m[0xE91A], m[0xE91B] = columna * 8 - 4, fila * 8 + 0x20
    m[0xE92E], m[0xE92D], m[0xE927], m[0xE928] = 1, 0, 0, 0


def limpia(p):
    for k in range(3):
        p.m.mem[0xE952 + 16 * k + 1] = 0
    p.m.mem[0xE917] = 0
    for a in range(0x1B04, 0x1B14, 4):
        p.m.vram[a] = 0xC8


def jugando(piso=1, sin=True):
    p = J.Partida(piso)
    p.empieza()
    if sin:
        limpia(p)
    return p


def portada():
    m = Maquina()
    m.hasta(0x8082, tope=3000)
    m.cuadros(20)
    png(m, "portada")
    v = Cinta(m, 8)
    for _ in range(520):
        m.cuadros(1)
        v()
    gif(v.t, "titulo")


def pisos():
    for h in range(4):
        W = Image.new("RGB", (2 * 260 - 4, 4 * 196 - 4), (255, 255, 255))
        for k in range(8):
            p = J.Partida(8 * h + k + 1)
            W.paste(imagen(p.m.indices()).convert("RGB"), (k % 2 * 260, k // 2 * 196))
        W.save(os.path.join(CAR, "pisos-%d.png" % (h + 1)))


def un_piso(ordenado, nombre):
    """El primer piso entero: se pone al jugador en cada estrella, y luego sobre la salida."""
    p = jugando(1)
    m = p.m.mem
    COL = {0xC: 5, 0xD: 2, 0xE: 10, 0xF: 8}
    estrellas = {COL[q]: (f, c) for f, c, q in casillas(p, 12, 13, 14, 15)}
    ranuras = [m[0xE932 + k] >> 4 for k in range(4)]
    if not ordenado:
        ranuras = ranuras[1:] + ranuras[:1]
    p.ve = v = Cinta(p.m, 4)
    p.cuadros(20)
    for k in ranuras:
        pon(p, *estrellas[k])
        p.cuadros(45)
    sal = [c for c in range(32) if m[0xEF60 + c] != 1]
    print(nombre, "ranuras", [hex(m[0xE932 + k]) for k in range(4)], "van", m[0xE930], "salida", sal, hex(p.w(0xE918)))
    pon(p, 18, sal[0])
    for _ in range(900):
        p.cuadros(1)
        if m[0xE900] == 1:
            break
    print(nombre, "piso", m[0xE900] + 1, "vidas", m[0xE901], "puntos", 10 * p.w(0xE909))
    gif(v.t, nombre)


def piso_hecho():
    un_piso(True, "en-orden")
    un_piso(False, "sin-orden")


def manzanas():
    p = J.Partida(1)
    p.empieza()
    m = p.m.mem
    f, c, _ = casillas(p, 4)[3]
    print("manzanas", casillas(p, 4), [bytes(m[0xE952 + 16 * k:0xE956 + 16 * k]).hex() for k in range(3)])
    pon(p, 18, 22)
    p.ve = v = Cinta(p.m, 3)
    p.m.pulsa("izquierda")
    for q in range(300):
        p.cuadros(1)
        if m[0xE904]:
            break
    for k, x in enumerate((0x68, 0x78)):                 # dos enemigos, delante
        a = 0xE952 + 16 * k
        m[a + 2:a + 7] = bytes((x, 0xB0, 1, 1, 0))
    p.cuadros(4)
    p.m.pulsa("izquierda", "espacio")
    p.cuadros(6)
    p.m.pulsa()
    p.cuadros(150)
    print("manzanas: puntos", 10 * p.w(0xE909))
    gif(v.t, "manzana", JUEGO)


def desde_arriba():
    """Una manzana debajo del suelo: al caer encima, se suelta."""
    p = J.Partida(1)
    p.empieza()
    m = p.m.mem
    pon(p, 6, 29)
    m[0xE91A] = 232
    m[0xE927] = 2
    p.pw(0xE92B, 0x990B)
    m[0xE952 + 16 + 2:0xE952 + 16 + 7] = bytes((0xE8, 0xA8, 1, 1, 0))
    p.ve = v = Cinta(p.m, 3)
    p.cuadros(110)
    print("desde arriba: puntos", 10 * p.w(0xE909))
    gif(v.t, "desde-arriba", JUEGO)


def puntitos():
    p = jugando(8)
    p.ve = v = Cinta(p.m, 4)
    for t, n in (("derecha", 100), ("izquierda", 160), ("derecha", 60)):
        p.m.pulsa(t)
        p.cuadros(n)
    p.m.pulsa()
    gif(v.t, "puntos", JUEGO)


def saltos():
    for alto in (0, 1):
        p = jugando(16)
        pon(p, 18, 20)
        p.m.mem[0xE926] = alto
        p.cuadros(20)
        p.ve = v = Cinta(p.m, 2)
        alturas = []
        for t in ((), ("derecha",)):
            p.m.pulsa(*t, "espacio")
            p.cuadros(6)
            p.m.pulsa(*t)
            for _ in range(70):
                p.cuadros(1)
                alturas.append(p.m.mem[0xE91B])
        print("salto: sube", max(alturas) - min(alturas), "puntos")
        gif(v.t, "salto-alto" if alto else "salto", JUEGO)


def enemigos():
    for nombre, piso, n in (("azul", 1, 420), ("morado", 4, 900), ("rojo", 8, 300)):
        p = J.Partida(piso)
        p.empieza()
        m = p.m.mem
        p.ve = v = Cinta(p.m, 5)
        for _ in range(n):
            p.cuadros(1)
            if m[0xE91D]:
                break
        print(nombre, "muere", m[0xE91D], "energia", m[0xE91C])
        gif(v.t, nombre, JUEGO)


def barra():
    """La F blanca llena; la roja alarga la barra."""
    for q, nombre in ((6, "comida"), (7, "comida-roja")):
        p = jugando(7 if q == 7 else 2)
        m = p.m.mem
        m[0xE91C] = 40
        f, c, _ = casillas(p, q)[0]
        p.ve = v = Cinta(p.m, 4)
        p.cuadros(20)
        pon(p, f, c)
        p.cuadros(60)
        print(nombre, "energia", m[0xE91C], "tope", m[0xE902])
        gif(v.t, nombre)


def pierde():
    p = J.Partida(1)
    p.empieza()
    m = p.m.mem
    m[0xE901] = 1
    m[0xE91C] = 2
    p.ve = v = Cinta(p.m, 4)
    p.cuadros(420)
    gif(v.t, "pierde")


def menus():
    p = J.Partida(1)
    p.empieza()
    m = p.m
    m.pulsa("esc")
    p.cuadros(40)
    m.pulsa()
    png(m, "pausa", (0, 0, 256, 32), 3)
    m.pulsa("stop")
    p.cuadros(10)
    m.pulsa()
    p.cuadros(120)
    png(m, "mandos")
    p.ve = v = Cinta(m, 4)
    m.pulsa("f1")
    p.cuadros(6)
    m.pulsa()
    p.cuadros(110)
    for t in ("1",) * 1 + ("derecha", "1", "derecha", "1", "derecha", "4", "abajo", "3", "abajo", "3", "izquierda", "6", "izquierda", "a", "derecha", "derecha", "derecha", "c"):
        m.pulsa(t)
        p.cuadros(5)
        m.pulsa()
        p.cuadros(12)
    gif(v.t, "editor")


def final():
    p = J.Partida(32)
    p.empieza()
    m = p.m.mem
    limpia(p)
    m[0xE903] = 0
    p.pw(0xE909, 4321)
    m[0xE930], m[0xE918], m[0xE919] = 3, m[0xE918], m[0xE919]
    p.m.z.pc = 0x8466
    p.ve = v = Cinta(p.m, 6)
    espera = 0
    for q in range(4000):
        p.cuadros(1)
        espera = espera + 1 if p.m.z.pc in range(0x8597, 0x85A0) or 0 < espera < 90 else 0
        p.m.pulsa(*(("espacio",) if espera > 80 else ()))
        if any(bytes(p.m.vram[0x1800 + 32 * f:0x1820 + 32 * f]).find(bytes(c + 0x40 for c in (0x12, 0x1C, 0x18, 0x0C, 0x18))) >= 0 for f in range(24)) and q > 400:
            break                                       # lo que sigue es un telefono
    gif(v.t, "final")
    png(p.m, "despedida")


def sprites():
    V = J.Partida(1).m.vram
    im = Image.new("RGB", (16 * 36 - 4, 4 * 36 - 4), (0, 0, 0))
    for s in range(64):
        for y in range(16):
            w = V[0x3800 + 32 * s + y] << 8 | V[0x3810 + 32 * s + y]
            for x in range(16):
                if w >> (15 - x) & 1:
                    for a in ((0, 0), (1, 0), (0, 1), (1, 1)):
                        im.putpixel((s % 16 * 36 + 2 * x + a[0], s // 16 * 36 + 2 * y + a[1]), (255, 255, 255))
    im.save(os.path.join(CAR, "sprites.png"))


SONIDOS = {0x97DD: "letra", 0x97FB: "salida", 0x981A: "coge", 0x982B: "rojo", 0x983C: "pared", 0x984C: "choca"}


def sonidos():
    for a, nombre in SONIDOS.items():
        m = Maquina()
        m.hasta(0x8082, tope=3000)
        m.mem[0xF0F0:0xF0F2] = bytes((0x18, 0xFE))

        def llama(pc):
            m.z.sp = 0xF0E0
            m.pw(0xF0E0, 0xF0F0)
            m.z.pc = pc
            m.hasta(0xF0F0, tope=5)

        def toca():
            llama(0x878B)
            m.mem[0xE91F] = 1
            m.pw(0xE920, a + 1)
            for _ in range(40):
                llama(0x8771)
                m.cuadros(4)
                if not m.mem[0xE91F]:
                    break
            m.cuadros(40)
        graba(m, nombre, toca)
    p = J.Partida(8)
    graba(p.m, "empieza", lambda: p.empieza("derecha") or p.cuadros(20))
    p = jugando(5)
    p.m.mem[0xE93A] = 0
    graba(p.m, "musica", lambda: p.cuadros(64 * 7 * 2 * 2))
    p = jugando(1)
    p.m.mem[0xE91D] = 1
    graba(p.m, "muerte", lambda: p.cuadros(110))
    for orden in (0, 1):
        p = jugando(1)
        m = p.m.mem
        for k in range(4):
            m[0xE932 + k] = m[0xE932 + k] & 0xF0 | (m[0xE932 + k] >> 4 if orden else 0)
        p.m.z.pc = 0x8466
        graba(p.m, "con_bonus" if orden else "sin_bonus", lambda: p.cuadros(560 if orden else 420))


TODO = (portada, pisos, piso_hecho, manzanas, desde_arriba, puntitos, saltos, enemigos, barra, pierde, menus, final, sprites, sonidos)
if __name__ == "__main__":
    os.makedirs(CAR, exist_ok=True)
    os.makedirs(SON, exist_ok=True)
    for f in TODO:
        if len(sys.argv) < 4 or f.__name__ in sys.argv[3:]:
            f()
