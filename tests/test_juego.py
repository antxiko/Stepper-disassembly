"""El cartucho ejecutado. Hace falta la BIOS de un MSX japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


def partida(piso, enemigos=False):
    p = J.Partida(piso)
    p.empieza()
    if not enemigos:
        p.m.mem[0xE917] = 0
    return p


def pon(p, fila, columna):
    m = p.m.mem
    m[0xE91A], m[0xE91B] = columna * 8 - 4, fila * 8 + 0x20
    m[0xE92E], m[0xE92D], m[0xE927], m[0xE928] = 1, 0, 0, 0


class Juego(unittest.TestCase):
    def acaba(self, giro):
        """El piso 1 con las estrellas cogidas en el orden de las ranuras, o corridas: piso, vidas y puntos."""
        p = partida(1)
        m = p.m.mem
        color = {5: 0xC, 2: 0xD, 10: 0xE, 8: 0xF}
        orden = [m[0xE932 + k] >> 4 for k in range(4)]
        for c in orden[giro:] + orden[:giro]:
            a = next(a for a in range(0xED00, 0xEF60) if m[a] == color[c]) - 0xED00
            pon(p, a // 32, a % 32)
            p.cuadros(45)
        self.assertEqual(m[0xE930], 4)
        pon(p, 18, next(c for c in range(32) if m[0xEF60 + c] != 1))
        for _ in range(900):
            p.cuadros(1)
            if m[0xE900] == 1:
                break
        return m[0xE900], m[0xE901], 10 * p.w(0xE909)

    def test_las_estrellas_en_orden_dan_cinco_mil(self):
        self.assertEqual((self.acaba(0), self.acaba(1)), ((1, 6, 6500), (1, 6, 1500)))

    def test_el_rojo_gasta_pero_no_mata(self):
        p = partida(8, True)
        m = p.m.mem
        p.cuadros(200)
        antes = m[0xE91C]
        for _ in range(20):
            m[0xE954], m[0xE955] = m[0xE91A], m[0xE91B]
            p.cuadros(2)
        self.assertLess(m[0xE91C], antes - 30)
        self.assertEqual(m[0xE91D], 0)

    def test_la_manzana_hace_una_escalera(self):
        p = partida(1)
        m = p.m.mem
        pon(p, 18, 18)
        p.cuadros(10)
        m[0xE904], m[0xE91A] = 1, 14 * 8
        pared = 0xED00 + 18 * 32 + 12
        self.assertEqual(m[pared], 1)
        p.m.pulsa("izquierda")
        p.cuadros(4)
        p.m.pulsa("izquierda", "espacio")
        p.cuadros(6)
        p.m.pulsa()
        p.cuadros(60)
        self.assertEqual(m[pared], 3)

    def test_la_p_sube_cuarenta(self):
        sube = []
        for alto in (0, 1):
            p = partida(16)
            pon(p, 18, 20)
            m = p.m.mem
            m[0xE926] = alto
            p.cuadros(20)
            suelo = m[0xE91B]
            p.m.pulsa("espacio")
            p.cuadros(6)
            p.m.pulsa()
            a = []
            for _ in range(70):
                p.cuadros(1)
                a.append(suelo - m[0xE91B])
            sube.append(max(a))
        self.assertEqual(sube, [24, 40])

    def test_solo_el_morado_se_esconde(self):
        """La cuenta de las medias vueltas, a punto de dar la vuelta."""
        sale = []
        for clase in (0, 1):
            p = partida(1, True)
            m = p.m.mem
            m[0xE953], m[0xE95D] = clase, 0xFF
            visto = False
            for _ in range(60):
                p.cuadros(1)
                visto |= m[0xE952] != 0
            sale.append(visto)
        self.assertEqual(sale, [False, True])


if __name__ == "__main__":
    unittest.main()
