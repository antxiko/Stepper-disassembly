#!/usr/bin/env python3
"""Una partida que empieza en el piso que se diga: se aprieta una tecla en la portada y, al ir a montar la pantalla (80FDh), se escribe en E900h el piso."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import ROM, Maquina  # noqa: E402,F401


class Partida:
    def __init__(self, piso=1, monta=True):
        m = self.m = Maquina()
        self.ve = None
        assert m.hasta(0x8082, tope=3000) == 0x8082
        m.cuadros(4)
        m.pulsa("espacio")
        assert m.hasta(0x80FD, tope=600) == 0x80FD
        m.pulsa()
        m.mem[0xE900] = piso - 1
        if monta:
            assert m.hasta(0x8345, tope=2000) == 0x8345

    def b(self, a):
        return self.m.mem[a]

    def w(self, a):
        return self.m.mem[a] | self.m.mem[a + 1] << 8

    def pw(self, a, v):
        self.m.mem[a], self.m.mem[a + 1] = v & 255, v >> 8

    def cuadros(self, n=1):
        for _ in range(n):
            self.m.cuadros(1)
            if self.ve:
                self.ve()

    def empieza(self, lado="derecha"):
        """La primera flecha echa a andar al jugador: hasta entonces parpadea."""
        m = self.m
        m.hasta(0x836D, tope=900)
        m.cuadros(3)
        m.pulsa(lado)
        assert m.hasta(0x81CF, tope=900) == 0x81CF
        m.pulsa()
        self.cuadros(1)
