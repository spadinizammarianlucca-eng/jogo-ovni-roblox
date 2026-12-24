# Os 6 OVNIs de 3 listras (M10). Desenho nosso, só inspirado no estilo que o PO escolheu.

import math

from realista import Nave as Ovni

LADOS = (-1, 1)


def pinca(o, pos, s=1.0):
    """Garra de três dedos, aberta para a frente."""
    x, y, z = pos
    o.cilindro("Escuro", 0.75 * s, 0.9 * s, pos, (0, 1, 0), lados=16)
    o.anel("Metal", 0.72 * s, 0.12 * s, (x, y + 0.4 * s, z), (0, 1, 0), lados=16, tubo=5)
    o.cilindro("Luz", 0.42 * s, 0.14, (x, y + 0.5 * s, z), (0, 1, 0), lados=14, chanfro=0)
    for i in range(3):
        a = math.radians(90 + i * 120)
        c, d = math.cos(a), math.sin(a)
        meio = (x + c * 1.25 * s, y + 1.1 * s, z + d * 1.25 * s)
        o.haste("Escuro", (x + c * 0.6 * s, y + 0.2 * s, z + d * 0.6 * s), meio, 0.3 * s, 0.26 * s, lados=8)
        o.haste("Metal", meio, (x + c * 0.45 * s, y + 2.4 * s, z + d * 0.45 * s), 0.26 * s, 0.04, lados=8)


def centuriao():
    o = Ovni("Centuriao")
    o.caixa("Escuro", (4.0, 2.8, 2.8), (0, 0, 0.2), chanfro=0.5, afinar=(1.2, 1.05))
    o.caixa("Metal", (3.0, 0.4, 1.3), (0, 1.45, 0.8), giro=(-8, 0, 0), chanfro=0.15)
    o.caixa("Luz", (2.0, 0.14, 0.2), (0, 1.75, 0.8), giro=(-8, 0, 0), chanfro=0.03)
    o.cilindro("Escuro", 1.1, 1.8, (0, 0, -1.9), r2=1.5, lados=20)
    o.farol((0, 0, -2.9), 0.95, (0, 0, -1), fundo=0.8)
    for l in LADOS:
        o.esfera("Escuro", (1.3, 1.2, 1.2), (l * 3.2, -0.1, 1.1), lados=18)
        o.anel("Metal", 1.2, 0.14, (l * 3.2, -0.1, 1.1), (l, 0, 0.5), lados=22, tubo=6)
        o.farol((l * 1.3, -1.7, 0.6), 0.7, (0, -1, 0), fundo=1.3)
    # Braço direito: uma balestra com corda de energia.
    o.perna([(3.4, -0.1, 0.9), (5.4, -0.6, -0.2), (5.8, 1.8, -0.4)], 0.62, garra=False)
    o.caixa("Escuro", (0.9, 4.6, 0.8), (5.8, 3.2, -0.3), chanfro=0.15)
    for l in LADOS:
        o.haste("Metal", (5.8, 4.8, -0.3), (5.8 + l * 1.9, 4.4, -0.3), 0.3, 0.22, lados=8)
        o.haste("Metal", (5.8 + l * 1.9, 4.4, -0.3), (5.8 + l * 2.6, 3.0, -0.3), 0.22, 0.08, lados=8)
        o.haste("Luz", (5.8 + l * 2.55, 3.1, -0.3), (5.8, 1.8, 0.2), 0.09, lados=6)
    o.haste("Luz", (5.8, 1.6, 0.3), (5.8, 6.8, 0.3), 0.16, 0.04, lados=6)
    # Braço esquerdo: escudo redondo aceso na borda.
    o.perna([(-3.4, -0.1, 0.9), (-5.2, -0.6, 0.2), (-5.2, 1.6, 0.1)], 0.62, garra=False)
    o.cilindro("Escuro", 2.6, 0.4, (-5.4, 2.4, 0.1), (-0.25, 1, 0), lados=32, chanfro=0.12)
    o.anel("Luz", 2.45, 0.13, (-5.45, 2.62, 0.1), (-0.25, 1, 0), lados=36, tubo=5)
    o.anel("Metal", 1.5, 0.13, (-5.45, 2.65, 0.1), (-0.25, 1, 0), lados=28, tubo=5)
    o.esfera("Metal", (0.7, 0.5, 0.7), (-5.45, 2.65, 0.1), lados=16)
    o.cabeca((0, 0.2, 3.1), 1.15, "fenda", listras=3, gola=False)
    # Crista do elmo, atrás das listras.
    for i in range(4):
        o.caixa("Metal", (0.9, 0.45, 0.9), (0, -1.75 - i * 0.12, 4.2 - i * 0.6), giro=(30 + i * 18, 0, 0), chanfro=0.1)
    return o


def polvo():
    o = Ovni("Polvo")
    o.esfera("Escuro", (2.8, 2.5, 1.9), (0, 0, 0), lados=26, aneis=14)
    o.anel("Metal", 2.75, 0.22, (0, 0, 0), lados=36, tubo=6)
    o.farol((0, 2.9, -0.3), 1.1, fundo=0.9)
    o.cilindro("Escuro", 1.6, 1.2, (0, 0, -1.8), r2=1.1, lados=24)
    o.farol((0, 0, -2.6), 0.9, (0, 0, -1), fundo=0.7)
    for l in LADOS:
        # Três tentáculos de cada lado: alto, médio e baixo.
        for pontos, s in (
            ([(l * 1.8, -1.2, 0.8), (l * 3.8, -2.6, 3.2), (l * 5.8, -1.8, 5.2), (l * 6.6, 0.6, 5.4)], 0.85),
            ([(l * 2.4, -0.2, 0.0), (l * 5.0, -1.6, 0.9), (l * 7.6, -0.4, 0.6), (l * 7.9, 1.8, -0.1)], 0.95),
            ([(l * 1.8, 0.4, -0.8), (l * 3.6, -0.6, -2.8), (l * 5.0, 1.0, -4.0), (l * 4.4, 3.0, -4.0)], 0.85),
        ):
            o.perna(pontos, 0.62, garra=False)
            for i in range(1, 3):
                x, y, z = pontos[i]
                rumo = [pontos[i + 1][k] - pontos[i][k] for k in range(3)]
                o.anel("Luz", 0.62, 0.09, (x, y, z), rumo, lados=18, tubo=5)
            x, y, z = pontos[3]
            pinca(o, (x, y + 0.4, z), s)
        o.caixa("Luz", (0.5, 0.15, 0.22), (l * 1.6, 2.05, 0.55), giro=(0, 0, l * -30), chanfro=0.03)
    o.cabeca((0, 0.2, 2.7), 1.15, "mascara", listras=3)
    return o


def trovao():
    o = Ovni("Trovao")
    o.fuselagem([(-4.6, 1.2, 1.0, 0.9, 0.8), (-2.4, 2.1, 1.5, 1.4, 0.65), (0.8, 2.1, 1.4, 1.6, 0.65), (1.9, 1.8, 1.1, 1.4, 0.75)])
    # Cinco luzes juntas no peito.
    o.farol((0, 1.9, 0.2), 1.0, fundo=1.0)
    for i in range(4):
        a = math.radians(200 + i * 46.7)
        o.farol((math.cos(a) * 1.65, 1.75, 0.2 + math.sin(a) * 1.45), 0.52, fundo=0.8)
    for l in LADOS:
        # Asa grossa em dois degraus, com aletas em cima.
        o.asa((l * 1.4, -0.2, 0.7), (l * 9.2, -2.6, 0.9), (4.8, 2.0), (1.1, 0.4), luz=True)
        o.haste("Metal", (l * 9.1, -2.0, 0.9), (l * 9.7, 0.8, 0.8), 0.36, 0.05, lados=8)
        for i in range(3):
            lugar = (l * (3.0 + i * 1.7), -1.3, 1.8 - i * 0.12)
            o.caixa("Escuro", (0.35, 1.5, 1.7 - i * 0.3), lugar, giro=(28, l * 14, 0), chanfro=0.08, afinar=(1, 0.45))
        # Casulo grande de mísseis embaixo de cada asa.
        o.haste("Escuro", (l * 4.6, -0.4, 0.4), (l * 5.0, 0, -1.4), 0.4, lados=8)
        o.cilindro("Escuro", 1.45, 3.6, (l * 5.2, 0.2, -2.4), (0, 1, 0), lados=24, chanfro=0.25)
        o.anel("Luz", 1.45, 0.11, (l * 5.2, -0.7, -2.4), (0, 1, 0), lados=28, tubo=5)
        o.anel("Metal", 1.38, 0.18, (l * 5.2, 2.0, -2.4), (0, 1, 0), lados=28, tubo=6)
        for i in range(7):
            a = 2 * math.pi * i / 6
            d = 0 if i == 6 else 0.85
            x, z = l * 5.2 + d * math.cos(a), -2.4 + d * math.sin(a)
            o.cilindro("Metal", 0.3, 0.7, (x, 2.2, z), (0, 1, 0), r2=0.06, lados=10)
            o.anel("Luz", 0.33, 0.05, (x, 2.03, z), (0, 1, 0), lados=12, tubo=4)
        o.motor((l * 0.95, -5.0, 0.1), 0.85, (0, -1, 0), petalas=14)
        o.haste("Metal", (l * 1.5, -1.6, 1.4), (l * 1.8, -2.0, 5.0), 0.13, 0.05, lados=6)
    for i in range(3):
        o.haste("Escuro", ((i - 1) * 0.9, 0.2, -1.4), ((i - 1) * 1.1, 0.4, -3.0 - (i == 1) * 0.8), 0.35, 0.05, lados=6)
    o.cabeca((0, 0.2, 2.9), 1.1, "olhos", mochila=True, listras=3)
    return o


def escorpiao():
    o = Ovni("Escorpiao")
    # Corpo em pé, com uma torre acesa pendurada.
    o.caixa("Escuro", (3.6, 2.8, 3.6), (0, 0, 0), chanfro=0.6, afinar=(1.15, 1.0))
    for i in range(3):
        o.caixa("Metal", (2.4 - i * 0.4, 0.3, 0.45), (0, 1.5, 0.9 - i * 0.75), giro=(-8, 0, 0), chanfro=0.1)
        o.caixa("Luz", (1.4 - i * 0.3, 0.14, 0.16), (0, 1.66, 0.55 - i * 0.75), chanfro=0.03)
    o.cilindro("Escuro", 0.9, 1.2, (0, 0, -2.3), lados=18)
    o.farol((0, 0.4, -3.4), 1.15, (0, 1, -0.35), fundo=1.2, garras=5)
    for l in LADOS:
        o.haste("Escuro", (l * 1.6, 0, 1.4), (l * 4.2, -0.4, 2.8), 0.75, 0.65)
        # Braço enorme de placas, em arco, com ferrão em cima e lâmina embaixo.
        arco = [(4.6, -0.6, 4.4), (5.7, -0.3, 2.6), (6.1, 0.1, 0.5), (5.9, 0.7, -1.6), (5.2, 1.5, -3.4)]
        for i in range(4):
            a, b = arco[i], arco[i + 1]
            meio = [(a[k] + b[k]) / 2 for k in range(3)]
            incl = math.degrees(math.atan2(b[0] - a[0], a[2] - b[2]))
            o.caixa("Escuro", (1.9 - i * 0.12, 2.1 - i * 0.12, 2.15), (l * meio[0], meio[1], meio[2]), giro=(0, l * -incl, 0), chanfro=0.3)
            o.caixa("Metal", (2.05 - i * 0.12, 0.5, 0.35), (l * a[0], a[1] + 0.85, a[2] - 0.15), giro=(0, l * -incl, 0), chanfro=0.08)
            o.torno("Escuro", [(0.5, -1.05), (1.0, -1.0), (1.05, 0), (1.0, 1.0), (0.5, 1.05)], (l * a[0], a[1], a[2]), (0, 1, 0), 16)
            o.cilindro("Luz", 0.26, 0.2, (l * meio[0], meio[1] + 1.08 - i * 0.06, meio[2]), (0, 1, 0), lados=12, chanfro=0)
        o.canhao((l * 6.9, 1.2, 0.6), 3.2, 0.22)
        o.haste("Escuro", (l * 4.6, -0.6, 5.0), (l * 3.2, 0.8, 6.3), 0.6, 0.4)
        o.haste("Metal", (l * 3.2, 0.8, 6.3), (l * 2.6, 3.4, 5.9), 0.4, 0.04)
        o.haste("Escuro", (l * 5.2, 1.5, -4.0), (l * 5.8, 2.8, -5.0), 0.6, 0.4)
        o.haste("Metal", (l * 5.8, 2.8, -5.0), (l * 5.0, 5.6, -4.6), 0.4, 0.04)
        o.haste("Metal", (l * 1.7, -0.8, -1.4), (l * 2.6, -0.8, -3.6), 0.4, 0.05, lados=6)
        o.farol((l * 1.0, -1.7, 0.4), 0.8, (0, -1, 0), fundo=1.2)
    o.cabeca((0, 0.2, 3.3), 1.1, "ciclope", listras=3)
    return o


def fortaleza():
    o = Ovni("Fortaleza")
    # Casco largo, em três andares.
    o.caixa("Escuro", (10.4, 6.6, 2.4), (0, -0.4, -0.8), chanfro=0.6, afinar=(0.88, 0.85))
    o.caixa("Escuro", (8.8, 5.0, 1.6), (0, -0.8, 1.1), chanfro=0.45, afinar=(0.85, 0.85))
    o.caixa("Escuro", (6.4, 4.6, 1.4), (0, -0.4, -2.6), chanfro=0.4)
    o.caixa("Metal", (9.2, 0.35, 0.4), (0, 2.75, -0.2), chanfro=0.08)
    for i in range(9):
        o.caixa("Luz", (0.42, 0.14, 0.24), ((i - 4) * 0.95, 2.92, -1.3), chanfro=0.03)
    o.farol((0, 2.7, -2.5), 1.15, fundo=1.2, garras=6)
    for l in LADOS:
        # Quatro canhões na frente, torres e mastros em cima.
        o.farol((l * 2.9, 2.5, 0.9), 0.9, fundo=1.8)
        o.farol((l * 4.6, 2.9, -2.6), 0.95, fundo=2.4)
        o.haste("Escuro", (l * 3.0, 0, -2.4), (l * 4.6, 1.8, -2.6), 0.5, lados=8)
        o.caixa("Escuro", (4.0, 3.6, 0.6), (l * 6.6, -1.2, -0.3), giro=(0, l * 14, l * -14), chanfro=0.18, afinar=(0.9, 0.6))
        o.caixa("Metal", (3.4, 0.25, 0.25), (l * 6.8, 0.6, -0.15), giro=(0, l * 14, l * -14), chanfro=0.05)
        for i in range(3):
            alto = 3.4 - i * 0.7
            o.caixa("Escuro", (0.8, 0.9, alto), (l * (1.9 + i * 0.95), -2.2, 1.6 + alto / 2), chanfro=0.15, afinar=(0.6, 0.6))
            o.caixa("Luz", (0.3, 0.12, 0.16), (l * (1.9 + i * 0.95), -1.76, 1.9 + alto * 0.4), chanfro=0.02)
        o.haste("Metal", (l * 1.9, -2.2, 4.8), (l * 2.0, -2.4, 7.2), 0.12, 0.04, lados=6)
        o.farol((l * 2.6, -3.7, -0.8), 1.1, (0, -1, 0), fundo=1.4)
    o.cabeca((0, 0.4, 3.6), 1.15, "mascara", listras=3)
    # Aro com raios atrás da cabeça.
    for r in (1.9, 2.6):
        o.anel("Metal", r, 0.1, (0, -1.4, 4.2), (0, 1, 0), lados=40, tubo=5)
    o.anel("Luz", 2.25, 0.07, (0, -1.35, 4.2), (0, 1, 0), lados=40, tubo=5)
    for i in range(16):
        a = 2 * math.pi * i / 16
        c, s = math.cos(a), math.sin(a)
        o.haste("Metal", (c * 1.9, -1.4, 4.2 + s * 1.9), (c * 2.6, -1.4, 4.2 + s * 2.6), 0.07, lados=5)
    return o


def colosso():
    o = Ovni("Colosso")
    # Disco com um motor pesado embaixo.
    o.cilindro("Escuro", 4.2, 1.0, (0, 0, 0.4), r2=3.7, lados=40, chanfro=0.25)
    o.anel("Metal", 4.1, 0.24, (0, 0, 0.5), lados=44, tubo=6)
    o.anel("Luz", 3.75, 0.1, (0, 0, 0.98), lados=44, tubo=5)
    o.cilindro("Escuro", 1.9, 2.8, (0, 0, -1.4), r2=2.6, lados=26, chanfro=0.2)
    for i in range(8):
        a = 2 * math.pi * i / 8
        c, s = math.cos(a), math.sin(a)
        o.haste("Metal", (c * 2.3, s * 2.3, -0.6), (c * 1.9, s * 1.9, -3.6), 0.24, 0.06, lados=6)
    o.farol((0, 0, -3.0), 1.2, (0, 0, -1), fundo=0.9)
    o.caixa("Escuro", (5.6, 1.8, 3.2), (0, -2.0, 2.4), chanfro=0.4, afinar=(0.95, 0.85))
    for l in LADOS:
        o.caixa("Escuro", (1.7, 1.9, 2.8), (l * 2.7, -1.9, 4.2), chanfro=0.3, afinar=(0.9, 0.9))
        o.caixa("Luz", (0.9, 0.14, 0.2), (l * 2.7, -0.92, 4.9), chanfro=0.03)
        # Ombreira pontuda e braço grosso.
        o.caixa("Escuro", (3.0, 2.8, 1.5), (l * 5.2, -0.4, 2.3), giro=(0, l * 14, 0), chanfro=0.4, afinar=(0.65, 0.7))
        o.haste("Metal", (l * 5.4, -0.4, 2.8), (l * 6.6, -0.6, 4.6), 0.4, 0.05, lados=6)
        o.haste("Escuro", (l * 3.4, -0.4, 1.0), (l * 5.4, -0.4, 1.6), 0.8)
        o.caixa("Escuro", (1.9, 1.9, 2.6), (l * 6.1, -0.3, 0.1), chanfro=0.3)
        o.caixa("Metal", (1.3, 0.3, 1.7), (l * 6.1, 0.75, 0.1), chanfro=0.1)
        o.cilindro("Metal", 0.75, 2.2, (l * 6.3, -0.2, -1.6), (1, 0, 0), lados=16)
        for i in range(2):
            o.caixa("Luz", (0.8, 0.12, 0.16), (l * 6.1, 0.94, 0.45 - i * 0.6), chanfro=0.02)
    # Braço direito: canhão gigante. Braço esquerdo: garra.
    o.caixa("Escuro", (2.6, 4.4, 2.6), (6.4, 1.4, -2.6), chanfro=0.5)
    for i in range(3):
        o.anel("Luz", 1.0, 0.12, (6.4, 3.8 + i * 0.7, -2.6), (0, 1, 0), lados=24, tubo=5)
    o.cilindro("Escuro", 0.95, 2.6, (6.4, 4.6, -2.6), (0, 1, 0), lados=22)
    o.farol((6.4, 5.9, -2.6), 1.25, fundo=1.0)
    o.haste("Escuro", (-6.3, -0.2, -1.6), (-6.3, 1.8, -2.6), 0.9, 0.8)
    pinca(o, (-6.3, 2.4, -2.7), 1.6)
    o.cabeca((0, 0.4, 3.1), 1.4, "olhos", listras=3)
    # Chifres do elmo.
    for l in LADOS:
        o.haste("Metal", (l * 1.6, 0.1, 4.0), (l * 2.4, 0.3, 5.0), 0.32, 0.2, lados=8)
        o.haste("Metal", (l * 2.4, 0.3, 5.0), (l * 2.1, 0.7, 6.4), 0.2, 0.03, lados=8)
    return o


TODOS = [centuriao, polvo, trovao, escorpiao, fortaleza, colosso]
