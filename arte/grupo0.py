# Os 11 OVNIs sem listra (M08). Desenho nosso, só inspirado no estilo que o PO escolheu.

import math

from realista import Nave as Ovni
from realistas0 import recruta

LADOS = (-1, 1)


def artilheiro():
    o = Ovni("Artilheiro")
    o.anel("Escuro", 5.0, 0.7, (0, 0, 0), lados=44, achatar=0.6)
    o.anel("Metal", 5.0, 0.2, (0, 0, 0.45), lados=44, tubo=5)
    o.cratera((0, 0, 0.4), 2.4, 2.4)
    for i in range(6):
        a = math.radians(30 + i * 60)
        o.haste("Metal", (math.cos(a) * 2, math.sin(a) * 2, -0.4), (math.cos(a) * 4.8, math.sin(a) * 4.8, 0), 0.24)
    for l in LADOS:
        o.perna([(l * 4.6, -1.2, 0.2), (l * 6.0, -1.0, 1.6), (l * 6.2, 0.2, 0.2)], 0.55, garra=False)
        # Metralhadora de seis canos.
        o.cilindro("Escuro", 1.0, 1.8, (l * 6.3, 0.4, -0.2), (0, 1, 0))
        o.anel("Metal", 0.95, 0.16, (l * 6.3, 1.3, -0.2), (0, 1, 0), lados=18, tubo=6)
        for i in range(6):
            a = 2 * math.pi * i / 6
            o.cilindro("Metal", 0.2, 3.2, (l * 6.3 + 0.58 * math.cos(a), 2.7, -0.2 + 0.58 * math.sin(a)), (0, 1, 0), lados=8)
        o.anel("Escuro", 0.72, 0.18, (l * 6.3, 3.6, -0.2), (0, 1, 0), lados=16, tubo=6)
        o.cilindro("Luz", 0.3, 0.2, (l * 6.3, 1.45, -0.2), (0, 1, 0), lados=10, chanfro=0)
        o.haste("Escuro", (l * 1.2, -2.4, 2.6), (l * 2.4, -1.8, 3.2), 0.4)
        o.farol((l * 2.6, -1.6, 3.2), 0.75, fundo=1.3)
        o.motor((l * 2.6, -4.9, -0.2), 0.8, (l * 0.3, -1, 0), petalas=12)
    o.caixa("Escuro", (3.6, 1.6, 4.4), (0, -2.6, 2.2), chanfro=0.45, afinar=(0.75, 0.85))
    o.cilindro("Luz", 0.8, 0.25, (0, -2.6, 4.45), lados=20, chanfro=0)
    o.anel("Metal", 0.95, 0.16, (0, -2.6, 4.45), lados=20, tubo=6)
    o.cabeca((0, 0.1, 1.8), 1.05, "fenda")
    return o


def aranha():
    o = Ovni("Aranha")
    o.caixa("Escuro", (4.6, 4.4, 3.0), (0, 0, 0), chanfro=0.7, afinar=(0.8, 0.8))
    o.farol((0, 2.3, 0), 1.6, fundo=1.2, garras=6)
    o.caixa("Metal", (3.4, 0.4, 0.5), (0, 2.1, 1.35), giro=(20, 0, 0))
    o.caixa("Escuro", (3.6, 0.8, 4.2), (0, -1.9, 2.9), chanfro=0.3, afinar=(0.85, 0.9))
    o.caixa("Metal", (2.5, 0.2, 2.6), (0, -1.45, 3.2), chanfro=0.2)
    o.caixa("Luz", (1.7, 0.15, 0.22), (0, -1.3, 4.0), chanfro=0.03)
    for l in LADOS:
        for f in LADOS:
            y = f * 1.7
            o.perna([(l * 2.0, y, 0), (l * 4.6, y * 2.0, 1.9), (l * 6.0, y * 2.5, -0.8), (l * 6.5, y * 2.8, -4.0)], 0.62)
            o.caixa("Escuro", (1.7, 1.1, 0.35), (l * 4.5, y * 1.95, 2.5), giro=(0, l * 12, 0))
        o.haste("Metal", (l * 1.3, -2, 4.8), (l * 1.7, -2.4, 6.6), 0.12, 0.05)
    o.cabeca((0, 0, 2.7), 0.9, "ciclope")
    return o


def estrela():
    o = Ovni("Estrela")
    o.esfera("Escuro", (2.2, 2.2, 1.7), (0, 0, 0), lados=24)
    o.anel("Metal", 2.25, 0.25, (0, 0, 0), lados=30)
    o.farol((0, 1.9, -0.1), 1.15, fundo=0.9)
    for i in range(12):
        a = math.radians(15 + i * 30)
        c, s = math.cos(a), math.sin(a)
        longe = 7.4 if abs(c) > 0.5 else 5.0
        o.haste("Escuro", (c * 1.8, s * 1.8, 0.1), (c * longe * 0.55, s * longe * 0.55, 0.9), 0.42, 0.3)
        o.haste("Escuro", (c * longe * 0.55, s * longe * 0.55, 0.9), (c * longe, s * longe, -0.3), 0.3, 0.04)
        o.esfera("Metal", (0.42, 0.42, 0.42), (c * longe * 0.55, s * longe * 0.55, 0.9), lados=10, aneis=6)
        if abs(c) > 0.5:
            o.caixa("Luz", (0.7, 0.16, 0.16), (c * longe * 0.42, s * longe * 0.42, 1.0), giro=(0, 0, math.degrees(a)), chanfro=0.03)
    o.cilindro("Luz", 0.7, 0.4, (0, 0, -1.65), chanfro=0)
    o.cabeca((0, 0, 2.3), 0.9, "olhos")
    return o


def vigia():
    o = Ovni("Vigia")
    o.cilindro("Escuro", 5.6, 0.9, (0, 0, 0), lados=44, chanfro=0.25)
    o.cilindro("Escuro", 4.6, 0.6, (0, 0, 0.7), r2=3.6, lados=44)
    o.anel("Metal", 5.55, 0.2, (0, 0, 0), lados=44, tubo=6)
    o.anel("Metal", 4.0, 0.12, (0, 0, 0.95), lados=40, tubo=5)
    o.parafusos((0, 0, 0.5), 5.05, 16)
    o.cilindro("Escuro", 2.6, 1.4, (0, 0, -1.1), r2=1.6, lados=28)
    o.cilindro("Escuro", 1.5, 2.2, (0, 0, -2.6), lados=24, chanfro=0.3)
    o.anel("Metal", 1.5, 0.14, (0, 0, -2.1), lados=24, tubo=6)
    o.cilindro("Luz", 0.9, 0.2, (0, 0, -3.72), lados=20, chanfro=0)
    for l in LADOS:
        o.haste("Escuro", (l * 2.2, -0.6, 0.9), (l * 3.4, -0.4, 2.8), 0.6, 0.5)
        o.farol((l * 3.5, 0, 3.2), 1.25, fundo=2.0)
        o.perna([(l * 5.0, 1.2, -0.2), (l * 6.6, 2.4, -0.6), (l * 6.2, 4.4, -0.9)], 0.42)
        o.caixa("Luz", (0.9, 0.15, 0.2), (l * 2.6, 4.98, 0), giro=(0, 0, l * -27), chanfro=0.03)
    o.cabeca((0, 0.2, 2.5), 1.25, "mascara")
    return o


def canhao():
    o = Ovni("Canhao")
    # Nave-canhão: casco baixo no meio e um canhão gigante de cada lado.
    o.fuselagem([(-5.2, 1.6, 0.9, 0.8, 0.8), (-3.0, 2.5, 1.3, 1.3, 0.7), (0.5, 2.6, 1.3, 1.4, 0.7), (3.0, 1.8, 0.8, 1.1, 0.8), (4.6, 0.9, 0.3, 0.6, 0.9)])
    o.farol((0, 4.6, -0.2), 0.62, fundo=0.8)
    for l in LADOS:
        o.asa((l * 1.8, -0.6, 0.3), (l * 5.0, -0.2, -0.5), (4.4, 3.4), (1.0, 0.8))
        o.fuselagem([(-4.6, 0.9, 0.9, 0.9, 0.9), (-3.4, 1.45, 1.4, 1.3, 0.8), (0.4, 1.5, 1.4, 1.3, 0.8), (1.8, 1.1, 1.0, 1.0, 0.9)], (l * 5.4, 0, -0.7), alvo=1.6)
        for i in range(4):
            o.anel("Luz", 0.92, 0.1, (l * 5.4, 2.3 + i * 0.62, -0.7), (0, 1, 0), lados=24)
            o.anel("Metal", 1.0, 0.16, (l * 5.4, 2.0 + i * 0.62, -0.7), (0, 1, 0), lados=24, tubo=6)
        o.cilindro("Escuro", 0.86, 4.0, (l * 5.4, 3.4, -0.7), (0, 1, 0), lados=22)
        o.farol((l * 5.4, 5.6, -0.7), 1.2, fundo=1.2)
        o.motor((l * 5.4, -5.0, -0.7), 1.0, (0, -1, 0), petalas=12)
        o.motor((l * 1.0, -5.4, 0), 0.7, (0, -1, 0), petalas=10)
        o.asa((l * 5.4, -2.8, 0.6), (l * 7.0, -4.6, 3.8), (2.6, 1.2), (0.4, 0.16), luz=True)
        o.cano("Escuro", [(l * 2.0, 0.6, 1.0), (l * 3.2, 1.0, 1.5), (l * 4.4, 0.8, 0.8)], 0.17)
        o.cano("Metal", [(l * 2.0, -0.2, 1.1), (l * 3.2, 0.2, 1.7), (l * 4.5, 0.0, 0.8)], 0.12)
    o.cabeca((0, 0.0, 2.75), 1.1, "fenda")
    return o


def foguete():
    o = Ovni("Foguete")
    # Avião de ataque com caixas de foguetes debaixo das asas.
    o.fuselagem([(-5.6, 1.5, 0.8, 0.7, 0.8), (-3.4, 2.1, 1.1, 1.0, 0.7), (0.6, 2.0, 1.1, 1.2, 0.7), (4.0, 1.3, 0.7, 0.9, 0.8), (6.8, 0.45, 0.2, 0.4, 0.9)])
    for l in LADOS:
        o.asa((l * 1.5, -0.6, 0.2), (l * 8.4, -2.8, 0.7), (4.6, 1.9), (0.9, 0.3), luz=True)
        o.asa((l * 8.3, -2.8, 0.7), (l * 9.2, -4.0, 2.6), (1.8, 0.8), (0.28, 0.12))
        # Lança-foguetes: seis tubos de cada lado.
        o.haste("Escuro", (l * 4.8, -0.8, 0.3), (l * 4.8, -0.6, -0.8), 0.33)
        o.caixa("Escuro", (2.6, 4.0, 1.7), (l * 4.8, -0.4, -1.4), chanfro=0.25)
        for i in range(3):
            for j in range(2):
                x, z = l * (4.05 + i * 0.75), -1.78 + j * 0.74
                o.torno("Metal", [(0.34, -0.2), (0.34, 0.12), (0.27, 0.12), (0.26, -0.1)], (x, 1.62, z), (0, 1, 0), 12)
                o.torno("Escuro", [(0.2, -0.3), (0.2, 0.15), (0.12, 0.4), (0, 0.55)], (x, 1.62, z), (0, 1, 0), 10)
                o.anel("Luz", 0.21, 0.035, (x, 1.8, z), (0, 1, 0), lados=12)
        o.caixa("Escuro", (1.3, 2.6, 1.3), (l * 2.2, 0.6, -0.5), chanfro=0.25, afinar=(0.8, 0.9))
        o.farol((l * 2.2, 2.0, -0.55), 0.5, fundo=0.7)
        o.motor((l * 1.15, -6.0, 0.1), 0.95, (0, -1, 0), fundo=1.8, petalas=14)
        o.asa((l * 1.3, -4.4, 0.8), (l * 2.6, -5.6, 3.4), (2.6, 1.2), (0.34, 0.14))
        o.canhao((l * 0.95, 3.6, -0.75), 3.0, 0.16)
    o.cabeca((0, 0.6, 2.45), 0.98, "ciclope")
    return o


def caranguejo():
    o = Ovni("Caranguejo")
    o.esfera("Escuro", (3.2, 2.7, 2.2), (0, 0, 0), lados=26, aneis=14)
    o.cilindro("Escuro", 1.7, 0.7, (0, 2.4, 0), (0, 1, 0), lados=28)
    o.anel("Metal", 1.5, 0.16, (0, 2.78, 0), (0, 1, 0), lados=28, tubo=6)
    o.anel("Luz", 0.95, 0.13, (0, 2.8, 0), (0, 1, 0), lados=24, tubo=5)
    o.cilindro("Metal", 0.5, 0.4, (0, 2.8, 0), (0, 1, 0), lados=16)
    o.parafusos((0, 2.78, 0), 1.23, 8, (0, 1, 0), 0.09)
    for l in LADOS:
        o.haste("Escuro", (l * 2.2, 0.4, 1.2), (l * 3.8, 0.8, 2.0), 0.4)
        o.farol((l * 4.1, 1.1, 2.1), 0.85, fundo=1.2, garras=5)
        # Pinças na frente e duas pernas de cada lado.
        o.perna([(l * 2.6, 0.8, -0.2), (l * 5.2, 1.4, 0.6), (l * 5.6, 3.6, -0.6)], 0.7, garra=False)
        o.caixa("Escuro", (0.6, 2.2, 0.8), (l * 6.0, 4.6, -0.6), giro=(0, 0, l * 14), afinar=(0.6, 0.8))
        o.caixa("Escuro", (0.5, 2.0, 0.7), (l * 5.0, 4.5, -0.6), giro=(0, 0, l * -12), afinar=(0.6, 0.8))
        o.perna([(l * 2.6, -0.4, -0.4), (l * 5.4, -1.2, 1.2), (l * 6.6, -1.8, -3.4)], 0.55)
        o.perna([(l * 2.0, -1.6, -0.4), (l * 4.4, -3.6, 1.2), (l * 5.2, -4.8, -3.4)], 0.55)
    o.cabeca((0, 0.2, 2.9), 1.0, "olhos")
    return o


def cargueiro():
    o = Ovni("Cargueiro")
    # Nave de carga pesada: casco alto, contêineres presos dos lados e quatro turbinas.
    o.fuselagem([(-5.6, 2.4, 1.6, 1.4, 0.6), (-3.8, 3.0, 2.2, 2.0, 0.55), (2.0, 3.0, 2.0, 2.2, 0.55), (4.4, 2.2, 0.9, 1.8, 0.65), (5.6, 1.4, 0.2, 1.1, 0.8)], alvo=1.8)
    o.farol((0, 5.9, -0.6), 0.95, fundo=1.0)
    for i in range(7):
        o.caixa("Luz", (0.34, 0.16, 0.2), ((i - 3) * 0.55, 3.7, 1.5 - abs(i - 3) * 0.05), giro=(-40, 0, 0), chanfro=0.03)
    for l in LADOS:
        for y in (-2.6, 1.0):
            o.caixa("Escuro", (2.6, 3.2, 2.6), (l * 4.9, y, 0.1), chanfro=0.2)
            for d in (-1.1, 1.1):
                o.caixa("Metal", (2.8, 0.26, 2.8), (l * 4.9, y + d, 0.1), chanfro=0.08)
            o.caixa("Luz", (0.12, 1.2, 0.14), (l * 6.28, y, 0.7), chanfro=0.02)
            o.haste("Escuro", (l * 2.6, y, 0.4), (l * 3.9, y, 0.4), 0.45)
            o.motor((l * 4.9, y, -2.3), 1.05, (0, 0, -1), fundo=1.2, petalas=12)
        o.motor((l * 1.4, -6.2, 0.1), 1.25, (0, -1, 0), fundo=2.0, petalas=14)
        o.canhao((l * 4.9, 2.9, 0.4), 3.2, 0.26)
        o.cano("Escuro", [(l * 1.6, -3.6, 2.0), (l * 2.8, -3.0, 2.5), (l * 4.4, -2.6, 1.4)], 0.2)
        o.cano("Metal", [(l * 1.6, 0.6, 1.9), (l * 2.8, 0.8, 2.3), (l * 4.4, 0.9, 1.4)], 0.14)
        o.haste("Metal", (l * 2.0, -4.2, 2.0), (l * 2.4, -4.8, 5.4), 0.11, 0.03, lados=6)
    # Ponte de comando atrás do piloto.
    o.caixa("Escuro", (3.6, 2.2, 2.4), (0, -3.0, 3.1), chanfro=0.4, afinar=(0.7, 0.75))
    o.caixa("Luz", (1.9, 0.14, 0.2), (0, -2.0, 3.6), giro=(-12, 0, 0), chanfro=0.03)
    o.cabeca((0, 0.4, 3.75), 1.1, "olhos")
    return o


def lamina():
    o = Ovni("Lamina")
    # Interceptador fino com quatro lâminas em X.
    o.fuselagem([(-4.6, 1.0, 1.0, 1.0, 0.9), (-2.8, 1.8, 1.4, 1.4, 0.75), (0.8, 1.7, 1.3, 1.3, 0.75), (4.0, 0.9, 0.6, 0.7, 0.9), (6.6, 0.25, 0.15, 0.2, 1)])
    for l in LADOS:
        for c in LADOS:
            o.asa((l * 1.2, -0.6, c * 0.6), (l * 7.4, -3.6, c * 4.4), (3.6, 1.0), (0.6, 0.16), luz=True)
            o.haste("Metal", (l * 7.4, -3.2, c * 4.4), (l * 7.9, 0.6, c * 4.7), 0.2, 0.03, lados=5)
            o.farol((l * 3.4, 0.4, c * 1.95), 0.5, fundo=1.6)
            o.motor((l * 3.4, -3.0, c * 1.95), 0.55, (0, -1, 0), fundo=1.4, petalas=10)
        o.canhao((l * 1.55, 2.0, -0.5), 4.2, 0.2)
        o.cano("Escuro", [(l * 0.8, -2.2, 1.3), (l * 1.6, -1.2, 1.5), (l * 1.7, 0.6, 0.9)], 0.13)
    o.motor((0, -5.0, 0), 1.05, (0, -1, 0), fundo=1.6, petalas=16)
    o.cabeca((0, 0.0, 2.75), 1.0, "fenda")
    return o


def furia():
    o = Ovni("Furia")
    o.fuselagem([(-5.6, 0.7, 0.6, 0.5, 1), (-3.0, 1.9, 1.3, 0.9, 0.85), (0.4, 2.2, 1.2, 1.0, 0.85), (2.4, 1.3, 0.8, 0.8, 0.95), (3.4, 1.5, 0.9, 0.9, 0.9), (4.9, 0.9, 0.45, 0.6, 0.95)])
    # Muitos olhos pequenos, como um inseto.
    for x, z, r in ((0, 0.25, 0.42), (-0.75, 0.05, 0.28), (0.75, 0.05, 0.28), (-0.4, -0.45, 0.2), (0.4, -0.45, 0.2)):
        o.cilindro("Escuro", r + 0.1, 0.4, (x, 4.95, z - 0.1), (0, 1, 0), lados=14)
        o.cilindro("Luz", r, 0.12, (x, 5.18, z - 0.1), (0, 1, 0), lados=14, chanfro=0)
    for i in range(4):
        o.caixa("Metal", (2.7 - i * 0.3, 0.5, 0.35), (0, 1.5 - i * 1.3, 1.1), giro=(-20, 0, 0), chanfro=0.1)
        o.haste("Escuro", (0, 1.2 - i * 1.3, 1.1), (0, 0.5 - i * 1.3, 2.6 - i * 0.25), 0.3, 0.05, lados=6)
    for l in LADOS:
        o.haste("Metal", (l * 0.7, 4.4, -0.7), (l * 0.35, 5.9, -1.2), 0.24, 0.05, lados=8)
        o.asa((l * 1.4, 0.2, 0.8), (l * 7.8, -2.6, 2.8), (2.8, 1.0), (0.34, 0.12), luz=True)
        o.asa((l * 1.4, -1.8, 0.8), (l * 6.2, -5.4, 2.0), (2.4, 0.9), (0.3, 0.12), luz=True)
        o.perna([(l * 1.8, 1.8, -0.4), (l * 4.0, 3.4, 0), (l * 3.6, 5.6, -1.0)], 0.5)
        o.perna([(l * 1.8, -0.4, -0.6), (l * 4.4, -0.2, -1.6), (l * 5.0, 1.4, -3.0)], 0.45)
        o.farol((l * 1.4, -3.6, 0.1), 0.9, (0, -1, 0), fundo=1.4)
    return o


TODOS = [recruta, artilheiro, aranha, estrela, vigia, canhao, foguete, caranguejo, cargueiro, lamina, furia]
