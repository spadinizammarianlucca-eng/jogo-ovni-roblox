# Os 11 OVNIs sem listra, versão detalhada (M18). Desenho nosso.
# Cada um parte do modelo da M15 (grupo0.py) e ganha armas, lâminas, cabos e um capacete próprio.

import math

from mathutils import Matrix, Vector

import grupo0
from exclusivos import corpo, curva3, lamina

LADOS = (-1, 1)


# ---- peças ----


def faca(o, p, rumo, lado, comprido, largo, mat="Metal", grosso=0.24, curva=0.15):
    """Lâmina que nasce em p e aponta para rumo; a largura vai na direção de lado."""
    y = Vector(rumo).normalized()
    x = Vector(lado)
    x = (x - y * x.dot(y)).normalized()
    m = Matrix((x, y, x.cross(y))).transposed().to_4x4()
    m.translation = Vector(p)
    w, c = largo / 2, comprido
    lamina(o, mat, [(-w, 0), (-w * 0.8, c * 0.45), (w * 2 * curva, c), (w * 0.95, c * 0.4), (w, 0)], grosso, m)


def missil(o, p, d, comprido, r):
    """Míssil com ogiva, aletas e bocal aceso. p é o meio."""
    p, d = Vector(p), Vector(d).normalized()
    m = comprido / 2
    o.torno("Metal", [(0, -m), (r * 0.7, -m), (r, -m * 0.8), (r, m * 0.45), (r * 0.7, m * 0.75), (r * 0.25, m * 0.97), (0, m)], p, d, 12)
    o.anel("Luz", r * 1.02, r * 0.12, p + d * m * 0.35, d, lados=12)
    o.cilindro("Luz", r * 0.55, 0.06, p - d * (m + 0.02), d, lados=10, chanfro=0)
    base = o._virar(d)
    for i in range(4):
        a = math.pi / 4 + math.pi / 2 * i
        f = base @ Vector((math.cos(a), math.sin(a), 0))
        faca(o, p - d * m * 0.75 + f * r * 0.8, f - d * 0.4, d, r * 1.6, m * 0.4, "Escuro", 0.08)


def cinto(o, pontos, n, tam=0.34):
    """Fita de munição que passa pelos pontos."""
    for i in range(n):
        t = i / (n - 1)
        c = curva3(pontos, t)
        d = (curva3(pontos, min(t + 0.03, 1)) - curva3(pontos, max(t - 0.03, 0))).normalized()
        lado = d.cross(Vector((0, 1, 0)))
        lado = lado.normalized() if lado.length > 0.1 else Vector((1, 0, 0))
        o.haste("Metal", c - Vector((0, tam * 1.4, 0)), c + Vector((0, tam * 1.1, 0)), tam * 0.34, tam * 0.2, lados=6)


def torre(o, p, s=1.0, d=(0, 1, 0.05)):
    """Torreta pequena com dois canos."""
    p, d = Vector(p), Vector(d).normalized()
    o.cilindro("Escuro", 0.75 * s, 0.35 * s, p, lados=16, chanfro=0.06)
    o.anel("Metal", 0.74 * s, 0.07 * s, p + Vector((0, 0, 0.16 * s)), lados=18, tubo=5)
    o.caixa("Escuro", (1.15 * s, 1.3 * s, 0.7 * s), p + Vector((0, 0, 0.5 * s)), chanfro=0.18 * s, afinar=(0.7, 0.75))
    o.caixa("Luz", (0.5 * s, 0.08, 0.1 * s), p + Vector((0, 0.6 * s, 0.62 * s)), chanfro=0.02)
    for l in LADOS:
        a = p + Vector((l * 0.3 * s, 0.4 * s, 0.48 * s))
        o.haste("Escuro", a, a + d * 0.9 * s, 0.17 * s, lados=10)
        o.haste("Metal", a + d * 0.9 * s, a + d * 2.0 * s, 0.1 * s, lados=8)
        o.cilindro("Escuro", 0.15 * s, 0.28 * s, a + d * 2.0 * s, d, lados=10, chanfro=0.03)


def pistao(o, a, b, r):
    a, b = Vector(a), Vector(b)
    o.haste("Escuro", a, a.lerp(b, 0.55), r, lados=10)
    o.haste("Metal", a.lerp(b, 0.5), b, r * 0.6, lados=8)
    o.anel("Metal", r, r * 0.25, a.lerp(b, 0.55), b - a, lados=12, tubo=5)


def elmo(o, pos, s, tipo):
    """Enfeite do capacete, para cada piloto ser diferente. pos e s são os mesmos da cabeça."""
    x, y, z = pos

    def p(a, b, c):
        return Vector((x + a * s, y + b * s, z + c * s))

    # Protetores de bochecha, em todos.
    for l in LADOS:
        faca(o, p(l * 0.98, -0.1, 0.35), (l * 0.05, 0.75, -0.85), (0, 1, 0.8), 1.25 * s, 0.6 * s, "Escuro", 0.16 * s)
    if tipo == "crista":
        for i in range(7):
            a = math.radians(48 + i * 19)
            d = Vector((0, math.cos(a), math.sin(a)))
            alto = (0.55 + 0.75 * math.sin(math.pi * (i + 1) / 8)) * s
            faca(o, p(0, -0.3, 0.25) + d * 1.0 * s, d + Vector((0, -0.45, 0)), (0, -math.sin(a), math.cos(a)), alto, 0.5 * s, "Metal", 0.2 * s)
    elif tipo == "chifres":
        for l in LADOS:
            corpo(o, [p(l * 0.75, 0, 0.8), p(l * 1.55, 0, 1.15), p(l * 1.75, 0.35, 1.95), p(l * 1.35, 0.7, 2.6)], [0.27 * s, 0.24 * s, 0.15 * s, 0.02], passos=10, lados=8, mat="Metal", chapas=False)
            o.anel("Escuro", 0.29 * s, 0.07 * s, p(l * 0.9, 0, 0.88), (l * 1, 0, 0.4), lados=12, tubo=5)
    elif tipo == "aletas":
        for l in LADOS:
            for i in range(3):
                faca(o, p(l * (0.95 - i * 0.12), -0.4 - i * 0.18, 0.35 + i * 0.36), (l * 0.42, -1, 0.5 + i * 0.25), (0, 0.4, 1), (1.7 - i * 0.2) * s, 0.42 * s, "Metal", 0.12 * s)
    elif tipo == "viseira":
        for l in LADOS:
            faca(o, p(l * 0.08, 1.0, 0.62), (l * 1, -0.42, 0.62), (0, 0.5, 1), 1.75 * s, 0.46 * s, "Metal", 0.16 * s)
        faca(o, p(0, 0.7, 0.85), (0, 0.1, 1), (1, 0, 0), 1.0 * s, 0.4 * s, "Metal", 0.16 * s, 0)
    elif tipo == "antenas":
        for l in LADOS:
            o.cilindro("Escuro", 0.3 * s, 0.4 * s, p(l * 1.12, -0.2, 0.3), (1, 0, 0), lados=12, chanfro=0.05)
            for i in range(3):
                o.haste("Metal", p(l * 1.2, -0.25 - i * 0.16, 0.4), p(l * (1.5 + i * 0.2), -0.6 - i * 0.3, 2.3 - i * 0.45), 0.07 * s, 0.02, lados=5)
        o.cilindro("Luz", 0.16 * s, 0.1, p(0, 0.62, 1.0), (0, 1, 0.7), lados=10, chanfro=0)


# ---- os 11 ----


def recruta():
    o = grupo0.recruta()
    elmo(o, (0, 0.35, 3.05), 1.12, "aletas")
    # Proa em cunha e lâminas na borda de trás.
    faca(o, (0, 6.6, -0.1), (0, 1, -0.05), (1, 0, 0), 2.9, 2.3, "Metal", 0.5, 0)
    for l in LADOS:
        faca(o, (l * 1.3, 6.5, -0.12), (l * 0.25, 1, -0.05), (1, 0, 0), 1.7, 0.8, "Metal", 0.3, l * 0.15)
        for i in range(4):
            a = math.radians(-8 - i * 17)
            c, s = l * math.cos(a), math.sin(a)
            faca(o, (c * 6.8, s * 6.8, -0.12), (c, s - 0.55, 0), (-s, c, 0), 2.6 - i * 0.25, 1.1, "Metal", 0.24, 0)
        missil(o, (l * 5.2, 1.0, -1.35), (0, 1, 0), 3.6, 0.32)
        o.haste("Metal", (l * 5.2, 1.0, -0.4), (l * 5.2, 1.0, -1.1), 0.14, lados=6)
    return o


def artilheiro():
    o = grupo0.artilheiro()
    elmo(o, (0, 0.1, 1.8), 1.05, "viseira")
    o.motor((0, 0, -2.6), 1.9, (0, 0, -1), fundo=1.3, petalas=14)
    for l in LADOS:
        # Escudos por cima das metralhadoras e fita de munição.
        o.caixa("Escuro", (2.5, 2.9, 0.35), (l * 6.5, 0.7, 1.35), giro=(6, l * 20, 0), chanfro=0.12, afinar=(0.8, 0.8))
        o.caixa("Metal", (0.3, 2.3, 0.3), (l * 7.45, 0.7, 1.05), giro=(6, l * 20, 0), chanfro=0.06)
        for i in range(3):
            faca(o, (l * 7.5, 1.7 - i * 0.9, 1.0), (l * 1, -0.6, 0.3), (0, 1, 0), 1.3, 0.55)
        cinto(o, [(l * 1.6, -2.4, 1.3), (l * 3.2, -1.8, 2.5), (l * 4.9, -0.8, 1.9), (l * 5.7, 0.2, 0.5)], 15)
        # Caixa de mísseis ao lado da mochila.
        o.caixa("Escuro", (1.7, 2.2, 1.7), (l * 2.7, -3.3, 1.5), giro=(14, 0, 0), chanfro=0.2)
        for i in range(2):
            for j in range(2):
                q = (l * 2.7 + (i - 0.5) * 0.75, -2.1 + j * -0.19, 1.4 + j * 0.75)
                o.torno("Metal", [(0.32, -0.3), (0.32, 0.1), (0.25, 0.1), (0.22, -0.1)], q, (0, 1, 0.25), 12)
                o.torno("Luz", [(0.2, -0.1), (0.14, 0.25), (0, 0.42)], q, (0, 1, 0.25), 10)
    for i in range(5):
        a = math.radians(66 + i * 12)
        faca(o, (math.cos(a) * 5.5, math.sin(a) * 5.5, 0), (math.cos(a), math.sin(a), -0.15), (-math.sin(a), math.cos(a), 0), 1.9 - abs(i - 2) * 0.35, 0.9, "Metal", 0.26, 0)
    return o


def aranha():
    o = grupo0.aranha()
    elmo(o, (0, 0, 2.7), 0.9, "antenas")
    # Abdômen com ferrão, atrás.
    corpo(o, [(0, -1.8, -0.2), (0, -3.9, 0.3), (0, -6.0, 1.6), (0, -7.0, 3.8)], [1.3, 1.75, 1.2, 0.35], alvo=1.2, passos=18)
    faca(o, (0, -6.9, 3.6), (0, 0.35, 1), (0, 1, 0), 3.0, 0.8, "Metal", 0.4)
    for i in range(4):
        o.anel("Luz", 1.55 - i * 0.13, 0.07, curva3([(0, -1.8, -0.2), (0, -3.9, 0.3), (0, -6.0, 1.6), (0, -7.0, 3.8)], 0.3 + i * 0.12), (0, -1, 0.3 + i * 0.25), lados=24)
    for l in LADOS:
        # Presas em volta do canhão.
        corpo(o, [(l * 1.5, 1.9, -1.0), (l * 2.3, 3.2, -1.6), (l * 1.9, 4.7, -2.0), (l * 0.7, 5.6, -1.9)], [0.42, 0.38, 0.25, 0.03], passos=12, lados=8, mat="Metal", chapas=False)
        for i in range(3):
            q = (l * (1.15 + i * 0.42), 1.95 - i * 0.12, 1.75 - i * 0.12)
            o.cilindro("Escuro", 0.26, 0.4, q, (l * 0.3, 1, 0.2), lados=12, chanfro=0.04)
            o.cilindro("Luz", 0.17, 0.46, q, (l * 0.3, 1, 0.2), lados=10, chanfro=0)
        for f in LADOS:
            y = f * 1.7
            faca(o, (l * 4.6, y * 2.0, 2.2), (l * 0.75, f * 0.35, 1), (0, 1, 0), 1.9, 0.75)
            faca(o, (l * 6.0, y * 2.5, -0.7), (l * 1, f * 0.4, 0.45), (0, 1, 0), 1.4, 0.6)
            o.cano("Escuro", [(l * 1.9, y, 0.9), (l * 3.0, y * 1.5, 1.9), (l * 4.2, y * 1.9, 2.4)], 0.13)
        for i in range(4):
            o.caixa("Metal", (0.5, 0.34, 0.3), (l * 1.75, -2.0, 1.7 + i * 0.85), giro=(0, l * 10, 0), chanfro=0.06)
    return o


def estrela():
    o = grupo0.estrela()
    elmo(o, (0, 0, 2.3), 0.9, "crista")
    # Aro com luz que prende as pontas, e facas entre elas.
    o.anel("Escuro", 3.5, 0.34, (0, 0, 0.45), lados=48, achatar=0.7)
    o.anel("Luz", 3.5, 0.08, (0, 0, 0.75), lados=48)
    for i in range(12):
        a = math.radians(i * 30)
        c, s = math.cos(a), math.sin(a)
        longe = 3.6 if abs(c) > 0.4 else 2.1
        faca(o, (c * 3.7, s * 3.7, 0.4), (c, s, 0.1), (-s, c, 0), longe, 1.0, "Metal", 0.26, 0)
        b = math.radians(15 + i * 30)
        c, s = math.cos(b), math.sin(b)
        faca(o, (c * 3.6, s * 3.6, 0.7), (c * 0.7, s * 0.7, 1), (-s, c, 0), 1.2, 0.5, "Metal", 0.16, 0)
    # Ferrão de baixo e propulsores.
    for i, r in enumerate((1.5, 1.1, 0.7)):
        o.cilindro("Escuro", r * 0.75, 0.6, (0, 0, -1.7 - i * 0.6), r2=r, lados=22, chanfro=0.08)
        o.anel("Metal", r * 0.95, 0.07, (0, 0, -1.48 - i * 0.6), lados=22, tubo=5)
    for i in range(4):
        a = math.radians(45 + i * 90)
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 0.45, s * 0.45, -3.1), (c * 0.25, s * 0.25, -1), (c, s, 0), 2.2, 0.6, "Metal", 0.2)
    for l in LADOS:
        o.motor((l * 1.2, -2.7, -0.4), 0.62, (l * 0.25, -1, 0), fundo=1.2, petalas=10)
    return o


def vigia():
    o = grupo0.vigia()
    elmo(o, (0, 0.2, 2.5), 1.25, "antenas")
    # Tentáculos de cabo pendurados, em volta do holofote.
    for i in range(8):
        a = math.radians(22.5 + i * 45)
        c, s = math.cos(a), math.sin(a)
        k = 1 + 0.25 * (i % 2)
        pontos = [(c * 1.5, s * 1.5, -2.3), (c * 2.7 * k, s * 2.7 * k, -3.7), (c * 2.4 * k, s * 2.4 * k, -5.6), (c * 3.4 * k, s * 3.4 * k, -7.0 - 0.8 * (i % 2))]
        corpo(o, pontos, [0.34, 0.28, 0.2, 0.05], passos=12, lados=8, chapas=False)
        for t in (0.25, 0.45, 0.65, 0.82):
            q = curva3(pontos, t)
            o.anel("Metal", 0.3 - t * 0.14, 0.06, q, curva3(pontos, t + 0.04) - q, lados=10, tubo=5)
        faca(o, curva3(pontos, 0.97), Vector(pontos[3]) - Vector(pontos[2]), (0.3, 0.2, 1), 0.9, 0.34, "Metal", 0.12)
    # Dentes na borda, luzes e torretas.
    for i in range(24):
        a = math.radians(7.5 + i * 15)
        c, s = math.cos(a), math.sin(a)
        if i % 2:
            faca(o, (c * 5.6, s * 5.6, 0), (c, s, 0), (-s, c, 0), 1.0, 0.7, "Metal", 0.22, 0)
        else:
            o.caixa("Luz", (0.14, 0.5, 0.16), (c * 5.72, s * 5.72, 0), giro=(0, 0, math.degrees(a)), chanfro=0.03)
    for l in LADOS:
        torre(o, (l * 3.2, 2.7, 1.05), 0.8)
        pistao(o, (l * 3.0, -1.7, 1.0), (l * 3.5, -0.9, 2.5), 0.2)
        faca(o, (l * 3.6, -0.6, 4.3), (l * 0.4, -1, 0.7), (0, 1, 0), 1.8, 0.7)
    return o


def canhao():
    o = grupo0.canhao()
    elmo(o, (0, 0.0, 2.75), 1.1, "viseira")
    for l in LADOS:
        # Trilho, pistões de recuo e dentes na boca dos canhões.
        o.caixa("Escuro", (0.7, 4.6, 0.5), (l * 5.4, 0.9, 0.85), chanfro=0.12)
        for i in range(6):
            o.caixa("Metal", (0.9, 0.24, 0.3), (l * 5.4, -0.9 + i * 0.7, 1.1), chanfro=0.05)
        for d in LADOS:
            pistao(o, (l * 5.4 + d * 1.25, 0.4, -0.7), (l * 5.4 + d * 1.2, 4.7, -0.7), 0.22)
        for i in range(6):
            a = math.radians(30 + i * 60)
            c, s = math.cos(a), math.sin(a)
            faca(o, (l * 5.4 + c * 1.25, 5.9, -0.7 + s * 1.25), (c * 0.18, 1, s * 0.18), (-s, 0, c), 1.7, 0.7, "Metal", 0.2, 0)
        # Escudo inclinado do lado de fora e quilhas.
        o.caixa("Escuro", (0.35, 4.2, 2.3), (l * 7.25, -0.8, -0.9), giro=(0, l * 12, 0), chanfro=0.12, afinar=(1, 0.7))
        o.caixa("Luz", (0.12, 2.2, 0.14), (l * 7.45, -0.8, -0.6), giro=(0, l * 12, 0), chanfro=0.02)
        faca(o, (l * 5.4, -1.0, -2.0), (0, -0.5, -1), (0, 1, 0), 2.6, 1.8, "Metal", 0.26)
        faca(o, (l * 1.6, 3.4, -0.6), (l * 0.3, 1, -0.3), (1, 0, 0), 2.4, 0.8)
        o.cano("Escuro", [(l * 1.6, -2.4, 1.0), (l * 3.2, -2.6, 1.7), (l * 4.8, -2.4, 0.6)], 0.2)
    torre(o, (0, -2.7, 1.25), 1.05, (0, 1, 0.12))
    return o


def foguete():
    o = grupo0.foguete()
    elmo(o, (0, 0.6, 2.45), 0.98, "crista")
    # Bico com ponta e bigodes.
    o.haste("Metal", (0, 6.7, 0), (0, 9.3, -0.1), 0.17, 0.02, lados=8)
    for l in LADOS:
        o.asa((l * 0.7, 4.6, 0.1), (l * 2.9, 3.3, 0.5), (1.7, 0.6), (0.3, 0.1))
        # Mísseis grandes na ponta e debaixo das asas.
        missil(o, (l * 7.0, -1.2, -0.45), (0, 1, 0), 5.0, 0.42)
        o.haste("Escuro", (l * 7.0, -1.8, 0.45), (l * 7.0, -1.8, -0.2), 0.2, lados=8)
        missil(o, (l * 2.9, -1.4, -2.0), (0, 1, 0), 4.6, 0.38)
        o.haste("Escuro", (l * 2.7, -1.4, -0.4), (l * 2.9, -1.4, -1.8), 0.2, lados=8)
        for i in range(4):
            o.caixa("Metal", (1.0, 0.16, 0.14), (l * 1.2, -1.6 - i * 0.42, 1.12), giro=(0, l * 14, 0), chanfro=0.03)
            faca(o, (l * (3.0 + i * 1.3), -2.9 - i * 0.18, 0.35 + i * 0.05), (l * 0.2, -1, 0), (1, 0, 0), 1.0, 0.8, "Metal", 0.14, 0)
        o.cano("Escuro", [(l * 0.9, -0.4, 1.2), (l * 1.8, -1.6, 1.3), (l * 1.4, -3.8, 1.0)], 0.15)
        o.cano("Metal", [(l * 0.6, -0.8, 1.35), (l * 1.3, -2.0, 1.4), (l * 1.0, -4.2, 1.0)], 0.1)
    faca(o, (0, -3.2, 0.9), (0, -0.75, 1), (0, 1, 0), 3.8, 2.4, "Escuro", 0.3)
    o.motor((0, -6.1, 0.75), 0.6, (0, -1, 0), fundo=1.4, petalas=10)
    return o


def caranguejo():
    o = grupo0.caranguejo()
    elmo(o, (0, 0.2, 2.9), 1.0, "chifres")
    # Carapaça em camadas, com espinhos.
    casco = [(0, 2.6), (1.4, 2.45), (2.6, 1.9), (3.6, 0.9), (4.1, 0.1)]
    G = math.radians
    for k, (r0, r1, n) in enumerate(((1.5, 2.55, 7), (2.65, 3.6, 9))):
        for i in range(n):
            a0 = G(192) + G(156) * i / n
            o.placa("Metal" if (i + k) % 4 == 0 else "Escuro", casco, a0, a0 + G(156) / n, r0, r1, grosso=0.2, corte=0.03)
    for i in range(7):
        a = G(200 + i * 23.3)
        c, s = math.cos(a), math.sin(a)
        faca(o, (c * 3.5, s * 3.5, 1.0), (c, s, 0.7), (-s, c, 0), 1.9, 0.85, "Metal", 0.26, 0)
        faca(o, (c * 2.4, s * 2.4, 2.0), (c * 0.6, s * 0.6, 1), (-s, c, 0), 1.1, 0.55, "Metal", 0.2, 0)
    for l in LADOS:
        # Pinças grandes, com dentes.
        corpo(o, [(l * 5.6, 3.4, -0.6), (l * 7.0, 4.6, -0.5), (l * 7.1, 6.6, -0.5), (l * 5.9, 8.4, -0.5)], [0.75, 0.95, 0.6, 0.04], achatar=0.7, alvo=1.0, passos=16)
        corpo(o, [(l * 5.2, 3.6, -0.6), (l * 4.4, 4.8, -0.5), (l * 4.5, 6.3, -0.5), (l * 5.3, 7.7, -0.5)], [0.6, 0.62, 0.4, 0.04], achatar=0.7, alvo=1.0, passos=14)
        for i in range(4):
            faca(o, (l * (6.55 - i * 0.12), 5.0 + i * 0.7, -0.5), (-l, 0.25, 0), (0, 1, 0), 0.62, 0.5, "Metal", 0.2, 0)
        o.haste("Luz", (l * 7.0, 4.2, 0.17), (l * 7.35, 6.0, 0.0), 0.08, lados=5)
        # Boca com presas pequenas.
        for i in range(3):
            faca(o, (l * (0.35 + i * 0.5), 2.5, -1.45 + i * 0.12), (l * -0.1, 0.8, -1), (1, 0, 0), 1.2 - i * 0.2, 0.36, "Metal", 0.16, 0)
        faca(o, (l * 5.4, -1.2, 1.4), (l * 0.6, -0.3, 1), (0, 1, 0), 1.5, 0.6)
        faca(o, (l * 4.4, -3.6, 1.4), (l * 0.5, -0.6, 1), (0, 1, 0), 1.5, 0.6)
    o.motor((0, 0, -2.3), 1.3, (0, 0, -1), fundo=1.0, petalas=12)
    return o


def cargueiro():
    o = grupo0.cargueiro()
    elmo(o, (0, 0.4, 3.75), 1.1, "chifres")
    torre(o, (0, -3.0, 4.35), 1.25, (0, 1, 0.1))
    # Para-choque de guerra na proa.
    for i in range(5):
        x = (i - 2) * 1.0
        faca(o, (x, 5.2 - abs(i - 2) * 0.35, -1.5), (x * 0.12, 1, -0.55), (1, 0, 0), 2.3 - abs(i - 2) * 0.3, 0.95, "Metal", 0.3, 0)
    for l in LADOS:
        # Garras de carga embaixo.
        for y in (3.0, -0.8):
            corpo(o, [(l * 1.7, y, -1.8), (l * 3.0, y + 0.3, -3.2), (l * 2.7, y + 0.5, -4.8), (l * 1.0, y + 0.6, -5.9)], [0.42, 0.4, 0.28, 0.03], passos=12, lados=8, mat="Metal", chapas=False)
            o.cilindro("Escuro", 0.55, 0.9, (l * 1.8, y, -1.9), (0, 1, 0), lados=14, chanfro=0.08)
            pistao(o, (l * 1.2, y, -1.9), (l * 2.7, y + 0.35, -3.6), 0.17)
        # Mísseis em cima dos contêineres e chapas do lado.
        for d in LADOS:
            missil(o, (l * 4.9 + d * 0.6, -0.6, 1.85), (0, 1, 0), 3.8, 0.36)
        for y in (-1.6, 0.4):
            o.caixa("Escuro", (2.3, 0.3, 0.45), (l * 4.9, y, 1.5), chanfro=0.08)
        for y in (-2.6, 1.0):
            o.caixa("Escuro", (0.3, 2.4, 1.6), (l * 6.45, y, -0.3), giro=(0, l * 8, 0), chanfro=0.1)
            faca(o, (l * 6.55, y - 0.6, -0.2), (l * 0.8, -1, 0), (0, 0, 1), 1.7, 0.9)
        cinto(o, [(l * 1.7, -2.6, 3.0), (l * 2.6, -1.8, 3.2), (l * 3.6, 0.6, 2.4), (l * 4.6, 2.2, 1.2)], 13)
    return o


def lamina_():
    o = grupo0.lamina()
    elmo(o, (0, 0.0, 2.75), 1.0, "aletas")
    # Espada na proa.
    faca(o, (0, 5.4, 0), (0, 1, 0), (0, 0, 1), 4.4, 1.1, "Metal", 0.34, 0)
    for l in LADOS:
        for c in LADOS:
            raiz, ponta = Vector((l * 2.2, -2.6, c * 1.25)), Vector((l * 7.4, -4.0, c * 4.4))
            fora = (ponta - raiz).normalized()
            # Penas de aço atrás de cada asa, cada vez menores.
            for i in range(6):
                q = raiz.lerp(ponta, 0.06 + i * 0.16)
                faca(o, q, Vector((l * 0.35, -1, c * 0.2)), fora, 2.7 - i * 0.25, 0.95, "Metal" if i % 2 else "Escuro", 0.16)
            faca(o, (l * 7.3, -3.4, c * 4.35), (l * 0.6, -1, c * 0.45), fora, 2.7, 0.9)
            pistao(o, (l * 1.5, 0.6, c * 0.7), (l * 3.2, 0.2, c * 1.8), 0.16)
        faca(o, (l * 1.4, 2.4, 0.4), (l * 0.5, 1, 0.1), (0, 0, 1), 2.4, 0.7)
        o.cano("Metal", [(l * 0.5, -1.4, 1.5), (l * 1.2, -2.4, 1.4), (l * 0.8, -4.2, 0.9)], 0.1)
    faca(o, (0, -2.0, 1.2), (0, -1, 0.8), (0, 1, 0), 3.6, 1.8, "Escuro", 0.28)
    faca(o, (0, -2.0, -1.2), (0, -1, -0.8), (0, 1, 0), 3.0, 1.6, "Escuro", 0.28)
    return o


lamina_.__name__ = "lamina"


def furia():
    o = grupo0.furia()
    # Cauda de escorpião por cima e mandíbulas curvas.
    cauda = [(0, -4.8, 0.2), (0, -7.6, 1.4), (0, -7.4, 4.2), (0, -4.6, 5.6), (0, -2.6, 5.0)]
    corpo(o, cauda, [0.75, 0.85, 0.65, 0.5, 0.42], alvo=0.95, passos=26)
    for i in range(6):
        t = 0.1 + i * 0.15
        q, d = curva3(cauda, t), curva3(cauda, t + 0.03) - curva3(cauda, t)
        fora = Vector((1, 0, 0)).cross(d).normalized()
        faca(o, q + fora * 0.55, fora - d.normalized() * 0.4, d, 1.0, 0.6, "Metal", 0.2)
        o.anel("Luz", 0.8 - i * 0.05, 0.05, q, d, lados=18)
    faca(o, (0, -2.7, 5.0), (0, 1, -0.75), (0, 0.75, 1), 2.8, 0.9, "Metal", 0.4)
    for l in LADOS:
        corpo(o, [(l * 1.0, 4.0, -0.5), (l * 2.1, 5.4, -0.7), (l * 1.8, 7.2, -0.9), (l * 0.4, 8.4, -0.9)], [0.42, 0.4, 0.26, 0.03], passos=12, lados=8, mat="Metal", chapas=False)
        for i in range(3):
            faca(o, (l * (1.75 - i * 0.12), 5.6 + i * 0.65, -0.8), (-l, 0.3, 0), (0, 1, 0), 0.6, 0.4, "Metal", 0.14, 0)
        corpo(o, [(l * 0.5, 4.4, 0.4), (l * 1.1, 5.4, 1.9), (l * 1.9, 7.0, 2.6), (l * 2.7, 8.6, 2.2)], [0.12, 0.1, 0.07, 0.02], passos=12, lados=6, mat="Escuro", chapas=False)
        # Nervuras e lâminas nas asas.
        for (a, b, n) in (((l * 2.2, -1.0, 1.0), (l * 7.6, -3.1, 2.75), 5), ((l * 2.0, -2.8, 0.9), (l * 6.0, -5.8, 1.95), 4)):
            a, b = Vector(a), Vector(b)
            for i in range(n):
                faca(o, a.lerp(b, 0.1 + 0.85 * i / (n - 1)), (l * 0.4, -1, 0), b - a, 1.7 - i * 0.15, 0.8, "Metal" if i % 2 == 0 else "Escuro", 0.12)
        for (q, d) in (((l * 4.0, 3.4, 0.2), (l * 0.7, 0.2, 1)), ((l * 4.4, -0.2, -1.4), (l * 1, -0.3, 0.5))):
            faca(o, q, d, (0, 1, 0), 1.2, 0.5)
        o.perna([(l * 1.6, -2.2, -0.5), (l * 3.8, -3.2, -1.8), (l * 4.4, -2.4, -3.8)], 0.42)
    return o


TODOS = [recruta, artilheiro, aranha, estrela, vigia, canhao, foguete, caranguejo, cargueiro, lamina_, furia]
