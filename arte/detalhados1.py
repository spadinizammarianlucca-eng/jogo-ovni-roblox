# Os 15 OVNIs com listras, versão detalhada (M19). Desenho nosso.
# Cada um parte do modelo da M15 (grupo1, grupo3 e grupo5) e ganha armas, lâminas, cabos e um capacete próprio.
# Os enfeites ficam dos lados e atrás da cabeça, para as listras continuarem à vista.

import math

from mathutils import Vector

import grupo1
import grupo3
import grupo5
from detalhados0 import cinto, elmo, faca, missil, pistao, torre
from exclusivos import corpo, curva3

LADOS = (-1, 1)


# ---- peças ----


def orelhas(o, pos, s):
    """Lâminas em pé dos lados do capacete."""
    x, y, z = pos
    elmo(o, pos, s, "")
    for l in LADOS:
        o.cilindro("Escuro", 0.36 * s, 0.3 * s, (x + l * 1.1 * s, y - 0.15 * s, z + 0.3 * s), (1, 0, 0), lados=14, chanfro=0.05)
        for i in range(2):
            faca(o, (x + l * 1.18 * s, y - (0.1 + i * 0.4) * s, z + 0.3 * s), (l * (0.22 + i * 0.3), -0.3 - i * 0.35, 1), (0, 1, 0), (2.3 - i * 0.6) * s, 0.6 * s, "Metal", 0.16 * s)


def leque(o, pos, s, n=5):
    """Lâminas em leque atrás do capacete."""
    x, y, z = pos
    elmo(o, pos, s, "")
    for i in range(n):
        a = math.radians(30 + 120 * i / (n - 1))
        c, d = math.cos(a), math.sin(a)
        faca(o, (x + c * 0.95 * s, y - 0.8 * s, z + (0.25 + d * 0.95) * s), (c, -0.55, d), (-d, 0, c), 1.5 * s, 0.5 * s, "Metal", 0.16 * s, 0)


def penas(o, a, b, n, rumo, comprido, largo=0.95, menos=0.6):
    """Fila de lâminas entre a e b, cada vez menores."""
    a, b = Vector(a), Vector(b)
    for i in range(n):
        t = i / (n - 1)
        faca(o, a.lerp(b, t), rumo, b - a, comprido * (1 - (1 - menos) * t), largo, "Metal" if i % 2 else "Escuro", 0.16)


def dentes(o, p, r, n, comprido, largo=0.6):
    """Dentes em volta da boca de um canhão virado para a frente."""
    x, y, z = p
    for i in range(n):
        a = 2 * math.pi * (i + 0.5) / n
        c, s = math.cos(a), math.sin(a)
        faca(o, (x + c * r, y, z + s * r), (c * 0.25, 1, s * 0.25), (-s, 0, c), comprido, largo, "Metal", 0.2, 0)


def gancho(o, pontos, r, mat="Metal"):
    """Garra curva que afina até a ponta."""
    corpo(o, pontos, [r, r * 0.9, r * 0.6, 0.03], passos=12, lados=8, mat=mat, chapas=False)


def casulo(o, p, s=1.0):
    """Caixa com quatro mísseis virados para a frente."""
    x, y, z = p
    o.caixa("Escuro", (1.7 * s, 2.2 * s, 1.7 * s), p, chanfro=0.2 * s)
    for i in LADOS:
        for j in LADOS:
            q = (x + i * 0.38 * s, y + 1.12 * s, z + j * 0.38 * s)
            o.torno("Metal", [(0.32 * s, -0.3), (0.32 * s, 0.1), (0.25 * s, 0.1), (0.22 * s, -0.1)], q, (0, 1, 0), 12)
            o.torno("Luz", [(0.2 * s, -0.1), (0.14 * s, 0.25 * s), (0, 0.42 * s)], q, (0, 1, 0), 10)


# ---- 1 listra ----


def falcao():
    o = grupo1.falcao()
    elmo(o, (0, 0.4, 2.45), 0.98, "aletas")
    o.haste("Metal", (0, 8.2, 0), (0, 9.8, -0.15), 0.16, 0.02, lados=8)
    # Garras de ave debaixo do bico.
    for l in LADOS:
        o.haste("Escuro", (l * 0.8, 1.6, -0.8), (l * 1.1, 2.2, -2.0), 0.3, lados=10)
        for i in range(3):
            d = (i - 1) * 0.5
            gancho(o, [(l * 1.1 + d * 0.5, 2.2, -2.0), (l * 1.1 + d * 1.5, 3.1, -2.1), (l * 1.1 + d * 1.6, 3.8, -2.7), (l * 1.1 + d * 1.2, 3.7, -3.5)], 0.2)
        # Penas de aço atrás das asas e na cauda.
        penas(o, (l * 2.6, -3.4, 0.05), (l * 8.4, -4.8, -0.15), 8, (l * 0.3, -1, 0), 2.9, 1.0, 0.5)
        penas(o, (l * 2.0, -4.3, 1.1), (l * 5.4, -5.3, 3.6), 5, (l * 0.3, -1, 0.3), 1.8, 0.8)
        missil(o, (l * 3.1, -0.8, -1.5), (0, 1, 0), 4.4, 0.36)
        o.haste("Escuro", (l * 3.1, -1.0, -0.2), (l * 3.1, -1.0, -1.3), 0.18, lados=8)
        faca(o, (l * 1.0, 3.6, 0.1), (l * 0.45, 1, 0), (1, 0, 0), 2.2, 0.7)
        o.cano("Escuro", [(l * 0.8, -0.6, 1.15), (l * 1.5, -1.8, 1.2), (l * 1.1, -4.0, 0.9)], 0.14)
    for i in range(3):
        faca(o, (0, -1.6 - i * 1.0, 1.1), (0, -0.9, 1), (0, 1, 0), 1.5 + i * 0.3, 0.9, "Metal", 0.2)
    return o


def cacador():
    o = grupo1.cacador()
    elmo(o, (0, 0.4, 4.4), 0.95, "aletas")
    for i in range(7):
        a = math.radians(-60 + i * 50)
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 3.0, -1.7, 2.6 + s * 3.0), (c, -0.1, s), (-s, 0, c), 1.3, 0.8, "Metal", 0.24)
    for l in LADOS:
        # Asas de lâminas nas costas.
        for i in range(4):
            faca(o, (l * 1.5, -2.0, 2.8 - i * 0.5), (l * 1, -0.55, 0.75 - i * 0.42), (0, 0, 1), 5.4 - i * 0.7, 1.0, "Metal" if i % 2 else "Escuro", 0.18)
        # Ombreiras em camadas.
        for i in range(3):
            faca(o, (l * (2.5 + i * 0.45), 0, 3.0 - i * 0.35), (l * 1, 0, 0.75 - i * 0.4), (0, 1, 0), 1.7 - i * 0.2, 1.6 - i * 0.2, "Escuro" if i == 1 else "Metal", 0.24, 0)
        # Guarda da espada, lâmina do antebraço e joelheira.
        for d in LADOS:
            faca(o, (l * 4.65 + d * 0.5, 2.5, -0.4), (d, 0.7, 0), (0, 0, 1), 1.0, 0.45, "Metal", 0.18)
        faca(o, (l * 4.8, 0.9, -0.3), (l * 0.5, -1, 0.3), (0, 0, 1), 2.4, 0.8)
        faca(o, (l * 1.3, -1.2, -3.3), (l * 0.1, 1, 0.1), (0, 0, 1), 1.7, 0.9)
        faca(o, (l * 1.4, -5.0, -4.9), (0, 0.4, -1), (0, 1, 0), 1.6, 0.8)
        o.cano("Escuro", [(l * 0.9, -1.0, 0.2), (l * 1.7, -1.6, 1.2), (l * 1.9, -1.0, 2.2)], 0.15)
    # Saia de placas na cintura.
    for i in range(7):
        a = math.radians(i * 30)
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 1.15, -0.4 + s * 0.85, -1.1), (c * 0.5, s * 0.5, -1), (-s, c, 0), 1.7, 0.75, "Metal" if i % 2 == 0 else "Escuro", 0.16, 0)
    return o


def garra():
    o = grupo1.garra()
    orelhas(o, (0, 0.4, 2.3), 1.1)
    for x, y, z, l in ((6.6, 2.7, -0.8, 1), (-6.6, 2.7, -0.8, -1), (0, 0.4, 6.3, 1)):
        for c in LADOS:
            gancho(o, [(x + c * 1.0, y + 1.4, z), (x + c * 1.75, y + 2.6, z), (x + c * 1.4, y + 4.1, z), (x + c * 0.2, y + 5.0, z)], 0.42)
            for i in range(3):
                faca(o, (x + c * (1.5 - i * 0.1), y + 2.2 + i * 0.7, z), (-c, 0.3, 0), (0, 1, 0), 0.55, 0.45, "Metal", 0.16, 0)
        for i in range(3):
            faca(o, (x + (i - 1) * 0.5, y - 0.5, z + 0.2), ((i - 1) * 0.4, -1, 0.5), (1, 0, 0), 1.2, 0.5, "Metal", 0.16, 0)
    for l in LADOS:
        # Dois braços pequenos embaixo, casulos nos ombros e espinhos nos cotovelos.
        o.perna([(l * 1.3, 0.6, -1.3), (l * 3.2, 1.8, -2.8), (l * 2.2, 4.2, -3.2)], 0.5)
        casulo(o, (l * 1.9, -1.3, 2.7), 0.8)
        faca(o, (l * 5.4, -1.8, 1.7), (l * 0.4, -0.6, 1), (0, 1, 0), 2.0, 0.8)
        faca(o, (l * 6.9, 0.1, 0.4), (l, -0.4, 0.5), (0, 1, 0), 1.7, 0.7)
        for i in range(3):
            faca(o, (l * (2.5 + i * 0.4), -0.3, 1.0 - i * 0.1), (l * (0.2 + i * 0.4), 0, 1), (0, 1, 0), 1.3, 0.8, "Metal", 0.2, 0)
        o.cano("Escuro", [(l * 2.0, -1.4, 0.8), (l * 3.6, -2.3, 1.9), (l * 5.0, -2.1, 1.6)], 0.16)
        pistao(o, (l * 0.9, -1.6, 0.6), (l * 0.6, -3.7, 2.4), 0.2)
    for i in range(4):
        faca(o, (0, -4.3 - 0.2 * math.sin(i), 2.4 + i * 1.0), (0, -1, 0.35), (0, 0, 1), 1.3, 0.8, "Metal", 0.2)
    return o


def bombardeiro():
    o = grupo1.bombardeiro()
    leque(o, (0, 0.8, 2.6), 1.0)
    torre(o, (0, -2.6, 1.2), 1.1, (0, 1, 0.15))
    # Boca com dentes embaixo do nariz.
    for i in range(7):
        a = math.radians(30 + i * 20)
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 1.35, 2.6 + s * 2.1, -0.7), (c * 0.25, s * 0.25, -1), (-s, c, 0), 1.2, 0.6, "Metal", 0.18, 0)
    for l in LADOS:
        penas(o, (l * 2.4, -2.9, 0.45), (l * 9.0, -3.5, 0.85), 8, (l * 0.12, -1, 0), 1.9, 0.95)
        missil(o, (l * 8.5, -1.2, 0.0), (0, 1, 0), 4.8, 0.4)
        o.haste("Escuro", (l * 8.5, -2.0, 0.7), (l * 8.5, -2.0, 0.2), 0.2, lados=8)
        faca(o, (l * 9.0, -2.6, 0.9), (l * 0.15, -0.7, 1), (0, 1, 0), 2.6, 1.3, "Escuro", 0.22)
        for x in (3.7, 6.1):
            for d in LADOS:
                pistao(o, (l * x + d * 0.7, -0.9, 0.2), (l * x + d * 0.85, -0.9, -1.4), 0.13)
        faca(o, (l * 1.3, 3.6, 0.4), (l * 0.7, 0.8, 0), (0, 1, 0), 2.0, 0.9)
        o.cano("Escuro", [(l * 1.5, -0.4, 1.2), (l * 2.8, 0.4, 1.9), (l * 4.3, 0.2, 1.7)], 0.18)
        o.cano("Metal", [(l * 1.4, -1.4, 1.2), (l * 2.6, -1.8, 2.0), (l * 4.4, -1.8, 1.8)], 0.12)
        faca(o, (l * 0.8, -5.0, -0.5), (l * 0.4, -0.8, -1), (0, 1, 0), 2.2, 1.0)
    return o


def vulcao():
    o = grupo1.vulcao()
    elmo(o, (0, 0, 3.4), 1.15, "chifres")
    for l in LADOS:
        # Chaminés acesas nas costas.
        for i in range(2):
            b, d = Vector((l * (0.8 + i * 1.0), -2.0, 1.3 - i * 0.3)), Vector((l * (0.18 + i * 0.2), -0.45, 1)).normalized()
            t = 3.4 - i * 0.8
            o.torno("Escuro", [(0.62, 0), (0.55, t * 0.6), (0.45, t * 0.85), (0.6, t), (0.45, t), (0.35, t * 0.9)], b, d, 16)
            o.cilindro("Luz", 0.4, 0.1, b + d * t * 0.95, d, lados=14, chanfro=0)
            for k in (0.3, 0.6):
                o.anel("Metal", 0.6, 0.09, b + d * t * k, d, lados=18, tubo=5)
        dentes(o, (l * 6.3, 1.1, 0), 1.65, 8, 1.6)
        # Escudos de pedra por fora das turbinas grandes.
        for i in range(3):
            a = math.radians(-40 + i * 40)
            c, s = math.cos(a), math.sin(a)
            faca(o, (l * (6.3 + c * 1.15), -0.7, s * 1.15), (l * c, -0.4, s), (0, 1, 0), 2.4, 1.5, "Metal", 0.3, 0)
        for c in LADOS:
            faca(o, (l * 4.0, -0.5, c * 4.0), (l * 0.4, -0.5, c), (0, 1, 0), 1.9, 0.9)
        cinto(o, [(l * 1.4, -1.6, 0.8), (l * 2.6, -1.4, 1.6), (l * 4.0, -1.0, 1.4), (l * 5.2, -0.4, 0.8)], 13)
        o.cano("Escuro", [(l * 1.4, -1.6, -0.8), (l * 3.0, -2.0, -1.4), (l * 4.8, -1.2, -0.8)], 0.2)
        gancho(o, [(l * 1.2, 0.8, -1.7), (l * 1.8, 1.8, -3.0), (l * 1.5, 2.6, -4.3), (l * 0.5, 3.0, -5.2)], 0.36)
    return o


def ariete():
    o = grupo1.ariete()
    elmo(o, (0, 0.4, 3.0), 1.15, "")
    for i in range(16):
        a = 2 * math.pi * (i + 0.5) / 16
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 5.2, -1.9, 0.9 + s * 5.2), (c - s * 0.4, 0, s + c * 0.4), (-s, 0, c), 1.7, 1.1, "Metal", 0.34)
    # Bate-estacas: ponta grande e dentes em volta.
    o.torno("Metal", [(0.8, 0), (0.6, 1.0), (0.3, 2.2), (0, 3.2)], (0, 4.0, -0.6), (0, 1, 0), 14)
    dentes(o, (0, 2.9, -0.6), 2.05, 10, 1.9, 0.75)
    for l in LADOS:
        # Chifres de carneiro, enrolados.
        volta = [(l * 0.75, 0.1, 3.7), (l * 1.6, -0.1, 4.6), (l * 2.2, -1.0, 4.5), (l * 2.4, -1.2, 3.3), (l * 2.6, -0.1, 2.7), (l * 2.9, 0.9, 3.3)]
        corpo(o, volta, [0.5, 0.5, 0.45, 0.36, 0.25, 0.03], passos=22, lados=8, mat="Metal", chapas=False)
        # Escudos nas pernas e pistões atrás do aríete.
        o.caixa("Escuro", (0.4, 2.4, 2.2), (l * 5.7, 2.6, -0.6), giro=(0, l * 14, 0), chanfro=0.12, afinar=(1, 0.7))
        faca(o, (l * 4.7, 2.3, 1.6), (l * 0.6, 0.3, 1), (0, 1, 0), 1.8, 0.8)
        faca(o, (l * 4.9, -2.5, 0.8), (l * 0.8, -0.4, 1), (0, 1, 0), 1.8, 0.8)
        pistao(o, (l * 1.9, -0.6, 0.6), (l * 1.4, 2.5, 0.4), 0.26)
        pistao(o, (l * 1.9, -0.6, -1.4), (l * 1.4, 2.5, -1.4), 0.26)
        o.motor((l * 1.0, -3.4, -0.4), 0.75, (0, -1, 0), fundo=1.2, petalas=10)
    return o


# ---- 3 listras ----


def centuriao():
    o = grupo3.centuriao()
    elmo(o, (0, 0.2, 3.1), 1.15, "")
    for l in LADOS:
        # Crista do elmo, dos dois lados das listras, e ombreiras em camadas.
        for i in range(5):
            a = math.radians(70 + i * 20)
            d = Vector((0, math.cos(a), math.sin(a)))
            faca(o, Vector((l * 0.62, 0.0, 3.35)) + d * 1.05, d + Vector((l * 0.45, -0.3, 0)), (0, -math.sin(a), math.cos(a)), 1.1, 0.5, "Metal", 0.14)
        for i in range(4):
            faca(o, (l * (2.7 + i * 0.4), -0.1, 2.35 - i * 0.4), (l * 1, 0, 0.7 - i * 0.4), (0, 1, 0), 1.9 - i * 0.15, 2.0 - i * 0.15, "Escuro" if i % 2 else "Metal", 0.24, 0)
        o.cano("Escuro", [(l * 1.2, -1.4, 1.4), (l * 2.2, -1.8, 1.6), (l * 2.9, -1.0, 1.2)], 0.17)
    # Saia de tiras de metal.
    for i in range(14):
        a = 2 * math.pi * i / 14
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 1.75, s * 1.4, -1.0), (c * 0.45, s * 0.45, -1), (-s, c, 0), 2.1, 0.72, "Metal" if i % 2 else "Escuro", 0.16, 0)
    # Capa de lâminas e lanças nas costas.
    for i in range(5):
        x = (i - 2) * 0.75
        faca(o, (x, -1.6, 1.6), (x * 0.25, -0.6, -1), (1, 0, 0), 5.6 - abs(i - 2) * 0.7, 0.95, "Escuro" if i % 2 else "Metal", 0.16, 0)
    for i in range(3):
        missil(o, ((i - 1) * 0.95, -2.2, 3.0), ((i - 1) * 0.16, -0.25, 1), 5.0, 0.3)
    # Pontas em volta do escudo e uma no meio.
    n = Vector((-0.25, 1, 0)).normalized()
    u = Vector((1, 0.25, 0)).normalized()
    for i in range(10):
        a = 2 * math.pi * i / 10
        d = u * math.cos(a) + Vector((0, 0, 1)) * math.sin(a)
        faca(o, Vector((-5.4, 2.4, 0.1)) + d * 2.5, d, n.cross(d), 1.15, 0.8, "Metal", 0.22, 0)
    o.haste("Metal", (-5.5, 2.9, 0.1), Vector((-5.45, 2.65, 0.1)) + n * 2.0, 0.4, 0.03, lados=8)
    # Balestra maior, com mira e lâmina na ponta.
    faca(o, (5.8, 5.3, -0.4), (0, 1, 0), (1, 0, 0), 2.6, 0.8, "Metal", 0.26, 0)
    for l in LADOS:
        faca(o, (5.8 + l * 1.9, 4.4, -0.3), (l * 1, 0.7, 0), (0, 1, 0), 1.6, 0.6)
    o.cilindro("Escuro", 0.28, 1.2, (5.8, 2.6, 0.75), (0, 1, 0), lados=12, chanfro=0.04)
    o.cilindro("Luz", 0.2, 0.06, (5.8, 3.22, 0.75), (0, 1, 0), lados=12, chanfro=0)
    return o


def polvo():
    o = grupo3.polvo()
    orelhas(o, (0, 0.2, 2.7), 1.15)
    casco = [(0, 2.35), (1.4, 2.15), (2.4, 1.5), (3.05, 0.5)]
    for i in range(12):
        a = 2 * math.pi * i / 12
        if not 60 < math.degrees(a) < 120:
            o.placa("Escuro", casco, a, a + math.pi / 6, 1.75, 2.95, grosso=0.18, corte=0.03)
    # Seis tentáculos finos pendurados, com anéis acesos.
    for i in range(6):
        a = math.radians(30 + i * 60)
        c, s = math.cos(a), math.sin(a)
        k = 1 + 0.25 * (i % 2)
        pontos = [(c * 1.3, s * 1.3, -2.0), (c * 2.4 * k, s * 2.4 * k, -3.6), (c * 1.9 * k, s * 1.9 * k, -5.6), (c * 3.0 * k, s * 3.0 * k, -7.6)]
        corpo(o, pontos, [0.38, 0.32, 0.22, 0.04], passos=14, lados=8, chapas=False)
        for t in (0.3, 0.55, 0.8):
            q = curva3(pontos, t)
            o.anel("Luz", 0.34 - t * 0.14, 0.05, q, curva3(pontos, t + 0.04) - q, lados=10, tubo=4)
    # Bico embaixo do olho e olhos pequenos.
    for l in LADOS:
        gancho(o, [(l * 0.9, 2.3, -1.2), (l * 1.2, 3.5, -1.6), (l * 0.8, 4.5, -1.8), (l * 0.1, 5.0, -1.7)], 0.32, "Escuro")
        for i in range(2):
            p = (l * (1.15 + i * 0.5), 2.15 - i * 0.3, 0.95 - i * 0.05)
            o.cilindro("Escuro", 0.27, 0.5, p, (l * 0.3, 1, 0.2), lados=12, chanfro=0.04)
            o.cilindro("Luz", 0.18, 0.56, p, (l * 0.3, 1, 0.2), lados=10, chanfro=0)
        for q, d in (((l * 3.8, -2.6, 3.5), (l * 0.4, -0.5, 1)), ((l * 5.0, -1.6, 1.3), (l * 0.3, -0.6, 1)), ((l * 3.6, -0.6, -2.6), (l * 1, -0.6, -0.2))):
            faca(o, q, d, (0, 1, 0), 1.6, 0.7, "Escuro")
    return o


def trovao():
    o = grupo3.trovao()
    elmo(o, (0, 0.2, 2.9), 1.1, "aletas")
    dentes(o, (0, 2.0, 0.2), 1.15, 8, 1.3, 0.45)
    for l in LADOS:
        # Bobinas elétricas nas costas.
        b, d = Vector((l * 2.4, -2.6, 1.2)), Vector((l * 0.3, -0.25, 1)).normalized()
        o.haste("Escuro", b, b + d * 4.4, 0.42, 0.24, lados=12)
        for i in range(6):
            o.anel("Luz" if i % 2 else "Metal", 0.62 - i * 0.05, 0.1, b + d * (0.8 + i * 0.6), d, lados=18, tubo=5)
        o.esfera("Metal", (0.55, 0.55, 0.55), b + d * 4.7, lados=14, aneis=8)
        for i in range(3):
            a = math.radians(i * 120)
            faca(o, b + d * 4.7, Vector((math.cos(a) * 0.8, math.sin(a) * 0.8, 0.6)), (0, 0, 1), 1.3, 0.3, "Metal", 0.12, 0)
        # Raios acesos nas asas.
        z = [Vector((l * x, y, 1.65)) for x, y in ((2.4, 0.9), (3.6, 0.2), (3.9, 0.9), (5.2, 0.0), (5.5, 0.6), (7.0, -0.5))]
        for p, q in zip(z, z[1:]):
            o.haste("Luz", p - Vector((0, 0, 0.12 * abs(p.x) - 0.3)), q - Vector((0, 0, 0.12 * abs(q.x) - 0.3)), 0.1, lados=5)
        penas(o, (l * 2.4, -2.9, 0.7), (l * 9.0, -3.6, 0.9), 8, (l * 0.2, -1, 0), 2.4, 1.0)
        dentes(o, (l * 5.2, 1.9, -2.4), 1.55, 8, 1.5, 0.6)
        for i in range(3):
            a = math.radians(-120 + i * 30)
            c, s = math.cos(a), math.sin(a)
            faca(o, (l * (5.2 - c * 1.4), -0.6, -2.4 + s * 1.4), (-l * c * 0.8, -0.7, s), (0, 1, 0), 1.6, 0.9, "Metal", 0.2)
        missil(o, (l * 7.8, -0.9, 0.0), (0, 1, 0), 4.6, 0.36)
        o.haste("Escuro", (l * 7.8, -1.6, 0.7), (l * 7.8, -1.6, 0.2), 0.18, lados=8)
    return o


def escorpiao():
    o = grupo3.escorpiao()
    elmo(o, (0, 0.2, 3.3), 1.1, "aletas")
    # Cauda por cima da cabeça, com ferrão.
    cauda = [(0, -1.4, -0.6), (0, -4.6, -0.4), (0, -6.8, 3.0), (0, -5.4, 6.6), (0, -2.8, 7.6)]
    corpo(o, cauda, [1.0, 1.05, 0.85, 0.65, 0.5], alvo=1.1, passos=28)
    for i in range(7):
        t = 0.1 + i * 0.125
        q, d = curva3(cauda, t), (curva3(cauda, t + 0.03) - curva3(cauda, t)).normalized()
        fora = Vector((1, 0, 0)).cross(d).normalized()
        faca(o, q + fora * 0.75, fora - d * 0.4, d, 1.3, 0.75, "Metal", 0.22)
        o.anel("Luz", 1.03 - i * 0.06, 0.06, q, d, lados=20)
    o.esfera("Escuro", (0.8, 0.95, 0.8), (0, -2.6, 7.6), lados=16)
    faca(o, (0, -2.1, 7.5), (0, 1, -0.6), (0, 0.6, 1), 3.2, 1.0, "Metal", 0.45)
    for l in LADOS:
        for i, (x, z) in enumerate(((5.9, 3.7), (6.8, 1.7), (6.9, -0.5), (6.3, -2.5))):
            faca(o, (l * x, -0.2 + i * 0.4, z), (l * 1, -0.5, 0.5 - i * 0.3), (0, 1, 0), 1.9 - i * 0.15, 1.1, "Metal", 0.26)
        # Pinças maiores na ponta dos braços.
        gancho(o, [(l * 5.4, 2.0, -4.2), (l * 6.8, 3.4, -5.0), (l * 6.5, 5.4, -5.1), (l * 5.0, 6.9, -4.9)], 0.62)
        gancho(o, [(l * 5.0, 2.0, -4.2), (l * 4.2, 3.4, -4.7), (l * 4.2, 4.9, -4.8), (l * 4.9, 6.2, -4.8)], 0.48)
        for i in range(3):
            faca(o, (l * (6.3 - i * 0.1), 3.9 + i * 0.7, -5.0), (-l, 0.3, 0), (0, 1, 0), 0.6, 0.45, "Metal", 0.18, 0)
        # Pernas curtas atrás.
        o.perna([(l * 1.4, -0.8, -1.6), (l * 3.2, -2.4, -1.8), (l * 3.4, -2.6, -4.8)], 0.5)
        o.cano("Escuro", [(l * 1.4, -1.2, 1.2), (l * 2.6, -1.4, 2.6), (l * 4.0, -1.2, 3.0)], 0.18)
    return o


def fortaleza():
    o = grupo3.fortaleza()
    elmo(o, (0, 0.4, 3.6), 1.15, "")
    for l in LADOS:
        torre(o, (l * 2.7, 0.7, 1.95), 0.95, (0, 1, 0.08))
        torre(o, (l * 6.6, -1.2, 0.05), 1.05, (0, 1, 0.08))
        # Ameias na borda do convés, dentes embaixo e couraças dos lados.
        for i in range(4):
            o.caixa("Metal", (0.45, 0.7, 0.6), (l * 4.35, 1.4 - i * 1.15, 0.6), chanfro=0.08)
        for i in range(3):
            faca(o, (l * (2.0 + i * 1.0), 2.7, -1.8), (l * 0.1, 0.5, -1), (1, 0, 0), 1.5, 0.85, "Metal", 0.24, 0)
            faca(o, (l * 8.2, -0.4 - i * 0.9, -0.7), (l * 1, -0.35, -0.1), (0, 1, 0), 1.5, 0.9, "Metal", 0.24)
        dentes(o, (l * 4.6, 4.0, -2.6), 1.0, 6, 1.3, 0.55)
        # Lançadores atrás, apontados para cima.
        for i in range(3):
            missil(o, (l * (1.6 + i * 1.0), -3.7, 1.6 - i * 0.2), (l * 0.12, -0.35, 1), 4.4, 0.34)
        o.caixa("Escuro", (3.4, 1.0, 0.9), (l * 2.6, -3.5, 0.6), chanfro=0.15)
        o.cano("Escuro", [(l * 3.6, -2.8, -1.8), (l * 5.0, -3.0, -1.4), (l * 6.2, -2.4, -0.6)], 0.22)
        faca(o, (l * 1.8, -1.0, -3.2), (l * 0.3, -0.4, -1), (0, 1, 0), 2.8, 1.8, "Metal", 0.28)
    # Pontas no aro de trás da cabeça.
    for i in range(9):
        a = math.radians(10 + i * 20)
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 2.65, -1.4, 4.2 + s * 2.65), (c, -0.1, s), (-s, 0, c), 1.5 if i % 2 == 0 else 0.9, 0.6, "Metal", 0.18, 0)
    # Quilha na proa.
    faca(o, (0, 2.4, -1.0), (0, 1, -0.35), (0, 0, 1), 3.6, 1.8, "Metal", 0.5, 0)
    return o


def colosso():
    o = grupo3.colosso()
    elmo(o, (0, 0.4, 3.1), 1.4, "")
    for l in LADOS:
        casulo(o, (l * 2.7, -1.0, 6.0), 1.0)
        # Ombros com lâminas em volta e placas no braço.
        for i in range(4):
            a = math.radians(-50 + i * 38)
            faca(o, (l * 6.2, -0.4 + math.sin(a) * 1.0, 2.6), (l * 1, math.sin(a) * 0.9, 0.5), (0, 1, 0), 1.7, 0.9, "Metal", 0.24)
        faca(o, (l * 7.0, -0.4, 0.9), (l * 0.45, -0.3, -1), (0, 1, 0), 2.6, 1.5, "Escuro", 0.26)
        o.cano("Escuro", [(l * 2.6, -2.4, 1.6), (l * 4.4, -2.6, 1.4), (l * 5.8, -1.4, 0.2)], 0.26)
        o.cano("Metal", [(l * 2.2, -2.8, 2.6), (l * 3.8, -3.0, 2.8), (l * 5.2, -1.8, 2.2)], 0.17)
        cinto(o, [(l * 1.8, 1.7, 1.5), (l * 3.0, 1.7, 1.3), (l * 4.3, 1.4, 1.4), (l * 5.4, 0.9, 1.0)], 11, 0.38)
        o.motor((l * 1.4, -3.2, 1.6), 0.8, (0, -1, 0), fundo=1.3, petalas=12)
    for i in range(16):
        a = 2 * math.pi * i / 16
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 4.1, s * 4.1, 0.4), (c, s, -0.2), (-s, c, 0), 1.2, 0.8, "Metal", 0.24, 0)
    # Canhão com dentes e trilho; garra com unhas maiores.
    dentes(o, (6.4, 5.9, -2.6), 1.35, 7, 1.7, 0.7)
    o.caixa("Metal", (0.6, 3.6, 0.4), (6.4, 1.4, -1.2), chanfro=0.1)
    for i in range(3):
        faca(o, (7.6, 2.6 - i * 1.3, -2.6), (1, -0.6, 0), (0, 1, 0), 1.7, 0.95, "Metal", 0.24)
        a = math.radians(90 + i * 120)
        c, s = math.cos(a), math.sin(a)
        gancho(o, [(-6.3 + c * 1.9, 4.0, -2.7 + s * 1.9), (-6.3 + c * 2.2, 5.2, -2.7 + s * 2.2), (-6.3 + c * 1.7, 6.6, -2.7 + s * 1.7), (-6.3 + c * 0.5, 7.6, -2.7 + s * 0.5)], 0.42)
    return o


# ---- 5 listras ----


def general():
    o = grupo5.general()
    elmo(o, (0, 0.4, 3.9), 1.25, "")
    for i in range(20):
        a = 2 * math.pi * (i + 0.5) / 20
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 6.9, s * 6.9, -0.1), (c, s, 0), (-s, c, 0), 2.2 if i % 2 else 1.2, 0.95, "Metal", 0.24, 0)
    for l in LADOS:
        torre(o, (l * 4.3, 2.4, 1.2), 1.0, (0, 1, 0.08))
        o.canhao((l * 2.4, 5.6, -0.5), 3.6, 0.3)
        # Asas de comando atrás do trono.
        for i in range(4):
            faca(o, (l * 2.9, -2.4, 4.4 - i * 0.55), (l * 1, -0.4, 1.0 - i * 0.38), (0, 0, 1), 4.4 - i * 0.5, 1.1, "Metal" if i % 2 == 0 else "Escuro", 0.2)
        o.cano("Escuro", [(l * 1.8, -2.4, 2.4), (l * 3.2, -3.4, 2.0), (l * 3.6, -4.2, 0.6)], 0.22)
        missil(o, (l * 4.9, 0.4, -1.3), (0, 1, 0), 4.6, 0.38)
        o.haste("Escuro", (l * 4.9, 0.2, -0.3), (l * 4.9, 0.2, -1.1), 0.2, lados=8)
    # Capa de aço atrás.
    for i in range(7):
        x = (i - 3) * 0.95
        faca(o, (x, -5.0 + abs(i - 3) * 0.15, -0.2), (x * 0.1, -0.45, -1), (1, 0, 0), 6.0 - abs(i - 3) * 0.7, 1.15, "Escuro" if i % 2 else "Metal", 0.18, 0)
    dentes(o, (0, 4.7, -4.4), 1.15, 8, 1.6, 0.6)
    return o


def tita():
    o = grupo5.tita()
    elmo(o, (0, 0.4, 4.6), 1.05, "")
    for l in LADOS:
        # Asas de lâminas nas costas.
        for i in range(5):
            faca(o, (l * 1.6, -2.8, 2.8 - i * 0.5), (l * 1, -0.55, 0.9 - i * 0.4), (0, 0, 1), 6.2 - i * 0.7, 1.15, "Metal" if i % 2 == 0 else "Escuro", 0.2)
        dentes(o, (l * 4.9, 1.4, 4.3), 1.3, 7, 1.5, 0.65)
        # Ombro, espada do antebraço, cotovelo, joelho e canela.
        for i in range(3):
            faca(o, (l * (5.2 + i * 0.25), 0, 2.7 - i * 0.55), (l * 1, 0, 0.55 - i * 0.4), (0, 1, 0), 1.9 - i * 0.2, 1.9, "Escuro" if i == 1 else "Metal", 0.26, 0)
        faca(o, (l * 7.2, 1.4, -2.2), (l * 0.1, 1, -0.7), (0, 0.7, 1), 5.0, 1.2, "Metal", 0.3)
        faca(o, (l * 5.9, -0.7, -0.5), (l * 0.3, -1, 0.4), (0, 0, 1), 1.9, 1.0)
        faca(o, (l * 2.2, 1.0, -4.3), (l * 0.1, 1, 0.6), (0, 0, 1), 1.9, 1.2)
        faca(o, (l * 3.4, 0.1, -5.6), (l * 1, -0.4, 0.4), (0, 1, 0), 1.8, 1.1)
        missil(o, (l * 3.5, -0.9, -6.2), (0, 0, 1), 3.2, 0.32)
        # Costelas em volta do núcleo.
        for i in range(3):
            gancho(o, [(l * 2.9, 1.2, 1.9 - i * 0.6), (l * 2.4, 2.4, 1.8 - i * 0.65), (l * 1.7, 2.8, 1.6 - i * 0.65), (l * 1.2, 2.7, 1.4 - i * 0.6)], 0.22)
        o.cano("Escuro", [(l * 1.4, -1.8, 0.4), (l * 2.6, -1.8, 1.0), (l * 3.9, -1.2, 1.8)], 0.24)
    # Placas da cintura.
    for i in range(8):
        a = 2 * math.pi * (i + 0.5) / 8
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 1.75, s * 1.25, -1.8), (c * 0.5, s * 0.5, -1), (-s, c, 0), 2.0, 1.0, "Metal" if i % 2 else "Escuro", 0.2, 0)
    return o


def nave_mae():
    o = grupo5.nave_mae()
    elmo(o, (0, 0.6, 4.2), 1.2, "")
    # Lâminas na borda, viradas para baixo para caber no tamanho.
    for i in range(24):
        a = 2 * math.pi * (i + 0.5) / 24
        c, s = math.cos(a), math.sin(a)
        if abs(c) < 0.45 and s > 0:
            continue
        faca(o, (c * 8.7, s * 6.5, -0.6), (c * 0.22, s * 0.5, -1), (-s * 9.3, c * 7.0, 0), 2.6 if i % 2 else 1.6, 1.3, "Metal", 0.28, 0)
    # Pontas no aro de trás da cabeça.
    for i in range(11):
        a = math.radians(i * 18)
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 3.2, -1.7, 4.0 + s * 3.2), (c, -0.1, s), (-s, 0, c), 2.2 if i % 2 else 1.3, 0.75, "Metal", 0.2, 0)
    for l in LADOS:
        torre(o, (l * 3.4, 3.6, 1.65), 1.0, (0, 1, 0.05))
        # Garras gigantes embaixo e mísseis pendurados.
        for y in (3.4, -3.2):
            gancho(o, [(l * 4.6, y, -1.6), (l * 6.6, y * 1.1, -3.6), (l * 5.8, y * 1.05, -6.2), (l * 2.8, y * 0.8, -8.2)], 0.6)
        for x in (6.7, 7.7):
            missil(o, (l * x, 0.2, -2.3), (0, 1, 0), 3.8, 0.36)
        faca(o, (l * 5.8, -1.6, 4.0), (l * 0.4, -1, 0.5), (0, 0, 1), 2.4, 1.3)
    return o


TODOS = [falcao, cacador, garra, bombardeiro, vulcao, ariete, centuriao, polvo, trovao, escorpiao, fortaleza, colosso, general, tita, nave_mae]
