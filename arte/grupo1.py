# Os 6 OVNIs de 1 listra (M09). Desenho nosso, só inspirado no estilo que o PO escolheu.

import math

from realista import Nave as Ovni

LADOS = (-1, 1)


def falcao():
    o = Ovni("Falcao")
    o.fuselagem([(-5.4, 1.1, 0.8, 0.7, 0.85), (-3.2, 1.8, 1.1, 1.0, 0.75), (0.6, 1.7, 1.1, 1.1, 0.75), (4.4, 0.9, 0.5, 0.7, 0.9), (8.4, 0.15, 0.1, 0.12, 1)])
    o.asa((0, -3.6, 0.7), (0, -5.6, 4.0), (3.0, 1.2), (0.36, 0.12))
    for l in LADOS:
        # Asa grande enflechada, asas menores em X e aletas na frente.
        o.asa((l * 1.3, -0.8, 0.1), (l * 8.8, -4.0, -0.2), (5.0, 1.3), (0.8, 0.18), luz=True)
        for c in LADOS:
            o.asa((l * 1.1, -2.4, c * 0.5), (l * 5.6, -4.8, c * 3.8), (2.4, 0.8), (0.4, 0.12))
        o.asa((l * 0.9, 3.4, 0.1), (l * 2.9, 2.4, 0.3), (1.5, 0.6), (0.24, 0.1))
        o.canhao((l * 8.7, -3.2, -0.2), 4.0, 0.15)
        o.caixa("Escuro", (1.2, 3.4, 1.1), (l * 2.1, -0.6, -0.5), chanfro=0.25, afinar=(0.8, 0.9))
        o.farol((l * 2.1, 1.2, -0.55), 0.46, fundo=0.6)
        o.motor((l * 0.95, -6.0, 0.05), 0.85, (0, -1, 0), fundo=1.8, petalas=14)
        for i in range(2):
            o.haste("Escuro", (l * (4.2 + i * 1.5), -2.6 - i * 0.6, -0.65), (l * (4.2 + i * 1.5), 0.6 - i * 0.6, -0.65), 0.22, 0.2, lados=8)
            o.haste("Metal", (l * (4.2 + i * 1.5), 0.6 - i * 0.6, -0.65), (l * (4.2 + i * 1.5), 1.3 - i * 0.6, -0.65), 0.2, 0.02, lados=8)
    o.cabeca((0, 0.4, 2.45), 0.98, "fenda", listras=1)
    return o


def ariete():
    o = Ovni("Ariete")
    # Roda gigante em pé atrás do corpo.
    for y in (-2.6, -1.2):
        o.anel("Escuro", 5.0, 0.32, (0, y, 0.9), (0, 1, 0), lados=44)
    o.anel("Metal", 5.05, 0.14, (0, -1.9, 0.9), (0, 1, 0), lados=44, tubo=5)
    for i in range(16):
        a = 2 * math.pi * i / 16
        c, s = math.cos(a), math.sin(a)
        o.haste("Metal", (c * 5.0, -2.6, 0.9 + s * 5.0), (c * 5.0, -1.2, 0.9 + s * 5.0), 0.16, lados=6)
        if i % 2 == 0:
            o.haste("Escuro", (c * 1.2, -1.9, 0.9 + s * 1.2), (c * 4.9, -1.9, 0.9 + s * 4.9), 0.2, lados=6)
    o.cilindro("Escuro", 1.5, 2.0, (0, -1.9, 0.9), (0, 1, 0), lados=24)
    o.caixa("Escuro", (4.4, 3.8, 3.0), (0, 0.2, -0.4), chanfro=0.7, afinar=(0.8, 0.85))
    # Aríete: a cabeça de bater, com pontas.
    o.cilindro("Escuro", 1.9, 1.8, (0, 2.6, -0.6), (0, 1, 0), lados=28, chanfro=0.3)
    o.anel("Metal", 1.85, 0.22, (0, 3.3, -0.6), (0, 1, 0), lados=28, tubo=6)
    o.anel("Luz", 1.3, 0.12, (0, 3.52, -0.6), (0, 1, 0), lados=28, tubo=5)
    o.cilindro("Metal", 0.95, 1.1, (0, 3.9, -0.6), (0, 1, 0), r2=0.35, lados=20)
    for i in range(6):
        a = math.radians(30 + i * 60)
        x, z = math.cos(a), math.sin(a)
        o.haste("Metal", (x * 1.6, 3.3, -0.6 + z * 1.6), (x * 1.9, 4.5, -0.6 + z * 1.9), 0.24, 0.04, lados=6)
    for l in LADOS:
        o.perna([(l * 1.9, 1.0, 0), (l * 4.6, 2.2, 0.9), (l * 5.6, 3.0, -3.8)], 0.85)
        o.perna([(l * 1.9, -0.8, -0.4), (l * 4.8, -2.4, 0.4), (l * 6.0, -3.2, -3.8)], 0.85)
        o.caixa("Escuro", (1.7, 1.7, 1.0), (l * 4.6, 2.2, 1.2), giro=(0, l * 20, 0), chanfro=0.25, afinar=(0.7, 0.7))
        o.farol((l * 2.5, 1.2, 1.6), 0.6, fundo=0.9)
    o.cabeca((0, 0.4, 3.0), 1.15, "mascara", listras=1)
    return o


def bombardeiro():
    o = Ovni("Bombardeiro")
    # Bombardeiro de asa larga, com quatro bombas acesas penduradas.
    o.fuselagem([(-5.6, 1.0, 0.8, 0.7, 0.85), (-3.2, 1.9, 1.2, 1.2, 0.7), (1.2, 2.0, 1.2, 1.4, 0.65), (3.6, 1.6, 0.8, 1.2, 0.75), (5.2, 0.8, 0.2, 0.7, 0.9)])
    o.farol((0, 5.5, -0.35), 0.6, fundo=0.8)
    for l in LADOS:
        o.asa((l * 1.5, -0.4, 0.4), (l * 9.3, -2.4, 0.9), (4.8, 2.0), (1.0, 0.32), luz=True)
        o.asa((l * 1.0, -4.4, 0.4), (l * 3.0, -5.8, 3.2), (2.6, 1.2), (0.36, 0.14))
        for x, y in ((3.7, -0.6), (6.1, -1.2)):
            o.haste("Escuro", (l * x, y, 0.3), (l * x, y, -0.9), 0.35)
            o.torno("Escuro", [(0, -2.0), (0.42, -1.9), (0.55, -1.4), (0.95, -0.6), (1.0, 0.4), (0.8, 1.1), (0.52, 1.5), (0.45, 1.36), (0, 1.32)], (l * x, y, -1.8), (0, 1, 0), 20)
            o.torno("Luz", [(0, 1.62), (0.3, 1.52), (0.42, 1.36)], (l * x, y, -1.8), (0, 1, 0), 14)
            for f in (-0.3, 0.5):
                o.anel("Metal", 0.98, 0.1, (l * x, y + f, -1.8), (0, 1, 0), lados=20, tubo=5)
            o.anel("Luz", 0.99, 0.06, (l * x, y + 0.1, -1.8), (0, 1, 0), lados=20)
            for i in range(4):
                a = math.pi / 4 + i * math.pi / 2
                o.asa((l * x + 0.4 * math.cos(a), y - 1.6, -1.8 + 0.4 * math.sin(a)), (l * x + 1.15 * math.cos(a), y - 2.0, -1.8 + 1.15 * math.sin(a)), (1.0, 0.6), (0.12, 0.08))
        o.fuselagem([(-2.6, 0.5, 0.5, 0.5, 1), (-1.0, 0.8, 0.75, 0.75, 0.9), (1.4, 0.7, 0.65, 0.65, 0.9)], (l * 4.9, -0.8, 1.2))
        o.farol((l * 4.9, 0.8, 1.2), 0.56, fundo=0.5)
        o.motor((l * 4.9, -3.8, 1.2), 0.62, (0, -1, 0), petalas=12)
    o.motor((0, -6.0, 0), 0.9, (0, -1, 0), fundo=1.4, petalas=14)
    o.cabeca((0, 0.8, 2.6), 1.0, "fenda", listras=1)
    return o


def vulcao():
    o = Ovni("Vulcao")
    o.caixa("Escuro", (4.2, 3.6, 3.8), (0, -0.4, 0), chanfro=0.8, afinar=(0.8, 0.85))
    o.farol((0, 1.9, -0.1), 1.9, fundo=1.4, garras=8)
    o.anel("Luz", 2.15, 0.1, (0, 1.9, -0.1), (0, 1, 0), lados=30, tubo=5)
    for l in LADOS:
        # Duas turbinas grandes dos lados e quatro menores nos cantos.
        o.haste("Escuro", (l * 1.8, -0.4, 0), (l * 5.4, -0.2, 0), 0.7, 0.6)
        o.caixa("Metal", (2.4, 0.3, 0.3), (l * 3.6, 0.45, 0.3), chanfro=0.06)
        o.farol((l * 6.3, 0.2, 0), 1.55, fundo=2.2, garras=6)
        o.anel("Escuro", 1.6, 0.2, (l * 6.3, -0.2, 0), (0, 1, 0), lados=22, tubo=6)
        for c in LADOS:
            o.haste("Escuro", (l * 1.5, -0.6, c * 1.2), (l * 3.7, -0.6, c * 3.0), 0.5, 0.42)
            o.farol((l * 3.9, 0, c * 3.2), 1.05, fundo=1.8)
            o.caixa("Escuro", (2.0, 0.5, 0.35), (l * 5.4, -0.6, c * 2.6), chanfro=0.08)
            o.haste("Metal", (l * 5.3, -0.6, c * 2.6), (l * 5.5, -0.4, c * 1.3), 0.18, lados=8)
        o.haste("Metal", (l * 0.9, -1.8, 1.8), (l * 1.1, -2.2, 6.4), 0.16, 0.06, lados=8)
    for i in range(3):
        o.caixa("Metal", (0.4, 1.5, 0.9), ((i - 1) * 1.0, -0.2, -2.2), chanfro=0.1, afinar=(1, 0.7))
    o.farol((0, -2.4, 0), 1.2, (0, -1, 0), fundo=0.9)
    o.cabeca((0, 0, 3.4), 1.15, "mascara", listras=1)
    return o


def garra():
    o = Ovni("Garra")

    def pinca(pos):
        """Mão em forma de C, aberta para a frente."""
        x, y, z = pos
        o.cilindro("Escuro", 0.8, 0.9, (x, y, z), (0, 0, 1), lados=18)
        o.cilindro("Luz", 0.42, 0.12, (x, y, z + 0.5), lados=14, chanfro=0)
        o.anel("Metal", 0.62, 0.1, (x, y, z + 0.46), lados=18, tubo=5)
        for c in LADOS:
            o.caixa("Escuro", (0.55, 2.0, 0.8), (x + c * 0.95, y + 0.95, z), giro=(0, 0, c * -14), chanfro=0.12)
            o.caixa("Metal", (0.4, 1.5, 0.6), (x + c * 0.95, y + 2.4, z), giro=(0, 0, c * 28), chanfro=0.1, afinar=(0.6, 0.9))

    o.caixa("Escuro", (4.8, 3.2, 1.8), (0, 0, 0), chanfro=0.45, afinar=(0.85, 0.85))
    o.caixa("Metal", (3.6, 0.4, 0.8), (0, 1.55, 0), giro=(-10, 0, 0), chanfro=0.12)
    for i in range(4):
        o.caixa("Luz", (0.4, 0.14, 0.3), ((i - 1.5) * 0.75, 1.78, 0.02), chanfro=0.03)
    o.cilindro("Escuro", 1.5, 1.0, (0, 0, -1.3), r2=1.9, lados=24)
    o.farol((0, 0, -2.0), 1.0, (0, 0, -1), fundo=0.8)
    for l in LADOS:
        o.esfera("Escuro", (1.1, 1.1, 1.1), (l * 2.7, -0.3, 0.2), lados=16)
        o.perna([(l * 2.8, -0.3, 0.2), (l * 5.4, -1.8, 1.5), (l * 6.8, 0.2, 0.2), (l * 6.6, 2.0, -0.8)], 0.68, garra=False)
        pinca((l * 6.6, 2.7, -0.8))
        o.caixa("Escuro", (0.9, 0.9, 1.6), (l * 1.9, -1.0, 1.4), chanfro=0.15, afinar=(0.7, 0.7))
    # Terceiro braço, que passa por cima da cabeça.
    o.perna([(0, -1.4, 0.4), (0, -4.2, 2.6), (0, -3.4, 5.6), (0, -0.4, 6.4)], 0.72, garra=False)
    pinca((0, 0.4, 6.3))
    o.cabeca((0, 0.4, 2.3), 1.1, "olhos", listras=1, gola=False)
    return o


def cacador():
    o = Ovni("Cacador")
    # Robô inteiro, voando com as pernas para trás.
    o.caixa("Escuro", (3.0, 2.0, 2.6), (0, 0, 1.2), giro=(-14, 0, 0), chanfro=0.45, afinar=(1.35, 1.1))
    o.caixa("Metal", (2.6, 0.4, 1.3), (0, 1.15, 1.9), giro=(-14, 0, 0), chanfro=0.2)
    o.cilindro("Luz", 0.45, 0.2, (0, 1.4, 1.8), (0, 1, 0.2), lados=6, chanfro=0)
    o.caixa("Escuro", (2.0, 1.5, 1.4), (0, -0.4, -0.7), chanfro=0.3, afinar=(1.2, 1.1))
    # Engrenagem acesa nas costas.
    o.cilindro("Escuro", 2.6, 0.5, (0, -1.7, 2.6), (0, 1, 0), lados=32)
    o.anel("Luz", 1.9, 0.14, (0, -1.42, 2.6), (0, 1, 0), lados=32, tubo=5)
    o.anel("Luz", 1.9, 0.14, (0, -1.98, 2.6), (0, 1, 0), lados=32, tubo=5)
    for i in range(14):
        a = 2 * math.pi * i / 14
        o.caixa(
            "Metal", (0.6, 0.5, 0.6), (math.cos(a) * 2.8, -1.7, 2.6 + math.sin(a) * 2.8),
            giro=(0, -math.degrees(a), 0), chanfro=0.08,
        )
    for l in LADOS:
        o.esfera("Escuro", (1.15, 1.1, 1.0), (l * 2.6, 0, 2.2), lados=16)
        o.anel("Luz", 0.85, 0.1, (l * 2.9, 0, 2.2), (l, 0, 0.3), lados=20, tubo=5)
        o.perna([(l * 2.7, 0, 2.0), (l * 4.2, -0.6, 0.2), (l * 4.6, 1.8, -0.4)], 0.62, garra=False)
        # Espada de energia.
        o.caixa("Metal", (1.3, 0.35, 0.4), (l * 4.65, 2.5, -0.4), chanfro=0.08)
        o.haste("Escuro", (l * 4.6, 1.5, -0.4), (l * 4.65, 2.5, -0.4), 0.26, lados=8)
        o.haste("Luz", (l * 4.65, 2.6, -0.4), (l * 5.1, 8.0, 0.1), 0.34, 0.05, lados=4)
        o.perna([(l * 0.8, -0.6, -1.2), (l * 1.3, -1.6, -3.4), (l * 1.4, -4.4, -4.2)], 0.78, garra=False)
        o.caixa("Escuro", (0.9, 0.7, 1.7), (l * 1.4, -4.9, -4.4), giro=(-20, 0, 0), chanfro=0.15, afinar=(0.8, 0.8))
        o.cilindro("Luz", 0.35, 0.2, (l * 1.4, -5.35, -4.4), (0, -1, 0), lados=14, chanfro=0)
    o.cabeca((0, 0.4, 4.4), 0.95, "fenda", listras=1, gola=False)
    o.haste("Metal", (0, -0.2, 5.8), (0, -1.4, 7.0), 0.3, 0.04, lados=6)
    return o


TODOS = [falcao, cacador, garra, bombardeiro, vulcao, ariete]
