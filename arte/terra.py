# As 6 naves da União da Terra (M20). Desenho nosso.
# Máquinas humanas: cabine de vidro aceso, asas retas, hélices e canhões. Nada de capacete alienígena.

import math

from mathutils import Vector

from detalhados0 import cinto, faca, missil, pistao, torre
from detalhados1 import casulo
from realista import Nave as Ovni

LADOS = (-1, 1)


# ---- peças ----


def cabine(o, pos, raios, arcos=3):
    """Cabine de vidro aceso com armação de metal. pos é o meio da base; raios = (largura, comprimento, altura)."""
    p, (rx, ry, rz) = Vector(pos), raios
    o.esfera("Luz", raios, p, lados=24, aneis=14, cortar=-0.15)

    def q(a, b):
        # a: de trás (0) para a frente (180). b: de um lado (0) ao outro (180).
        y, r = -math.cos(math.radians(a)), math.sin(math.radians(a))
        return p + Vector((rx * r * math.cos(math.radians(b)), ry * y, rz * r * math.sin(math.radians(b)))) * 1.02

    for i in range(arcos):
        a = 180 * (i + 1) / (arcos + 1)
        o.cano("Metal", [q(a, b) for b in range(0, 181, 30)], 0.09, lados=6, passos=2)
    o.cano("Metal", [q(a, 90) for a in range(15, 166, 30)], 0.08, lados=6, passos=3)
    borda = [p + Vector((rx * 1.05 * math.cos(math.radians(a)), ry * 1.04 * math.sin(math.radians(a)), -0.02)) for a in range(0, 361, 30)]
    o.cano("Escuro", borda, 0.17, lados=8, passos=2)


def entrada(o, pos, tam):
    """Entrada de ar quadrada, com grade."""
    x, y, z = pos
    larg, comp, alto = tam
    o.caixa("Escuro", tam, pos, chanfro=0.18, afinar=(0.9, 0.96))
    o.caixa("Metal", (larg * 0.86, 0.14, alto * 0.8), (x, y + comp / 2, z), chanfro=0.04)
    for i in range(4):
        o.caixa("Escuro", (larg * 0.74, 0.12, alto * 0.09), (x, y + comp / 2 + 0.08, z + (i - 1.5) * alto * 0.18), chanfro=0.02)


def helice(o, pos, r, pas=5, giro=0.0):
    """Hélice dentro de um aro de blindagem, virada para cima."""
    x, y, z = pos
    o.torno("Escuro", [(r * 0.93, -0.55), (r * 1.08, -0.5), (r * 1.14, 0), (r * 1.08, 0.45), (r * 0.98, 0.55), (r * 0.93, 0.4), (r * 0.93, -0.55)], pos, lados=36)
    o.anel("Metal", r * 1.12, 0.09, (x, y, z + 0.1), lados=36, tubo=5)
    o.anel("Luz", r * 0.99, 0.09, (x, y, z + 0.56), lados=36, tubo=5)
    o.torno("Metal", [(0, -0.6), (0.4, -0.55), (0.5, 0.1), (0.36, 0.5), (0, 0.75)], pos, lados=16)
    for i in range(pas):
        a = giro + 2 * math.pi * i / pas
        c, s = math.cos(a), math.sin(a)
        faca(o, (x + c * 0.35, y + s * 0.35, z + 0.15), (c, s, 0), (-s, c, 0.45), r * 0.55, 0.75, "Metal", 0.12, 0.3)
        faca(o, (x + c * r * 0.45, y + s * r * 0.45, z + 0.15), (c, s, 0), (-s, c, 0.3), r * 0.46, 0.6, "Escuro", 0.1, 0.3)
    for i in range(3):
        a = giro + 0.5 + 2 * math.pi * i / 3
        o.haste("Escuro", (x, y, z - 0.4), (x + math.cos(a) * r, y + math.sin(a) * r, z - 0.4), 0.13, lados=6)


def antena(o, p, alto):
    x, y, z = p
    o.haste("Metal", p, (x, y, z + alto), 0.08, 0.03, lados=6)
    o.esfera("Luz", (0.13, 0.13, 0.13), (x, y, z + alto), lados=8, aneis=6)


def pouso(o, x, y, z, s=1.0):
    """Pata de pouso recolhida, com amortecedor."""
    pistao(o, (x, y, z), (x * 1.08, y + 0.3, z - 1.3 * s), 0.2 * s)
    o.caixa("Metal", (0.8 * s, 1.3 * s, 0.25 * s), (x * 1.08, y + 0.35, z - 1.4 * s), chanfro=0.08)


# ---- as 6 naves ----


def guardiao():
    """Caça de duas turbinas."""
    o = Ovni("Guardiao")
    o.fuselagem([(-5.6, 1.6, 0.6, 0.6, 0.7), (-3.0, 2.0, 1.0, 0.9, 0.6), (0.8, 1.6, 1.15, 1.0, 0.7), (4.6, 0.95, 0.7, 0.7, 0.85), (8.4, 0.14, 0.1, 0.12, 1)])
    cabine(o, (0, 2.9, 0.75), (0.8, 2.3, 1.05))
    o.haste("Metal", (0, 8.2, 0), (0, 9.7, 0), 0.1, 0.02, lados=8)
    # Espinha atrás da cabine.
    o.caixa("Escuro", (0.9, 4.6, 0.8), (0, -1.6, 1.15), chanfro=0.2, afinar=(0.5, 0.9))
    for i in range(4):
        o.caixa("Metal", (0.5, 0.5, 0.14), (0, 0.2 - i * 0.9, 1.6), chanfro=0.04)
    for l in LADOS:
        o.asa((l * 1.4, -1.0, 0.1), (l * 8.7, -3.6, 0.1), (5.6, 1.7), (0.7, 0.18), luz=True)
        o.asa((l * 1.5, -5.4, 0.0), (l * 4.9, -7.3, 0.0), (2.6, 1.1), (0.32, 0.12))
        o.asa((l * 1.3, -4.4, 0.7), (l * 2.7, -6.2, 4.3), (3.2, 1.3), (0.36, 0.12))
        o.caixa("Luz", (0.12, 0.9, 0.2), (l * 2.72, -6.2, 4.1), chanfro=0.03)
        entrada(o, (l * 1.75, 0.7, -0.25), (1.2, 4.2, 1.3))
        o.motor((l * 1.0, -6.2, 0), 0.95, (0, -1, 0), fundo=1.9, petalas=16)
        # Trilhos e mísseis.
        missil(o, (l * 8.8, -3.2, 0.1), (0, 1, 0), 4.6, 0.24)
        for x, y in ((3.6, -1.4), (5.7, -2.2)):
            o.caixa("Escuro", (0.3, 1.8, 0.6), (l * x, y, -0.45), chanfro=0.08)
            missil(o, (l * x, y + 0.2, -1.05), (0, 1, 0), 4.2, 0.36)
        o.canhao((l * 1.0, 3.2, -0.45), 2.6, 0.12)
        o.cano("Escuro", [(l * 0.5, 0.2, 1.35), (l * 1.2, -1.0, 1.25), (l * 1.1, -3.4, 1.0)], 0.12)
        o.asa((l * 0.9, 3.6, 0.0), (l * 2.7, 2.7, 0.1), (1.6, 0.7), (0.22, 0.1))
    antena(o, (0, -3.6, 1.4), 0.9)
    return o


def relampago():
    """Interceptador fino, com asas em zigue-zague e uma turbina enorme."""
    o = Ovni("Relampago")
    o.fuselagem([(-4.6, 1.5, 1.2, 1.1, 0.9), (-2.0, 1.45, 1.15, 1.0, 0.85), (2.0, 0.95, 0.75, 0.7, 0.85), (5.8, 0.5, 0.4, 0.4, 0.95), (9.0, 0.08, 0.06, 0.06, 1)])
    cabine(o, (0, 2.6, 0.55), (0.62, 2.1, 0.85))
    o.motor((0, -5.4, 0.05), 1.5, (0, -1, 0), fundo=2.4, petalas=20)
    o.asa((0, -2.8, 1.0), (0, -5.6, 4.4), (3.6, 1.3), (0.4, 0.12))
    o.caixa("Luz", (0.2, 1.0, 0.2), (0, -5.55, 4.45), chanfro=0.04)
    for l in LADOS:
        # A asa vai para a frente e depois volta: um raio.
        o.asa((l * 1.1, -2.6, 0.1), (l * 4.0, 0.2, 0.35), (3.8, 2.3), (0.6, 0.36), luz=True)
        o.asa((l * 3.9, 0.2, 0.35), (l * 7.7, -4.6, -0.2), (2.6, 0.8), (0.36, 0.1), luz=True)
        faca(o, (l * 4.0, 1.2, 0.35), (l * 0.12, 1, 0), (1, 0, 0), 2.4, 0.7, "Metal", 0.24, 0)
        o.asa((l * 0.7, 4.6, 0.05), (l * 2.4, 3.3, 0.1), (1.3, 0.5), (0.2, 0.08))
        o.asa((l * 0.9, -4.2, -0.6), (l * 2.6, -6.2, -2.6), (2.4, 0.9), (0.3, 0.1))
        entrada(o, (l * 1.35, -0.2, -0.1), (0.8, 3.4, 1.1))
        o.farol((l * 2.6, -4.2, 0.1), 0.62, (0, -1, 0), fundo=1.6)
        o.haste("Escuro", (l * 2.6, -3.6, 0.1), (l * 2.6, -0.6, 0.1), 0.55, 0.12, lados=14)
        o.canhao((l * 4.0, -0.2, -0.35), 3.4, 0.13)
        missil(o, (l * 5.6, -2.0, -0.45), (0, 1, 0), 3.2, 0.24)
        for i in range(3):
            o.caixa("Metal", (0.1, 0.5, 0.35), (l * (1.42 - i * 0.03), -2.4 - i * 0.75, 0.75), giro=(20, 0, 0), chanfro=0.03)
        o.cano("Metal", [(l * 0.7, 0.6, 0.75), (l * 1.0, -1.2, 1.05), (l * 0.9, -3.4, 1.1)], 0.1)
    return o


def gaviao():
    """Helicóptero de guerra com duas hélices blindadas."""
    o = Ovni("Gaviao")
    o.fuselagem([(-8.6, 0.2, 0.25, 0.2, 1), (-4.6, 0.6, 0.6, 0.45, 0.8), (-1.6, 1.6, 1.3, 1.3, 0.65), (2.4, 1.6, 1.0, 1.4, 0.65), (5.0, 0.9, 0.2, 0.9, 0.8), (6.0, 0.4, 0.05, 0.45, 0.9)])
    cabine(o, (0, 3.0, 0.55), (1.15, 2.2, 1.3), 4)
    # Costas: motores e escapes.
    o.caixa("Escuro", (2.4, 3.6, 1.2), (0, -1.2, 1.7), chanfro=0.3, afinar=(0.7, 0.85))
    for l in LADOS:
        o.farol((l * 0.75, -3.1, 1.75), 0.5, (l * 0.3, -1, 0.1), fundo=1.0)
        o.asa((l * 1.3, -0.6, 0.6), (l * 4.0, -0.6, 0.9), (2.6, 1.8), (0.6, 0.4))
        helice(o, (l * 6.4, -0.6, 0.9), 2.95, 5, 0.3 * l)
        o.farol((l * 6.4, -0.6, -0.1), 0.6, (0, 0, -1), fundo=0.9)
        # Asinha com armas.
        o.asa((l * 1.3, 0.6, -0.5), (l * 3.6, 0.4, -1.0), (1.7, 1.1), (0.35, 0.22))
        casulo(o, (l * 2.7, 0.7, -1.9), 0.85)
        missil(o, (l * 3.9, 0.5, -1.25), (0, 1, 0), 3.4, 0.3)
        o.asa((l * 0.2, -7.4, 0.2), (l * 2.4, -8.2, 0.4), (1.6, 0.8), (0.24, 0.1))
        o.cano("Escuro", [(l * 0.9, 0.4, 1.4), (l * 2.2, 0.1, 1.5), (l * 3.8, -0.5, 1.0)], 0.14)
        o.haste("Metal", (l * 1.0, 1.8, -1.2), (l * 1.6, 1.9, -2.6), 0.14, lados=8)
        o.haste("Metal", (l * 1.0, -1.6, -1.1), (l * 1.6, -1.7, -2.6), 0.14, lados=8)
        o.cano("Metal", [(l * 1.6, 3.6, -2.2), (l * 1.6, 2.6, -2.65), (l * 1.6, -2.4, -2.65)], 0.17)
    # Cauda com hélice de lado.
    o.asa((0, -7.6, 0.2), (0, -8.7, 2.8), (2.0, 0.9), (0.3, 0.12))
    o.anel("Escuro", 0.95, 0.2, (0, -8.0, 0.35), (1, 0, 0), lados=24)
    for i in range(4):
        a = math.pi / 4 + math.pi / 2 * i
        o.haste("Metal", (0, -8.0, 0.35), (0, -8.0 + math.cos(a) * 0.9, 0.35 + math.sin(a) * 0.9), 0.12, 0.2, lados=6)
    # Metralhadora giratória no queixo.
    o.esfera("Escuro", (0.75, 0.75, 0.7), (0, 4.2, -1.1), lados=18)
    for i in range(6):
        a = math.pi / 3 * i
        c, s = math.cos(a) * 0.24, math.sin(a) * 0.24
        o.haste("Metal", (c, 4.6, -1.25 + s), (c, 7.0, -1.35 + s), 0.09, lados=6)
    for y in (5.5, 6.7):
        o.anel("Escuro", 0.32, 0.09, (0, y, -1.3), (0, 1, 0), lados=16, tubo=6)
    cinto(o, [(0.4, 4.0, -1.5), (1.0, 3.2, -2.0), (1.2, 2.2, -1.6)], 9, 0.24)
    antena(o, (0, -2.6, 2.2), 1.3)
    return o


def muralha():
    """Tanque voador: quatro turbinas nos cantos e um canhão gigante."""
    o = Ovni("Muralha")
    o.caixa("Escuro", (6.6, 9.4, 2.0), (0, -0.4, -0.7), chanfro=0.5, afinar=(0.82, 0.86))
    o.caixa("Escuro", (5.4, 2.4, 1.5), (0, 4.6, -0.9), giro=(-24, 0, 0), chanfro=0.35, afinar=(0.9, 0.8))
    for i in range(4):
        o.caixa("Metal", (0.9, 0.3, 0.6), ((i - 1.5) * 1.25, 5.55, -0.65), giro=(-24, 0, 0), chanfro=0.1)
    # Torre com o canhão.
    o.cilindro("Metal", 2.35, 0.4, (0, -0.8, 0.45), lados=30, chanfro=0.08)
    o.caixa("Escuro", (4.6, 5.0, 1.9), (0, -1.1, 1.5), chanfro=0.5, afinar=(0.72, 0.72))
    o.caixa("Escuro", (2.2, 1.4, 1.5), (0, 1.5, 1.45), chanfro=0.3)
    o.canhao((0, 2.4, 1.45), 7.0, 0.42)
    cabine(o, (-0.95, -0.7, 2.35), (0.75, 0.95, 0.65), 2)
    torre(o, (1.0, -1.4, 2.5), 0.85)
    antena(o, (1.5, -2.9, 2.2), 2.0)
    antena(o, (-1.5, -2.9, 2.2), 1.4)
    casulo(o, (2.9, -1.4, 1.75), 0.8)
    casulo(o, (-2.9, -1.4, 1.75), 0.8)
    for l in LADOS:
        for y in (3.0, -3.8):
            # Turbinas viradas para baixo.
            o.haste("Escuro", (l * 2.6, y, -0.6), (l * 5.0, y, -0.5), 0.75, lados=14)
            o.torno("Escuro", [(1.3, -0.9), (1.75, -0.8), (1.9, 0), (1.75, 0.9), (1.4, 1.05), (1.25, 0.8), (1.25, -0.4)], (l * 5.8, y, -0.5), lados=30)
            o.motor((l * 5.8, y, -1.3), 1.45, (0, 0, -1), fundo=1.3, petalas=16)
            o.anel("Luz", 1.35, 0.09, (l * 5.8, y, 0.55), lados=28, tubo=5)
            for i in range(6):
                a = math.pi / 3 * i
                faca(o, (l * 5.8, y, 0.35), (math.cos(a), math.sin(a), 0), (-math.sin(a), math.cos(a), 0.5), 1.3, 0.6, "Metal", 0.1, 0.2)
        # Saia blindada entre as turbinas.
        for i in range(3):
            o.caixa("Escuro", (0.4, 1.35, 1.9), (l * 3.65, 0.95 - i * 1.4, -1.0), giro=(0, l * -8, 0), chanfro=0.12)
            o.caixa("Metal", (0.12, 0.8, 0.25), (l * 3.95, 0.95 - i * 1.4, -0.7), chanfro=0.04)
        o.caixa("Luz", (0.7, 0.14, 0.28), (l * 2.0, 5.35, -0.15), giro=(-24, 0, 0), chanfro=0.04)
        o.caixa("Luz", (0.5, 0.14, 0.9), (l * 2.2, -5.05, -0.4), chanfro=0.04)
        pistao(o, (l * 0.75, 0.9, 2.2), (l * 0.4, 4.0, 1.75), 0.18)
        o.cano("Escuro", [(l * 1.6, -3.4, 1.3), (l * 2.4, -4.2, 0.7), (l * 2.6, -4.4, -0.2)], 0.2)
    o.caixa("Escuro", (3.4, 1.0, 1.3), (0, -5.0, -0.2), chanfro=0.2)
    for i in range(5):
        o.caixa("Metal", (2.8, 0.14, 0.12), (0, -5.55, -0.65 + i * 0.22), chanfro=0.02)
    return o


def sentinela():
    """Robô gigante com piloto no peito, escudo, canhão e mochila com asas."""
    o = Ovni("Sentinela")
    o.caixa("Escuro", (4.6, 3.0, 2.8), (0, 0, 1.4), chanfro=0.55, afinar=(1.1, 0.9))
    o.caixa("Escuro", (2.8, 2.2, 1.6), (0, 0, -0.6), chanfro=0.35, afinar=(1.2, 1.05))
    o.caixa("Metal", (3.0, 2.2, 0.9), (0, 0, -1.7), chanfro=0.25)
    cabine(o, (0, 1.3, 1.5), (1.05, 0.75, 1.15), 2)
    for l in LADOS:
        o.caixa("Metal", (1.0, 0.5, 1.9), (l * 1.65, 1.45, 1.5), giro=(-6, 0, l * -14), chanfro=0.14)
        o.caixa("Luz", (0.6, 0.12, 0.16), (l * 1.65, 1.78, 2.0), giro=(-6, 0, l * -14), chanfro=0.03)
    # Cabeça pequena de robô, com uma viseira em V e duas antenas.
    o.cilindro("Metal", 0.5, 0.7, (0, 0, 3.0), lados=14)
    o.caixa("Escuro", (1.5, 1.6, 1.2), (0, 0.05, 3.8), chanfro=0.28, afinar=(0.75, 0.8))
    o.caixa("Metal", (0.9, 0.5, 0.55), (0, 0.75, 3.4), chanfro=0.12)
    for l in LADOS:
        o.caixa("Luz", (0.68, 0.14, 0.2), (l * 0.33, 0.84, 3.9), giro=(0, l * -14, l * -10), chanfro=0.03)
        faca(o, (l * 0.7, 0.1, 4.0), (l * 0.4, -0.3, 1), (0, 1, 0), 1.7, 0.4, "Metal", 0.14, 0)
        # Ombros e braços.
        o.caixa("Escuro", (2.2, 2.6, 1.9), (l * 3.7, 0, 2.4), giro=(0, l * 12, 0), chanfro=0.45, afinar=(0.75, 0.8))
        o.caixa("Luz", (0.14, 1.3, 0.18), (l * 4.78, 0, 2.2), giro=(0, l * 12, 0), chanfro=0.03)
        o.haste("Escuro", (l * 3.7, 0, 1.5), (l * 4.4, 0.1, -0.4), 0.6, 0.5)
        o.cilindro("Metal", 0.62, 1.3, (l * 4.4, 0.1, -0.5), (1, 0, 0), lados=16)
        # Pernas com turbinas nos pés.
        o.esfera("Metal", (0.7, 0.7, 0.7), (l * 1.3, 0, -2.0), lados=14)
        o.haste("Escuro", (l * 1.3, 0, -2.0), (l * 1.7, 0.4, -4.2), 0.8, 0.62)
        o.caixa("Escuro", (1.4, 0.5, 1.5), (l * 1.55, 0.9, -3.0), giro=(8, 0, 0), chanfro=0.18)
        o.cilindro("Metal", 0.62, 1.5, (l * 1.7, 0.4, -4.3), (1, 0, 0), lados=16)
        o.caixa("Escuro", (1.6, 1.9, 2.7), (l * 1.8, 0.0, -5.9), giro=(-6, 0, 0), chanfro=0.35, afinar=(0.85, 0.8))
        o.caixa("Luz", (0.16, 0.12, 1.3), (l * 1.8, 0.92, -5.8), giro=(-6, 0, 0), chanfro=0.03)
        o.caixa("Metal", (1.5, 2.9, 0.7), (l * 1.8, 0.4, -7.5), chanfro=0.25, afinar=(0.8, 0.8))
        o.motor((l * 1.8, -0.2, -7.8), 0.6, (0, 0, -1), fundo=0.5, petalas=10)
        # Mochila: turbinas e asas.
        o.motor((l * 1.1, -3.0, -0.2), 0.85, (0, -0.35, -1), fundo=1.7, petalas=12)
        o.asa((l * 1.4, -2.3, 2.2), (l * 7.0, -4.2, 4.6), (2.4, 0.9), (0.44, 0.14), luz=True)
        o.asa((l * 1.4, -2.4, 1.0), (l * 5.4, -4.2, -0.6), (1.7, 0.7), (0.34, 0.12))
        casulo(o, (l * 2.0, -1.0, 4.1), 0.75)
        pistao(o, (l * 1.0, -0.9, -1.4), (l * 1.6, -0.7, -3.6), 0.2)
    o.caixa("Escuro", (3.2, 1.5, 3.0), (0, -2.1, 1.4), chanfro=0.4, afinar=(0.85, 0.85))
    # Braço direito: canhão. Braço esquerdo: escudo.
    o.caixa("Escuro", (1.7, 2.6, 1.7), (4.6, 1.2, -1.2), chanfro=0.35)
    o.canhao((4.6, 2.6, -1.2), 5.2, 0.32)
    o.cano("Escuro", [(3.9, 0.4, -1.2), (3.2, -1.0, -1.9), (1.4, -2.4, -0.2)], 0.24)
    o.haste("Escuro", (-4.4, 0.1, -0.5), (-4.9, 1.6, -0.9), 0.55, lados=12)
    o.caixa("Metal", (1.1, 1.0, 1.0), (-4.9, 1.8, -0.9), chanfro=0.2)
    o.caixa("Escuro", (3.6, 0.5, 6.0), (-5.2, 2.6, -0.8), giro=(0, 0, 10), chanfro=0.2, afinar=(0.8, 1))
    o.caixa("Metal", (1.3, 0.4, 4.2), (-5.25, 2.95, -0.8), giro=(0, 0, 10), chanfro=0.14, afinar=(0.8, 1))
    for z in (-3.0, 1.4):
        o.caixa("Luz", (2.3, 0.12, 0.18), (-5.24, 2.95, z), giro=(0, 0, 10), chanfro=0.03)
    faca(o, (-5.2, 2.6, -3.7), (0, 0, -1), (1, 0, 0), 1.6, 3.2, "Metal", 0.4, 0)
    return o


def comandante():
    """Porta-naves voador: pista em cima, ponte de comando, torretas e quatro turbinas."""
    o = Ovni("Comandante")
    o.fuselagem([(-8.0, 2.2, 0.8, 1.0, 0.6), (-5.0, 2.8, 1.0, 2.2, 0.6), (2.0, 2.6, 1.0, 2.4, 0.6), (6.4, 1.5, 0.9, 1.4, 0.7), (9.2, 0.3, 0.7, 0.2, 0.9)], alvo=1.8)
    # Pista, com luzes nas bordas.
    o.caixa("Escuro", (6.2, 13.4, 0.45), (-0.4, -1.0, 1.2), chanfro=0.12)
    o.caixa("Escuro", (3.2, 3.4, 0.4), (-0.4, 7.0, 1.2), chanfro=0.12)
    for i in range(7):
        o.caixa("Metal", (0.22, 1.1, 0.08), (-1.3, -6.4 + i * 2.1, 1.46), chanfro=0.02)
        for l in LADOS:
            o.caixa("Luz", (0.14, 0.7, 0.14), (-0.4 + l * 2.95, -6.6 + i * 1.9, 1.48), chanfro=0.03)
    # Um caça pequeno pousado na pista.
    o.haste("Metal", (-1.3, 3.0, 1.85), (-1.3, 5.6, 1.85), 0.34, 0.05, lados=10)
    o.haste("Metal", (-1.3, 3.0, 1.85), (-1.3, 2.0, 1.85), 0.34, 0.28, lados=10)
    for l in LADOS:
        faca(o, (-1.3 + l * 0.2, 3.3, 1.8), (l * 1, -0.55, 0), (0, 1, 0), 1.7, 1.1, "Metal", 0.12, 0)
        faca(o, (-1.3 + l * 0.15, 2.3, 2.0), (l * 0.4, -0.5, 1), (0, 1, 0), 0.8, 0.5, "Metal", 0.08, 0)
    # Ponte de comando, do lado direito.
    o.caixa("Escuro", (1.9, 4.2, 1.9), (1.9, -1.4, 2.3), chanfro=0.3, afinar=(0.85, 0.85))
    o.caixa("Escuro", (1.9, 2.8, 1.2), (1.9, -1.2, 3.8), chanfro=0.25, afinar=(0.9, 0.85))
    o.caixa("Luz", (1.6, 0.14, 0.36), (1.9, 0.16, 3.9), chanfro=0.04)
    for l in LADOS:
        o.caixa("Luz", (0.12, 1.9, 0.34), (1.9 + l * 0.93, -1.2, 3.9), chanfro=0.03)
    for i in range(3):
        o.caixa("Luz", (0.36, 0.12, 0.22), (1.3 + i * 0.6, 0.68, 2.6), chanfro=0.03)
    o.haste("Escuro", (1.9, -1.6, 4.3), (1.9, -1.6, 6.4), 0.3, 0.16, lados=10)
    o.caixa("Metal", (2.6, 0.24, 0.7), (1.9, -1.4, 5.5), giro=(-10, 0, 18), chanfro=0.08)
    antena(o, (1.9, -1.6, 6.3), 1.4)
    antena(o, (1.4, -2.6, 4.2), 1.7)
    torre(o, (1.9, 2.4, 1.45), 0.95)
    torre(o, (1.9, -5.0, 1.45), 0.95)
    torre(o, (-0.4, 7.4, 1.4), 0.85)
    for l in LADOS:
        for y in (3.2, -4.4):
            # Turbinas de sustentação nos quatro cantos.
            o.asa((l * 2.2, y, -0.4), (l * 4.8, y, -0.5), (2.6, 2.2), (0.9, 0.7))
            helice(o, (l * 6.9, y, -0.4), 2.3, 6, 0.2 * l)
            o.farol((l * 6.9, y, -1.3), 0.85, (0, 0, -1), fundo=1.0)
        o.motor((l * 1.3, -8.3, -0.3), 1.05, (0, -1, 0), fundo=1.6, petalas=16)
        # Canhões na lateral do casco.
        for y in (0.4, -1.8):
            o.caixa("Escuro", (1.0, 1.5, 1.0), (l * 2.9, y, -0.9), chanfro=0.2)
            o.canhao((l * 3.3, y + 0.6, -0.9), 2.6, 0.15)
        for i in range(4):
            o.caixa("Luz", (0.12, 0.45, 0.2), (l * 2.72, 3.4 - i * 0.0 - i * 0.75, 0.3), chanfro=0.03)
        o.cano("Escuro", [(l * 2.4, -5.8, 0.4), (l * 3.0, -6.8, 0.0), (l * 2.0, -7.6, -0.2)], 0.22)
        pouso(o, l * 1.6, 1.6, -2.0, 1.0)
        pouso(o, l * 1.6, -4.6, -2.0, 1.0)
    faca(o, (0, 5.4, -1.2), (0, 1, 0.1), (0, 0, 1), 3.9, 1.6, "Metal", 0.5, 0)
    return o


TODOS = [guardiao, relampago, gaviao, muralha, sentinela, comandante]
