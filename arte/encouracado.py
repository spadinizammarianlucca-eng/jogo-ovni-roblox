# A nave-mãe da União da Terra (M24). Desenho nosso.
# Couraçado voador: casco central com um canhão enorme na proa, dois cascos do lado, ponte alta e torretas.
# No jogo ela aparece umas dez vezes maior, então os detalhes são pequenos.

from detalhados0 import LADOS, faca, torre
from detalhados1 import casulo
from realista import Nave as Ovni
from terra import antena, helice


def encouracado():
    o = Ovni("Encouracado")
    # Casco central.
    o.fuselagem([(-10.5, 1.7, 0.9, 1.0, 0.6), (-7.5, 2.5, 1.2, 1.8, 0.55), (1.0, 2.4, 1.2, 1.9, 0.55), (6.5, 1.7, 1.0, 1.4, 0.65), (9.4, 1.0, 0.8, 0.9, 0.8)], alvo=2.5)
    # Canhão da proa: é dele que sai o laser gigante.
    o.canhao((0, 9.2, -0.05), 4.4, 0.62)
    for l in LADOS:
        faca(o, (l * 1.0, 8.6, -0.1), (l * 0.1, 1, 0), (0, 0, 1), 3.6, 1.7, "Metal", 0.4, 0)
        o.haste("Luz", (l * 1.3, 8.9, -0.1), (l * 1.42, 11.2, -0.1), 0.09, lados=6)
    faca(o, (0, 6.2, -1.3), (0, 1, 0.05), (0, 0, 1), 4.6, 1.9, "Metal", 0.5, 0)
    # Convés, em dois degraus.
    o.caixa("Escuro", (4.2, 12.0, 0.6), (0, -2.0, 1.35), chanfro=0.2, afinar=(0.9, 0.97))
    o.caixa("Escuro", (3.2, 6.6, 0.7), (0, -4.2, 1.95), chanfro=0.2, afinar=(0.88, 0.94))
    for l in LADOS:
        for i in range(8):
            o.caixa("Luz", (0.1, 0.55, 0.12), (l * 1.98, 3.2 - i * 1.45, 1.6), chanfro=0.02)
    # Ponte de comando.
    o.caixa("Escuro", (2.3, 3.4, 1.5), (0, -4.6, 3.0), chanfro=0.3, afinar=(0.86, 0.86))
    o.caixa("Escuro", (2.9, 2.2, 0.9), (0, -4.4, 4.1), chanfro=0.22, afinar=(0.9, 0.85))
    o.caixa("Luz", (2.4, 0.12, 0.3), (0, -3.32, 4.2), chanfro=0.03)
    for l in LADOS:
        o.caixa("Luz", (0.1, 1.5, 0.26), (l * 1.42, -4.4, 4.2), chanfro=0.03)
        o.caixa("Escuro", (0.8, 1.2, 0.35), (l * 1.8, -4.2, 3.7), chanfro=0.1)
        antena(o, (l * 0.95, -5.2, 4.5), 1.7)
    o.caixa("Escuro", (1.5, 1.6, 0.8), (0, -4.7, 4.9), chanfro=0.2, afinar=(0.75, 0.8))
    o.haste("Escuro", (0, -4.8, 5.2), (0, -4.8, 7.0), 0.28, 0.14, lados=10)
    o.caixa("Metal", (2.9, 0.2, 0.6), (0, -4.6, 6.2), giro=(-10, 0, 20), chanfro=0.08)
    antena(o, (0, -4.8, 6.9), 1.3)
    for i in range(2):
        o.farol((0, -7.1 - i * 0.95, 2.5 - i * 0.25), 0.42, (0, -0.35, 1), fundo=0.9)
    # Torretas em fila, na frente e atrás.
    torre(o, (0, 5.6, 1.15), 1.0)
    torre(o, (0, 2.7, 1.65), 1.15)
    torre(o, (0, 0.2, 2.3), 0.95)
    for l in LADOS:
        # Braços grossos até os cascos do lado.
        for y in (2.2, -5.2):
            o.asa((l * 2.0, y, -0.4), (l * 5.4, y, -0.7), (3.0, 2.6), (1.1, 0.9))
        o.fuselagem([(-8.6, 0.8, 0.7, 0.7, 0.7), (-5.5, 1.15, 0.9, 1.1, 0.6), (2.2, 1.1, 0.9, 1.1, 0.6), (5.4, 0.7, 0.7, 0.7, 0.8), (8.0, 0.1, 0.2, 0.1, 1)], pos=(l * 6.4, 0, -0.8), alvo=2.5, lados=18)
        o.motor((l * 6.4, -9.0, -0.8), 0.85, (0, -1, 0), fundo=1.4, petalas=10)
        o.haste("Luz", (l * 7.56, -4.8, -0.6), (l * 7.52, 1.8, -0.6), 0.09, lados=6)
        torre(o, (l * 6.4, 2.6, 0.15), 0.8)
        torre(o, (l * 6.4, -5.4, 0.15), 0.8)
        casulo(o, (l * 6.4, -1.3, 0.85), 0.8)
        # Hélices de sustentação entre os cascos.
        helice(o, (l * 4.1, -1.6, -0.6), 1.75, 5, 0.2 * l)
        o.motor((l * 1.15, -10.6, 0), 1.0, (0, -1, 0), fundo=1.6, petalas=10)
        o.asa((l * 6.4, -6.6, 0.1), (l * 7.2, -8.4, 2.9), (2.3, 1.0), (0.32, 0.12), luz=True)
        # Canhões na lateral do casco central.

        o.canhao((l * 2.5, 5.2, -0.35), 2.4, 0.15)
        o.cano("Escuro", [(l * 1.9, -7.0, 1.3), (l * 2.7, -8.0, 0.7), (l * 1.9, -9.6, 0.4)], 0.2)
        # Portas dos hangares.
        for y in (0.4, -2.6):
            o.caixa("Metal", (0.16, 1.7, 1.0), (l * 2.42, y, -0.9), chanfro=0.06)
            o.caixa("Luz", (0.14, 1.3, 0.12), (l * 2.52, y, -0.3), chanfro=0.02)
        o.farol((l * 1.2, -6.0, -1.8), 0.7, (0, 0, -1), fundo=0.8)
        o.farol((l * 1.0, 3.6, -1.8), 0.6, (0, 0, -1), fundo=0.8)
    return o


TODOS = [encouracado]
