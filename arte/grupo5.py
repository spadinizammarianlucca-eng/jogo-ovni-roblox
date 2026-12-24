# Os 3 OVNIs de 5 listras (M11), os chefões. Desenho nosso, só inspirado no estilo que o PO escolheu.

import math

from realista import Nave as Ovni

LADOS = (-1, 1)


def volta(n, inicio=0.0):
    """Cosseno e seno de n pontos em volta de um círculo."""
    for i in range(n):
        a = math.radians(inicio) + 2 * math.pi * i / n
        yield math.cos(a), math.sin(a)


def coroa(o, pos, s, n=7):
    """Pontas em leque, da nuca do capacete para cima."""
    x, y, z = pos
    for i in range(n):
        a = math.radians(25 + 130 * i / (n - 1))
        c, d = math.cos(a), math.sin(a)
        base = (x + c * 1.15 * s, y - 0.75 * s, z + 0.3 * s + d * 1.15 * s)
        ponta = (x + c * 2.2 * s, y - 1.5 * s, z + 0.3 * s + d * 2.0 * s)
        o.haste("Metal", base, ponta, 0.2 * s, 0.04, lados=6)


def general():
    o = Ovni("General")
    # Disco com blocos em volta e um aro de luz.
    o.cilindro("Escuro", 5.6, 1.1, (0, 0, 0.2), r2=5.0, lados=44, chanfro=0.25)
    o.anel("Metal", 6.9, 0.26, (0, 0, -0.1), lados=52, tubo=6)
    o.anel("Luz", 6.45, 0.13, (0, 0, 0.0), lados=52, tubo=5)
    for i, (c, s) in enumerate(volta(12, 15)):
        giro = (0, 0, 15 + i * 30)
        o.caixa("Escuro", (1.5, 2.1, 1.3), (c * 5.0, s * 5.0, 0.6), giro=giro, chanfro=0.2)
        o.caixa("Metal", (0.2, 1.3, 0.7), (c * 5.75, s * 5.75, 0.65), giro=giro, chanfro=0.05)
        o.haste("Metal", (c * 5.4, s * 5.4, -0.1), (c * 6.8, s * 6.8, -0.1), 0.16, lados=6)
    # Cabos em arco nos ombros.
    for l in LADOS:
        for i in range(4):
            x = l * (2.7 + i * 0.75)
            arco = [(-1.5, 1.1), (-1.1, 2.2 - i * 0.12), (0, 2.7 - i * 0.18), (1.1, 2.2 - i * 0.12), (1.5, 1.1)]
            for a, b in zip(arco, arco[1:]):
                o.haste("Metal", (x, a[0], a[1]), (x, b[0], b[1]), 0.14, lados=6)
        o.caixa("Luz", (2.4, 0.2, 0.2), (l * 3.8, 0, 1.0), chanfro=0.03)
        o.farol((l * 3.0, -4.4, -0.9), 0.95, (0, -1, 0), fundo=1.5)
    # Peito e trono.
    o.caixa("Escuro", (4.2, 3.0, 2.0), (0, 0, 1.6), chanfro=0.45, afinar=(0.75, 0.8))
    o.farol((0, 2.0, 1.4), 0.7, fundo=0.6)
    o.cilindro("Escuro", 2.5, 0.5, (0, -1.9, 4.0), (0, 1, 0.12), lados=30, chanfro=0.15)
    o.anel("Metal", 2.45, 0.16, (0, -1.68, 4.0), (0, 1, 0.12), lados=34, tubo=5)
    o.anel("Luz", 2.05, 0.08, (0, -1.62, 4.0), (0, 1, 0.12), lados=34, tubo=5)
    for l in LADOS:
        o.caixa("Escuro", (0.9, 1.5, 3.6), (l * 2.7, -2.1, 3.0), giro=(0, l * 6, 0), chanfro=0.2)
        o.caixa("Luz", (0.3, 0.14, 1.4), (l * 2.72, -1.3, 3.1), giro=(0, l * 6, 0), chanfro=0.03)
    # Barriga em degraus, com um canhão pendurado.
    for i, (r, alto) in enumerate(((3.9, 1.0), (2.9, 1.0), (1.9, 1.0))):
        o.cilindro("Escuro", r * 0.88, alto, (0, 0, -0.8 - i * 0.95), r2=r, lados=30, chanfro=0.14)
        o.anel("Metal", r * 0.96, 0.1, (0, 0, -0.55 - i * 0.95), lados=34, tubo=5)
    o.esfera("Metal", (1.2, 1.2, 1.2), (0, 0.2, -3.8), lados=20)
    o.caixa("Escuro", (2.0, 3.0, 1.6), (0, 1.2, -4.4), chanfro=0.3, afinar=(0.8, 0.9))
    o.cilindro("Escuro", 0.75, 2.6, (0, 3.2, -4.4), (0, 1, 0), lados=20)
    for i in range(3):
        o.anel("Luz", 0.8, 0.1, (0, 2.6 + i * 0.6, -4.4), (0, 1, 0), lados=22, tubo=5)
    o.farol((0, 4.6, -4.4), 1.05, fundo=0.9, garras=6)
    for l in LADOS:
        o.haste("Metal", (l * 0.9, 0.2, -4.8), (l * 1.8, -0.8, -6.4), 0.35, 0.05, lados=6)
    o.cabeca((0, 0.4, 3.9), 1.25, "fenda", listras=5, gola=False)
    coroa(o, (0, 0.2, 3.9), 1.25)
    return o


def tita():
    o = Ovni("Tita")
    # Peito largo com um núcleo.
    o.caixa("Escuro", (6.4, 3.4, 2.6), (0, 0, 1.7), chanfro=0.6, afinar=(0.85, 0.85))
    o.caixa("Escuro", (4.0, 2.8, 2.0), (0, 0, -0.2), chanfro=0.45, afinar=(1.25, 1.05))
    o.farol((0, 1.7, 1.5), 1.05, fundo=0.9, garras=6)
    for l in LADOS:
        o.caixa("Metal", (1.7, 0.35, 0.9), (l * 2.0, 1.6, 2.1), giro=(-8, 0, l * 10), chanfro=0.12)
        o.caixa("Luz", (1.1, 0.14, 0.18), (l * 2.0, 1.86, 2.1), giro=(-8, 0, l * 10), chanfro=0.03)
        o.caixa("Luz", (0.9, 0.14, 0.16), (l * 0.95, 1.5, -0.1), giro=(0, l * -20, 0), chanfro=0.03)
    o.caixa("Escuro", (3.4, 2.4, 1.1), (0, 0, -1.6), chanfro=0.3)
    o.caixa("Metal", (1.2, 0.4, 0.9), (0, 1.25, -1.6), chanfro=0.12)
    for l in LADOS:
        # Canhão redondo em cima do ombro.
        o.esfera("Escuro", (1.5, 1.5, 1.4), (l * 4.3, 0, 2.0), lados=20)
        o.caixa("Escuro", (1.0, 1.4, 1.2), (l * 4.6, -0.4, 3.4), chanfro=0.2)
        o.cilindro("Escuro", 1.2, 3.0, (l * 4.9, 0, 4.3), (0, 1, 0), lados=26, chanfro=0.2)
        o.anel("Metal", 1.2, 0.16, (l * 4.9, 1.45, 4.3), (0, 1, 0), lados=28, tubo=6)
        o.anel("Luz", 0.85, 0.14, (l * 4.9, 1.55, 4.3), (0, 1, 0), lados=26, tubo=5)
        o.farol((l * 4.9, -1.5, 4.3), 0.85, (0, -1, 0), fundo=0.7)
        # Braço com punho.
        o.haste("Escuro", (l * 4.7, 0, 1.6), (l * 5.7, 0, -0.4), 0.85, 0.7)
        o.cilindro("Metal", 0.8, 1.9, (l * 5.8, 0, -0.6), (1, 0, 0), lados=16)
        o.caixa("Escuro", (2.0, 2.0, 3.0), (l * 6.2, 0.7, -2.2), giro=(18, 0, 0), chanfro=0.35, afinar=(0.8, 0.8))
        for i in range(3):
            o.caixa("Luz", (0.14, 0.9, 0.18), (l * 7.18, 0.95 - i * 0.2, -2.9 + i * 0.75), giro=(18, 0, 0), chanfro=0.03)
            o.caixa("Luz", (0.8, 0.14, 0.16), (l * 6.2, 1.98 - i * 0.24, -2.6 + i * 0.7), giro=(18, 0, 0), chanfro=0.03)
        o.haste("Escuro", (l * 6.2, 0.9, -3.0), (l * 6.2, 1.4, -4.2), 0.55, lados=12)
        o.caixa("Metal", (1.5, 1.6, 1.0), (l * 6.2, 1.4, -4.2), giro=(18, 0, 0), chanfro=0.25)
        for i in range(3):
            x = l * 6.2 + (i - 1) * 0.55
            o.haste("Escuro", (x, 2.0, -4.4), (x, 2.7, -5.0), 0.27, 0.24, lados=8)
            o.haste("Metal", (x, 2.7, -5.0), (x, 2.4, -5.8), 0.24, 0.12, lados=8)
        # Perna grossa com pé de garras.
        o.esfera("Metal", (0.9, 0.9, 0.9), (l * 1.7, 0, -2.1), lados=16)
        o.haste("Escuro", (l * 1.7, 0, -2.1), (l * 2.2, 0.5, -4.4), 0.95, 0.8)
        o.cilindro("Metal", 0.75, 1.9, (l * 2.2, 0.5, -4.5), (1, 0, 0), lados=16)
        o.caixa("Escuro", (2.0, 2.0, 3.0), (l * 2.4, 0.2, -6.2), chanfro=0.35, afinar=(0.85, 0.85))
        for d in LADOS:
            o.caixa("Luz", (0.18, 0.14, 1.7), (l * 2.4 + d * 0.55, 1.18, -6.2), giro=(-5, 0, 0), chanfro=0.03)
        o.cilindro("Escuro", 1.1, 0.6, (l * 2.4, 0.2, -7.9), r2=0.9, lados=18)
        for c, s in volta(4, 45):
            joelho = (l * 2.4 + c * 1.5, 0.2 + s * 1.5, -7.7)
            o.haste("Metal", (l * 2.4 + c * 0.7, 0.2 + s * 0.7, -7.9), joelho, 0.3, 0.26, lados=8)
            o.haste("Metal", joelho, (l * 2.4 + c * 2.1, 0.2 + s * 2.1, -8.7), 0.26, 0.05, lados=8)
    # Mochila com dois motores.
    o.caixa("Escuro", (3.6, 1.6, 3.2), (0, -2.3, 1.4), chanfro=0.4, afinar=(0.85, 0.85))
    for l in LADOS:
        o.farol((l * 1.0, -3.0, 0.0), 0.8, (0, -0.4, -1), fundo=1.4)
    o.cabeca((0, 0.4, 4.6), 1.05, "olhos", listras=5)
    coroa(o, (0, 0.3, 4.6), 1.05, n=6)
    return o


def nave_mae():
    o = Ovni("NaveMae")
    # Casco oval enorme.
    o.esfera("Escuro", (9.3, 7.0, 2.3), (0, 0, 0), lados=44, aneis=16)
    for i, (c, s) in enumerate(volta(28)):
        if i % 7:
            giro = (0, 0, math.degrees(math.atan2(s * 9.3, c * 7.0)))
            o.caixa("Luz", (0.16, 0.6, 0.26), (c * 9.24, s * 6.95, 0), giro=giro, chanfro=0.03)
    for c, s in volta(12, 15):
        o.haste("Metal", (c * 4.0, s * 3.0, 2.1), (c * 8.0, s * 6.0, 1.2), 0.16, 0.1, lados=6)
    # Torre do meio.
    o.cilindro("Escuro", 3.6, 1.4, (0, 0, 2.2), r2=2.9, lados=34, chanfro=0.2)
    o.anel("Luz", 3.45, 0.12, (0, 0, 2.3), lados=40, tubo=5)
    o.anel("Metal", 3.0, 0.18, (0, 0, 2.9), lados=36, tubo=6)
    # Meia-lua com raios atrás da cabeça.
    for r, m, t in ((3.1, "Metal", 0.2), (2.75, "Luz", 0.09), (1.9, "Metal", 0.1)):
        o.anel(m, r, t, (0, -1.7, 4.0), (0, 1, 0), lados=44, tubo=5)
    for c, s in volta(18):
        o.haste("Metal", (c * 1.9, -1.7, 4.0 + s * 1.9), (c * 3.1, -1.7, 4.0 + s * 3.1), 0.08, lados=5)
    for l in LADOS:
        # Torres dos lados.
        o.haste("Metal", (l * 3.0, -0.6, 2.2), (l * 5.4, -0.8, 3.0), 0.3, lados=8)
        o.cilindro("Escuro", 1.0, 1.2, (l * 5.8, -0.8, 2.0), r2=0.75, lados=18)
        o.cilindro("Escuro", 0.85, 2.4, (l * 5.8, -0.8, 3.7), r2=1.2, lados=20, chanfro=0.15)
        o.anel("Luz", 1.12, 0.1, (l * 5.8, -0.8, 4.2), lados=24, tubo=5)
        o.cilindro("Escuro", 1.2, 0.8, (l * 5.8, -0.8, 5.2), r2=0.7, lados=20)
        for i in range(3):
            o.haste("Metal", (l * 5.8 + (i - 1) * 0.4, -0.8, 5.5), (l * 5.8 + (i - 1) * 0.5, -0.8, 6.9 - i * 0.4), 0.1, 0.03, lados=5)
        # Canhões na frente e motores atrás.
        o.farol((l * 3.6, 6.4, 0.1), 1.05, (l * 0.25, 1, 0), fundo=2.0, garras=5)
        o.farol((l * 6.6, 5.0, -0.1), 0.8, (l * 0.5, 1, 0), fundo=1.8)
        o.farol((l * 3.4, -5.8, 0.1), 1.15, (0, -1, 0), fundo=1.8)
        # Blocos pendurados, como prédios de cabeça para baixo.
        for i in range(4):
            fundo = 2.8 - abs(i - 1) * 0.7
            x, y = l * (4.4 + (i % 2) * 1.2), 1.4 - i * 1.0
            o.caixa("Escuro", (0.9, 0.9, fundo), (x, y, -1.4 - fundo / 2), giro=(180, 0, 0), chanfro=0.15, afinar=(0.5, 0.5))
            o.caixa("Luz", (0.26, 0.12, 0.16), (x, y + 0.44, -2.0), chanfro=0.02)
    o.farol((0, 7.4, 0.0), 1.3, fundo=1.4, garras=8)
    # Coluna de baixo, com janelas e o raio da bomba.
    for i, (r, z) in enumerate(((3.2, -2.3), (2.7, -3.2), (2.2, -4.1))):
        o.cilindro("Escuro", r * 0.9, 1.0, (0, 0, z), r2=r, lados=32, chanfro=0.14)
        o.anel("Metal", r, 0.13, (0, 0, z + 0.35), lados=36, tubo=5)
        for j, (c, s) in enumerate(volta(14 - i * 2)):
            giro = (0, 0, 360 * j / (14 - i * 2))
            o.caixa("Luz", (0.14, 0.3, 0.36), (c * r * 0.96, s * r * 0.96, z - 0.08), giro=giro, chanfro=0.02)
    o.farol((0, 0, -5.2), 1.7, (0, 0, -1), fundo=1.4, garras=8)
    o.cabeca((0, 0.6, 4.2), 1.2, "mascara", listras=5)
    return o


TODOS = [general, tita, nave_mae]
