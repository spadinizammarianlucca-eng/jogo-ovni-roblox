# OVNIs realistas, primeiro grupo (M15). Desenho nosso.

import math

from realista import Nave, curva

LADOS = (-1, 1)
G = math.radians


def recruta():
    o = Nave("Recruta", 4)
    cima = [(0, 1.5), (2.2, 1.35), (3.6, 0.95), (5.2, 0.45), (6.7, 0.0)]
    baixo = [(0, -1.75), (2.0, -1.6), (3.6, -1.15), (5.2, -0.65), (6.7, -0.25)]
    # Miolo mecânico, que aparece entre as placas.
    o.torno("Escuro", [(r, curva(cima, r) - 0.22) for r in (0.01, 1.5, 2.6, 3.6, 4.6, 5.6, 6.5)] + [(r, curva(baixo, r) + 0.22) for r in (6.5, 5.6, 4.6, 3.6, 2.6, 1.5, 0.01)])
    # Blindagem de cima em três voltas desencontradas.
    o.cinta(cima, 10, 2.55, 3.85, ("Metal", "Escuro"), G(18), grosso=0.2)
    o.cinta(cima, 14, 3.98, 5.45, ("Escuro",), 0, grosso=0.18, pular=(3, 10), corte=0.02)
    o.cinta(cima, 18, 5.58, 6.62, ("Escuro", "Escuro", "Metal"), G(5), grosso=0.14, corte=0.03)
    # Luz que escapa entre as voltas de placas.
    for r, casco in ((3.92, cima), (5.51, cima), (5.26, baixo)):
        o.anel("Luz", r, 0.07, (0, 0, curva(casco, r) + (0.08 if casco is cima else -0.08)), lados=60, tubo=5)
    # Nos vãos sem placa, a máquina aparece.
    for i in (3, 10):
        a = 2 * math.pi * i / 14
        o.miudezas(cima, 22, 4.1, 5.35, a + 0.06, a + 0.39, alto=0.4)
        for k in range(3):
            r = 4.25 + k * 0.42
            pts = [(r * math.cos(a + t), r * math.sin(a + t), curva(cima, r) + 0.14) for t in (0.03, 0.15, 0.28, 0.42)]
            o.cano("Metal", pts, 0.08)
    # Borda com luz embutida.
    o.torno("Metal", [(6.5, 0.12), (6.95, 0.02), (7.0, -0.06), (6.72, -0.08)], lados=72)
    o.torno("Metal", [(6.72, -0.2), (7.0, -0.22), (6.95, -0.32), (6.5, -0.42)], lados=72)
    o.torno("Luz", [(6.7, -0.07), (6.76, -0.14), (6.7, -0.21)], lados=72)
    for i in range(18):
        a = 2 * math.pi * i / 18
        o.caixa("Escuro", (0.34, 0.5, 0.42), (6.82 * math.cos(a), 6.82 * math.sin(a), -0.14), giro=(0, 0, math.degrees(a)), chanfro=0.06)
    # Blindagem de baixo e o reator.
    o.cinta(baixo, 12, 3.7, 5.2, ("Escuro", "Metal", "Escuro"), G(15), baixo=True, grosso=0.18)
    o.cinta(baixo, 16, 5.32, 6.6, ("Escuro",), 0, baixo=True, grosso=0.14, corte=0.03)
    o.motor((0, 0, -2.35), 2.5, (0, 0, -1), fundo=1.2, petalas=18)
    o.miudezas(baixo, 34, 2.9, 3.6, baixo=True)
    # Cabine: gola blindada, encosto e o piloto.
    o.torno("Escuro", [(1.3, 1.0), (2.5, 1.2), (2.42, 1.75), (2.1, 2.1), (1.8, 2.12), (1.7, 1.75), (1.3, 1.6)], (0, 0.2, 0), lados=48)
    o.torno("Metal", [(2.12, 2.08), (2.08, 2.2), (1.84, 2.22), (1.8, 2.1)], (0, 0.2, 0), lados=48)
    for i in range(12):
        a = 2 * math.pi * (i + 0.5) / 12
        o.caixa("Metal", (0.16, 0.42, 0.5), (2.42 * math.cos(a), 0.2 + 2.42 * math.sin(a), 1.62), giro=(0, 0, math.degrees(a)), chanfro=0.04)
    o.caixa("Escuro", (2.5, 0.9, 2.6), (0, -1.95, 2.5), giro=(10, 0, 0), chanfro=0.35, afinar=(0.62, 0.7))
    for l in LADOS:
        o.caixa("Metal", (0.34, 1.0, 2.1), (l * 1.22, -1.95, 2.5), giro=(10, l * -10, 0), chanfro=0.12, afinar=(0.8, 0.6))
        o.cano("Escuro", [(l * 0.7, -2.5, 3.2), (l * 0.9, -3.1, 2.7), (l * 1.1, -3.3, 1.8), (l * 1.2, -3.2, 1.0)], 0.15)
    o.piloto((0, 0.35, 3.05), 1.12)
    for l in LADOS:
        # Canhões na frente, presos em berços.
        o.caixa("Escuro", (1.5, 2.4, 1.0), (l * 3.35, 3.0, 0.75), giro=(-4, 0, 0), chanfro=0.22, afinar=(0.75, 0.8))
        o.caixa("Luz", (0.14, 0.9, 0.12), (l * 3.35, 2.8, 1.38), giro=(-4, 0, 0), chanfro=0.03)
        o.caixa("Metal", (0.9, 1.4, 0.2), (l * 3.35, 2.8, 1.28), giro=(-4, 0, 0), chanfro=0.06)
        o.canhao((l * 3.35, 4.0, 0.62), 4.3, 0.27)
        o.cano("Metal", [(l * 2.6, 2.2, 1.35), (l * 2.5, 3.2, 1.2), (l * 2.75, 4.0, 0.75)], 0.09)
        o.cano("Escuro", [(l * 2.45, 1.8, 1.4), (l * 2.25, 3.0, 1.2), (l * 2.6, 4.2, 0.5)], 0.11)
        # Turbinas atrás.
        o.caixa("Escuro", (1.7, 2.6, 1.0), (l * 3.3, -3.6, 0.95), giro=(3, 0, l * 6), chanfro=0.25, afinar=(0.8, 0.85))
        o.motor((l * 3.45, -5.6, 1.0), 0.95, (l * 0.08, -1, 0.02), fundo=2.2, petalas=14)
        for k in range(4):
            o.caixa("Metal", (0.9, 0.12, 0.1), (l * 3.3, -2.9 - k * 0.3, 1.47), giro=(3, 0, l * 6), chanfro=0.02)
        # Aletas e antenas.
        o.caixa("Escuro", (0.16, 1.9, 1.5), (l * 4.55, -4.3, 1.35), giro=(-28, l * 20, 0), chanfro=0.05, afinar=(0.7, 0.45))
        o.haste("Metal", (l * 0.75, -2.4, 3.5), (l * 1.0, -2.9, 5.6), 0.06, 0.02, lados=6)
        # Trem de pouso recolhido.
        o.haste("Escuro", (l * 3.4, 1.8, -1.0), (l * 4.3, 2.5, -2.4), 0.26, 0.2)
        o.haste("Metal", (l * 3.0, 1.5, -1.2), (l * 4.0, 2.25, -1.9), 0.11)
        o.caixa("Metal", (0.8, 1.0, 0.2), (l * 4.35, 2.55, -2.5), giro=(0, 0, l * -30), chanfro=0.07)
        o.haste("Escuro", (l * 2.8, -2.6, -1.0), (l * 3.6, -3.6, -2.4), 0.26, 0.2)
        o.caixa("Metal", (0.8, 1.0, 0.2), (l * 3.65, -3.65, -2.5), giro=(0, 0, l * 30), chanfro=0.07)
    return o


TODOS = [recruta]
