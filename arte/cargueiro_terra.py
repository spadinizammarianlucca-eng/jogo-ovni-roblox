# O cargueiro da União da Terra (M27). Desenho nosso.
# Caminhão do espaço: cabine na frente, um hangar de cada lado, contêineres presos embaixo e quatro hélices.
# No jogo ela aparece umas oito vezes maior, então os detalhes são pequenos.
# O teto dos hangares fica livre: os portões que abrem são desenhados pelo jogo (Shared/Efeitos/Cargueiro).

from detalhados0 import LADOS, faca, torre
from realista import Nave as Ovni
from terra import antena, entrada, helice


def transportador():
    o = Ovni("Transportador")
    # Espinha central.
    o.fuselagem([(-8.6, 1.5, 1.1, 1.1, 0.5), (-6.0, 2.1, 1.5, 1.5, 0.45), (4.4, 2.1, 1.5, 1.5, 0.45), (6.4, 1.8, 1.4, 1.5, 0.5)], alvo=2.4)
    # Cabine, com um para-brisa largo.
    o.caixa("Escuro", (3.9, 3.6, 2.2), (0, 7.4, -0.3), chanfro=0.35, afinar=(0.94, 0.95))
    o.caixa("Escuro", (3.5, 3.0, 1.5), (0, 6.9, 1.35), chanfro=0.35, afinar=(0.84, 0.72))
    o.caixa("Luz", (2.8, 0.2, 0.8), (0, 8.42, 1.4), giro=(0.3, 0, 0), chanfro=0.04)
    for x in (-0.5, 0.5):
        o.caixa("Metal", (0.1, 0.2, 0.9), (x, 8.5, 1.4), giro=(0.3, 0, 0), chanfro=0.02)
    o.caixa("Metal", (3.3, 0.7, 0.2), (0, 8.35, 2.0), chanfro=0.06)
    o.caixa("Metal", (4.2, 0.4, 0.5), (0, 9.25, -0.95), chanfro=0.1)
    for l in LADOS:
        o.caixa("Luz", (0.14, 1.5, 0.5), (l * 1.62, 7.0, 1.45), chanfro=0.03)
        o.caixa("Luz", (0.75, 0.16, 0.34), (l * 1.35, 9.22, 0.1), chanfro=0.04)
        antena(o, (l * 1.2, 6.0, 2.0), 1.6)
        faca(o, (l * 1.9, 8.2, -0.9), (l * 0.5, 1, 0), (0, 0, 1), 2.0, 0.9, "Metal", 0.2, 0)
    # Canhão do meio, embaixo da cabine.
    o.canhao((0, 8.0, -1.75), 3.2, 0.4)
    o.caixa("Escuro", (1.7, 3.0, 0.9), (0, 7.0, -1.75), chanfro=0.2)
    # Ponte de comando, atrás, com radar.
    o.caixa("Escuro", (2.6, 3.4, 1.4), (0, -5.2, 2.0), chanfro=0.25, afinar=(0.88, 0.88))
    o.caixa("Escuro", (3.3, 2.0, 0.9), (0, -4.9, 3.1), chanfro=0.2, afinar=(0.9, 0.85))
    o.caixa("Luz", (2.7, 0.12, 0.3), (0, -3.92, 3.18), chanfro=0.03)
    o.haste("Escuro", (0, -5.3, 3.4), (0, -5.3, 4.8), 0.26, 0.16, lados=10)
    o.caixa("Metal", (2.6, 0.18, 0.6), (0, -5.1, 4.8), giro=(0.2, 0, 0.35), chanfro=0.05)
    antena(o, (0.9, -5.8, 3.5), 1.5)
    # Guindaste deitado no meio do convés.
    o.haste("Metal", (0, -2.6, 1.9), (0, 3.6, 2.2), 0.2, 0.15, lados=8)
    for y in (-2.6, 0.4, 3.4):
        o.caixa("Escuro", (0.9, 0.7, 0.8), (0, y, 1.75), chanfro=0.1)
    for l in LADOS:
        # Hangar: teto plano em z = 2,5, onde fica o portão.
        o.caixa("Escuro", (4.6, 10.6, 3.3), (l * 4.9, 0.6, 0.85), chanfro=0.3)
        o.caixa("Metal", (4.75, 0.45, 3.45), (l * 4.9, 4.9, 0.85), chanfro=0.12)
        o.caixa("Metal", (4.75, 0.45, 3.45), (l * 4.9, -3.7, 0.85), chanfro=0.12)
        entrada(o, (l * 4.9, 6.2, 1.2), (3.2, 1.0, 1.5))
        # Marcas de luz na parede de fora.
        o.caixa("Luz", (0.12, 7.4, 0.16), (l * 7.24, 0.6, 1.9), chanfro=0.03)
        for i in range(5):
            o.caixa("Metal", (0.22, 0.5, 2.0), (l * 7.22, 3.6 - i * 1.5, 0.5), chanfro=0.06)
        # Canhões do lado, embaixo das entradas de ar.
        o.canhao((l * 4.9, 5.6, -0.3), 2.8, 0.34)
        # Contêineres presos por garras: é o que se vê de baixo.
        for i, y in enumerate((3.7, 0.6, -2.5)):
            o.caixa("Metal" if i == 1 else "Escuro", (3.5, 2.7, 1.7), (l * 4.9, y, -1.75), chanfro=0.1)
            for j in range(4):
                o.caixa("Escuro" if i == 1 else "Metal", (0.12, 0.3, 1.4), (l * 6.67, y - 0.9 + j * 0.6, -1.75), chanfro=0.03)
            for x in (-1.4, 1.4):
                o.caixa("Metal", (0.3, 1.0, 2.1), (l * 4.9 + x * 1.27, y, -1.5), chanfro=0.07)
            o.caixa("Luz", (1.2, 0.2, 0.08), (l * 4.9, y + 0.8, -2.62), chanfro=0.02)
        # Hélices de sustentação, em braços para fora.
        for y in (4.4, -3.6):
            o.asa((l * 6.8, y, 0.4), (l * 8.4, y, 0.5), (2.2, 1.5), (0.8, 0.5))
            helice(o, (l * 10.0, y, 0.5), 1.8, 5, 0.3 * l + y)
        # Motores.
        o.motor((l * 3.9, -6.2, 0.9), 1.0, (0, -1, 0), fundo=1.7, petalas=10)
        o.motor((l * 5.95, -6.2, 0.9), 1.0, (0, -1, 0), fundo=1.7, petalas=10)
        o.motor((l * 0.85, -9.6, 0), 0.8, (0, -1, 0), fundo=1.4, petalas=10)
        o.cano("Escuro", [(l * 1.6, -6.6, 1.0), (l * 2.6, -7.0, 1.4), (l * 3.6, -5.6, 1.6)], 0.2)
        o.asa((l * 7.0, -4.6, 1.8), (l * 7.9, -6.4, 4.6), (2.2, 1.0), (0.34, 0.12), luz=True)
        # Torretas de enfeite.
        torre(o, (l * 1.25, 3.9, 1.45), 0.6)
        torre(o, (l * 1.25, -2.4, 1.45), 0.6)
        o.farol((l * 1.1, 2.2, -1.6), 0.65, (0, 0, -1), fundo=0.8)
        o.farol((l * 1.1, -4.4, -1.6), 0.65, (0, 0, -1), fundo=0.8)
    return o


TODOS = [transportador]
