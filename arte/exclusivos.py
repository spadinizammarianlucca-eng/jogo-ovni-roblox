# Os OVNIs exclusivos (M17). Desenho nosso; só os papéis (líder, fera, guerreiro, espião) vêm da ideia do PO.

import math

import bmesh
from mathutils import Matrix, Vector

from realista import Nave as Ovni

LADOS = (-1, 1)

# Cor do casco e das luzes de cada um, para as fotos e para o jogo.
CORES = {
    "Eclipse": ((255, 205, 105), (170, 80, 255)),
    "Dragao": ((150, 60, 52), (255, 170, 40)),
    "Samurai": ((206, 212, 224), (60, 190, 255)),
    "Fantasma": ((92, 96, 112), (70, 255, 170)),
}


def curva3(pontos, t):
    """Ponto de uma curva suave (Catmull-Rom) que passa por todos os pontos, t de 0 a 1."""
    p = [Vector(v) for v in pontos]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    n = len(p) - 3
    i = min(int(t * n), n - 1)
    u = t * n - i
    a, b, c, d = p[i : i + 4]
    return 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u**3)


def corpo(o, pontos, raios, achatar=1.0, alvo=1.4, lados=14, passos=22, mat="Escuro", chapas=True):
    """Corpo comprido e curvo, com blindagem. raios vale para os mesmos pontos; achatar encolhe a altura."""

    def raio(t):
        x = t * (len(raios) - 1)
        i = min(int(x), len(raios) - 2)
        u = x - i
        u = u * u * (3 - 2 * u)
        return raios[i] + (raios[i + 1] - raios[i]) * u

    def quadro(t):
        e = 0.01
        d = (curva3(pontos, min(t + e, 1)) - curva3(pontos, max(t - e, 0))).normalized()
        x = d.cross(Vector((0, 0, 1)))
        x = x.normalized() if x.length > 0.05 else Vector((1, 0, 0))
        return curva3(pontos, t), x, x.cross(d)

    def f(a, b):
        c, x, y = quadro(b)
        r = raio(b)
        fora = x * math.cos(a) + y * math.sin(a) / achatar
        return c + x * math.cos(a) * r + y * math.sin(a) * r * achatar, fora.normalized()

    temp = bmesh.new()
    voltas = []
    for j in range(passos + 1):
        c, _, _ = quadro(j / passos)
        voltas.append([temp.verts.new(c + (f(2 * math.pi * i / lados, j / passos)[0] - c) * 0.96) for i in range(lados)])
    for u, v in zip(voltas, voltas[1:]):
        for i in range(lados):
            temp.faces.new((u[i], u[(i + 1) % lados], v[(i + 1) % lados], v[i]))
    temp.faces.new(voltas[0])
    temp.faces.new(voltas[-1])
    o._juntar(mat, temp, Matrix.Identity(4))
    if not chapas:
        return
    comprido = sum((curva3(pontos, (i + 1) / 40) - curva3(pontos, i / 40)).length for i in range(40))
    linhas = max(3, round(comprido / alvo))
    s = o._semente(comprido, *raios)
    for j in range(linhas):
        r = raio((j + 0.5) / linhas)
        if r < 0.3:
            continue
        n = max(4, min(10, round(2 * math.pi * r / alvo)))
        giro = math.pi / n * (j % 2)
        for i in range(n):
            a = giro + 2 * math.pi * i / n
            o._painel(f, a, a + 2 * math.pi / n, j / linhas, (j + 1) / linhas, s, 3, 2, grade=r > 0.9)


def lamina(o, mat, contorno, grosso, m):
    """Chapa pontuda com fio: contorno em (x, y), mais fina na borda."""
    temp = bmesh.new()
    meio = sum((Vector((x, y, 0)) for x, y in contorno), Vector()) / len(contorno)
    borda = [temp.verts.new((x, y, 0)) for x, y in contorno]
    for h in (grosso / 2, -grosso / 2):
        dentro = [temp.verts.new(meio + (Vector((x, y, 0)) - meio) * 0.72 + Vector((0, 0, h))) for x, y in contorno]
        temp.faces.new(dentro)
        for i in range(len(borda)):
            j = (i + 1) % len(borda)
            temp.faces.new((borda[i], borda[j], dentro[j], dentro[i]))
    o._juntar(mat, temp, m)


def virar(pos, giro):
    x, y, z = (math.radians(v) for v in giro)
    return Matrix.Translation(pos) @ Matrix.Rotation(z, 4, "Z") @ Matrix.Rotation(y, 4, "Y") @ Matrix.Rotation(x, 4, "X")


def eclipse():
    """O líder: uma meia-lua enorme em volta de uma esfera, com um sol negro atrás da cabeça."""
    o = Ovni("Eclipse")
    lua = [(-2.6, 8.8, 0), (-6.4, 6.2, 0), (-8.2, 1.6, 0), (-6.4, -3.6, 0), (0, -6.2, 0), (6.4, -3.6, 0), (8.2, 1.6, 0), (6.4, 6.2, 0), (2.6, 8.8, 0)]
    corpo(o, lua, [0.06, 0.55, 1.0, 1.35, 1.6, 1.35, 1.0, 0.55, 0.06], achatar=0.62, alvo=1.6, passos=44)
    # Fio de luz por dentro da lua e lâminas por fora.
    dentro = []
    for i in range(35):
        t = 0.08 + 0.84 * i / 34
        c = curva3(lua, t)
        k = abs(t - 0.5) * 8
        raio = 1.6 - 0.25 * k if k < 1 else 1.35 - 0.35 * (k - 1) if k < 2 else 1.0 - 0.45 * (k - 2) if k < 3 else 0.55 - 0.49 * (k - 3)
        dentro.append(c + (Vector((0, 1.6, 0)) - c).normalized() * raio * 0.72 + Vector((0, 0, raio * 0.56)))
    for a, b in zip(dentro, dentro[1:]):
        o.haste("Luz", a, b, 0.1, lados=6)
    for i in range(9):
        t = 0.2 + 0.6 * i / 8
        c = curva3(lua, t)
        fora = Vector((c.x, c.y - 1.2, 0)).normalized()
        ang = math.degrees(math.atan2(fora.y, fora.x))
        k = 0.5 + 0.62 * (1 - abs(i - 4) / 4)
        lamina(o, "Metal", [(0, -0.55), (1.3 * k, -0.12), (1.75 * k, 0.1), (0, 0.55)], 0.3, virar(c + fora * 0.65, (0, 0, ang)))
    # Esfera do meio, com um anel de janelas.
    o.esfera("Escuro", (2.9, 2.9, 2.1), (0, 0.2, -0.2), lados=36, aneis=16)
    o.anel("Metal", 2.95, 0.22, (0, 0.2, -0.2), lados=40, tubo=6)
    o.anel("Luz", 3.12, 0.08, (0, 0.2, -0.2), lados=40)
    for l in LADOS:
        corpo(o, [(l * 2.4, -0.4, -0.2), (l * 4.6, -0.2, 0.5), (l * 7.2, 0.4, 0.1)], [0.7, 0.42, 0.55], alvo=1.2, passos=10)
        o.farol((l * 4.7, 0.5, -0.5), 0.72, fundo=1.6, garras=4)
        o.farol((l * 2.6, -6.6, 0), 0.95, (0, -1, 0), fundo=1.5)
    o.farol((0, -7.2, 0), 1.15, (0, -1, 0), fundo=1.6)
    corpo(o, [(0, -2.4, -0.2), (0, -4.2, 0.4), (0, -6.0, 0)], [0.9, 0.6, 0.9], alvo=1.2, passos=10)
    # Sol negro: disco liso com raios compridos e curtos.
    c = Vector((0, -1.7, 4.4))
    o.cilindro("Escuro", 2.5, 0.35, c, (0, 1, 0), lados=44, chanfro=0.1)
    o.anel("Luz", 2.62, 0.12, c, (0, 1, 0), lados=48)
    o.anel("Metal", 2.9, 0.18, c, (0, 1, 0), lados=48, tubo=6)
    for i in range(20):
        a = math.radians(-50 + 280 * i / 19)
        longo = 2.1 if i % 2 else 1.2
        lamina(o, "Metal", [(0, -0.26), (longo, 0), (0, 0.26)], 0.2, Matrix.Translation(c + Vector((math.cos(a), 0, math.sin(a))) * 2.95) @ Matrix.Rotation(-a, 4, "Y") @ Matrix.Rotation(math.pi / 2, 4, "X"))
    # Pingente de baixo: o canhão.
    for i, r in enumerate((1.9, 1.35, 0.85)):
        o.cilindro("Escuro", r * 0.8, 0.8, (0, 0.2, -2.2 - i * 0.8), r2=r, lados=26, chanfro=0.12)
        o.anel("Luz" if i == 1 else "Metal", r, 0.1, (0, 0.2, -1.9 - i * 0.8), lados=30, tubo=5)
    lamina(o, "Metal", [(-0.6, 0), (0, -2.6), (0.6, 0), (0, 0.5)], 0.6, virar((0, 0.2, -4.2), (90, 0, 0)))
    for l in LADOS:
        lamina(o, "Metal", [(-0.3, 0), (0.1, -1.8), (0.35, 0)], 0.3, virar((l * 1.1, 0.2, -3.0), (90, l * -24, 0)))
    o.cratera((0, 0.6, 1.8), 1.7, 1.0)
    o.cabeca((0, 0.7, 3.7), 1.25, "fenda", gola=True)
    for l in LADOS:
        corpo(o, [(l * 0.9, 0.5, 4.6), (l * 1.9, 0.5, 5.2), (l * 2.0, 0.9, 6.4), (l * 1.3, 1.2, 7.1)], [0.3, 0.27, 0.18, 0.03], passos=12, lados=8, mat="Metal", chapas=False)
    return o


def dragao():
    """A fera: pescoço comprido, asas de lâminas e cauda. A cabeça é a própria nave."""
    o = Ovni("Dragao")
    o.fuselagem([(-4.6, 0.8, 0.8, 0.7, 0.9), (-2.4, 1.7, 1.5, 1.3, 0.85), (0.4, 2.2, 1.8, 1.7, 0.8), (2.6, 1.7, 1.6, 1.4, 0.85), (3.8, 1.0, 1.0, 1.0, 0.9)], (0, -0.6, -0.4), lados=20)
    pescoco = [(0, 2.4, 0.2), (0, 4.3, 1.4), (0, 4.5, 3.4), (0, 5.4, 4.9), (0, 6.5, 5.2)]
    corpo(o, pescoco, [1.25, 1.0, 0.8, 0.72, 0.8], alvo=0.95, passos=22)
    cauda = [(0, -4.6, -0.3), (0, -6.4, -0.9), (0, -7.7, 0.1), (0, -8.2, 2.0), (0, -7.4, 3.6)]
    corpo(o, cauda, [0.95, 0.7, 0.5, 0.34, 0.2], alvo=0.95, passos=22)
    lamina(o, "Metal", [(-0.2, -0.3), (-1.1, 0.7), (0, 2.6), (1.1, 0.7), (0.2, -0.3)], 0.35, virar((0, -7.4, 3.4), (112, 0, 0)))
    # Espinhos nas costas, do pescoço até a cauda.
    for linha, t0, t1, n, k in ((pescoco, 0.05, 0.86, 7, 1.0), (cauda, 0.05, 0.85, 7, 0.8)):
        for i in range(n):
            t = t0 + (t1 - t0) * i / (n - 1)
            p = curva3(linha, t)
            d = (curva3(linha, min(t + 0.02, 1)) - curva3(linha, max(t - 0.02, 0))).normalized()
            cima = Vector((1, 0, 0)).cross(d)
            m = Matrix((Vector((0, 0, 0)), d, cima)).transposed()
            m = Matrix(((d.x, cima.x, 1), (d.y, cima.y, 0), (d.z, cima.z, 0))).to_4x4()
            lamina(o, "Metal", [(-0.5, 0), (-0.75, 1.15 * k), (0.4, 0)], 0.26, Matrix.Translation(p + cima * 0.7 * k) @ m)
    for i in range(6):
        lamina(o, "Metal", [(-0.6, 0), (-1.0, 1.5), (0.5, 0)], 0.3, Matrix.Translation((0, 2.0 - i * 1.15, 1.25 - abs(i - 2) * 0.12)) @ Matrix(((0, 0, 1), (1, 0, 0), (0, 1, 0))).to_4x4())
    # Cabeça.
    c = (0, 7.0, 5.1)
    o.fuselagem([(-1.2, 0.75, 0.7, 0.4, 0.85), (-0.2, 1.05, 0.85, 0.35, 0.75), (1.0, 0.72, 0.5, 0.3, 0.75), (2.5, 0.45, 0.32, 0.28, 0.8)], c, alvo=0.9, lados=18)
    o.fuselagem([(-0.8, 0.6, 0.2, 0.35, 0.8), (0.6, 0.55, 0.16, 0.3, 0.8), (2.1, 0.3, 0.12, 0.2, 0.8)], (0, 7.0, 4.35), alvo=0.9, lados=14)
    o.cilindro("Luz", 0.34, 0.5, (0, 7.5, 4.62), (0, 1, 0.1), lados=14, chanfro=0)
    for l in LADOS:
        o._cunha("Luz", [(l * a, b, d) for a, b, d in ((0.62, 0.72, 0.42), (0.95, 0.1, 0.56), (0.98, 0.0, 0.34), (0.74, 0.62, 0.26))], c, 1.0, 0.3)
        o._cunha("Metal", [(l * a, b, d) for a, b, d in ((0.4, 1.05, 0.62), (1.0, 0.2, 0.86), (1.1, -0.1, 0.66), (0.66, 0.85, 0.46))], c, 1.0, 0.4)
        corpo(o, [(l * 0.7, 6.3, 5.7), (l * 1.2, 5.2, 6.4), (l * 1.4, 3.9, 6.5), (l * 1.15, 2.9, 7.3)], [0.32, 0.27, 0.17, 0.03], passos=12, lados=8, mat="Metal", chapas=False)
        corpo(o, [(l * 0.9, 6.3, 4.9), (l * 1.6, 5.6, 5.0), (l * 1.9, 4.7, 5.5)], [0.22, 0.17, 0.03], passos=8, lados=8, mat="Metal", chapas=False)
        o.cilindro("Luz", 0.07, 0.1, (l * 0.2, 9.42, 5.25), (l * 0.3, 1, 0.3), lados=8, chanfro=0)
        for i in range(5):
            y = 7.7 + i * 0.36
            o.haste("Metal", (l * (0.56 - i * 0.05), y, 4.85), (l * (0.52 - i * 0.05), y + 0.05, 4.52), 0.09, 0.01, lados=5)
        # Asa: braço, dedos e lâminas entre eles.
        ombro, cotovelo, pulso = Vector((l * 1.7, 0.6, 0.8)), Vector((l * 4.2, 0.0, 4.2)), Vector((l * 6.2, 1.2, 6.6))
        o.haste("Escuro", ombro, cotovelo, 0.55, 0.42)
        o.haste("Escuro", cotovelo, pulso, 0.42, 0.3)
        o.esfera("Metal", (0.55, 0.55, 0.55), cotovelo, lados=14, aneis=8)
        o.haste("Metal", pulso, pulso + Vector((l * 0.5, 1.5, 0.5)), 0.2, 0.02, lados=6)
        pontas = [Vector((l * 9.7, -1.0, 5.2)), Vector((l * 9.3, -3.0, 1.9)), Vector((l * 7.2, -4.2, -0.2)), Vector((l * 4.6, -4.6, -0.4))]
        for i, ponta in enumerate(pontas):
            o.haste("Metal", pulso, ponta, 0.2, 0.04, lados=8)
            seguinte = pontas[i + 1] if i < 3 else Vector((l * 2.0, -3.4, 0.6))
            fecho = pulso if i < 3 else cotovelo
            # Pena-lâmina: cobre o vão, com a borda recortada.
            for k in range(3):
                u, v = 0.04 + k * 0.32, 0.04 + (k + 1) * 0.32 - 0.05
                a0, a1 = fecho.lerp(ponta, 0.16).lerp(fecho.lerp(seguinte, 0.16), u), fecho.lerp(ponta, 0.16).lerp(fecho.lerp(seguinte, 0.16), v)
                b0, b1 = ponta.lerp(seguinte, u), ponta.lerp(seguinte, v)
                corte = 0.12 + 0.12 * math.sin(math.pi * (k + 0.5) / 3)
                b0, b1 = b0.lerp(a0, corte), b1.lerp(a1, corte)
                n = (b0 - a0).cross(a1 - a0).normalized() * 0.07
                temp = bmesh.new()
                q = [temp.verts.new(w + n) for w in (a0, b0, b1.lerp(a1, 0.08), a1)]
                r = [temp.verts.new(w - n) for w in (a0, b0, b1.lerp(a1, 0.08), a1)]
                temp.faces.new(q)
                temp.faces.new(r[::-1])
                for w in range(4):
                    temp.faces.new((q[w], r[w], r[(w + 1) % 4], q[(w + 1) % 4]))
                o._juntar("Escuro", temp, Matrix.Identity(4))
            o.haste("Luz", pulso.lerp(ponta, 0.15) + Vector((0, 0, 0.18)), pulso.lerp(ponta, 0.8) + Vector((0, 0, 0.12)), 0.06, lados=5)
        # Patas e motores.
        o.perna([(l * 1.4, 1.6, -1.4), (l * 2.6, 2.4, -2.4), (l * 2.7, 3.5, -4.0), (l * 2.7, 4.5, -5.0)], 0.5)
        o.perna([(l * 1.4, -2.4, -1.2), (l * 2.8, -2.4, -2.2), (l * 3.0, -3.8, -3.6), (l * 3.0, -3.0, -5.0)], 0.58)
        o.farol((l * 1.9, -4.0, -0.2), 0.75, (0, -1, 0), fundo=1.6)
    # Coração de fogo no peito.
    o.farol((0, 3.0, -1.0), 0.8, (0, 1, -0.35), fundo=0.9)
    for i in range(5):
        for l in LADOS:
            o.caixa("Luz", (0.08, 0.5, 0.2), (l * (2.0 - abs(i - 2) * 0.17), 1.2 - i * 0.85, -0.9), giro=(30, l * 20, 0), chanfro=0.02)
    return o


def samurai():
    """O guerreiro: armadura em camadas, capacete de chifres e duas espadas de luz."""
    o = Ovni("Samurai")
    # Peito.
    o.caixa("Escuro", (4.4, 2.8, 2.8), (0, 0, 1.6), chanfro=0.5, afinar=(1.15, 0.95))
    o.caixa("Escuro", (3.0, 2.3, 1.4), (0, 0, -0.4), chanfro=0.35, afinar=(1.2, 1.05))
    o.farol((0, 1.35, 1.9), 0.75, fundo=0.6)
    for l in LADOS:
        for i in range(3):
            o.caixa("Metal", (1.5, 0.22, 0.42), (l * 1.35, 1.42 - i * 0.05, 2.6 - i * 0.66), giro=(-6, 0, l * (14 + i * 3)), chanfro=0.08)
    o.cilindro("Metal", 1.75, 0.5, (0, 0, -1.2), lados=22, chanfro=0.12)
    o.anel("Luz", 1.8, 0.09, (0, 0, -1.2), lados=30)
    o.caixa("Escuro", (1.0, 0.5, 0.9), (0, 1.75, -1.2), chanfro=0.15)
    # Saia de placas, em três camadas.
    for i in range(8):
        a = math.radians(22.5 + i * 45)
        for k in range(3):
            r, z = 1.75 + k * 0.42, -1.85 - k * 0.85
            o.caixa("Metal" if k == 2 else "Escuro", (0.26, 1.3 + k * 0.2, 1.0), (math.cos(a) * r, math.sin(a) * r, z), giro=(0, -24, math.degrees(a)), chanfro=0.08)
    # Embaixo, em vez de pernas, o motor.
    corpo(o, [(0, 0, -1.4), (0, -0.2, -3.6), (0, -0.7, -5.6)], [1.2, 1.0, 0.7], alvo=1.1, passos=12)
    o.motor((0, -1.0, -6.9), 1.15, (0, -0.25, -1), fundo=1.6)
    for l in LADOS:
        lamina(o, "Metal", [(-0.4, 0.4), (-0.2, -2.8), (0.5, 0.2)], 0.3, virar((l * 1.1, -0.6, -5.0), (90, 0, 90)))
        # Ombreiras de camadas.
        for k in range(4):
            o.caixa("Metal" if k % 2 else "Escuro", (0.4, 2.9 - k * 0.12, 1.05), (l * (3.5 + k * 0.42), 0, 3.0 - k * 0.72), giro=(0, l * -(38 - k * 4), 0), chanfro=0.12)
            o.haste("Luz", (l * (3.75 + k * 0.42), -1.1, 2.75 - k * 0.72), (l * (3.75 + k * 0.42), 1.1, 2.75 - k * 0.72), 0.05, lados=5)
        o.esfera("Escuro", (0.95, 0.95, 0.95), (l * 3.1, 0, 2.0), lados=16)
        # Braço dobrado para a frente.
        cotovelo, mao = Vector((l * 5.0, -0.1, -0.6)), Vector((l * 5.4, 2.6, -1.0))
        o.haste("Escuro", (l * 3.5, 0, 1.6), cotovelo, 0.62, 0.52)
        o.esfera("Metal", (0.62, 0.62, 0.62), cotovelo, lados=14, aneis=8)
        o.haste("Escuro", cotovelo, mao, 0.66, 0.56)
        o.caixa("Metal", (1.0, 0.9, 1.1), mao, chanfro=0.2)
        for i in range(4):
            o.caixa("Escuro", (0.24, 0.5, 0.24), mao + Vector((l * -0.35, 0.42, -0.4 + i * 0.27)), chanfro=0.05)
        # Espada: punho, guarda e lâmina de luz com fio de metal.
        d = Vector((l * 0.30, 0.52, 0.80)).normalized()
        o.haste("Escuro", mao - d * 1.7, mao + d * 1.0, 0.2, lados=10)
        for i in range(4):
            o.anel("Metal", 0.2, 0.05, mao - d * (1.5 - i * 0.28), d, lados=12, tubo=5)
        o.cilindro("Metal", 0.62, 0.16, mao + d * 1.05, d, lados=8, chanfro=0.04)
        eixo = Matrix.Translation(mao + d * 1.1) @ d.to_track_quat("Y", "X").to_matrix().to_4x4()
        lamina(o, "Luz", [(-0.26, 0), (-0.26, 5.6), (0.16, 6.7), (0.26, 5.8), (0.26, 0)], 0.16, eixo)
        lamina(o, "Metal", [(-0.42, 0), (-0.42, 5.3), (-0.3, 5.9), (-0.22, 5.3), (-0.22, 0)], 0.2, eixo)
        # Bandeiras nas costas.
        o.haste("Metal", (l * 1.2, -1.7, 1.6), (l * 2.6, -2.7, 7.4), 0.13, 0.07, lados=8)
        for i in range(3):
            q = Vector((l * 1.2, -1.7, 1.6)).lerp(Vector((l * 2.6, -2.7, 7.4)), 0.56 + i * 0.16)
            o.caixa("Escuro", (1.5, 0.14, 0.86), q + Vector((l * 0.85, 0, 0)), giro=(-10, 0, 0), chanfro=0.04)
            o.caixa("Luz", (1.0, 0.18, 0.12), q + Vector((l * 0.85, 0, 0)), giro=(-10, 0, 0), chanfro=0.02)
        o.farol((l * 1.1, -2.3, 0.3), 0.72, (0, -1, -0.4), fundo=1.4)
    o.caixa("Escuro", (3.2, 1.2, 2.6), (0, -1.8, 1.6), chanfro=0.35, afinar=(0.85, 0.85))
    # Cabeça com capacete largo e chifres.
    c = Vector((0, 0.35, 4.7))
    o.cabeca(c, 1.1, "mascara")
    o.torno("Escuro", [(2.05, -0.35), (2.0, -0.2), (1.45, 0.35), (1.1, 0.85), (0.55, 1.2), (0.25, 1.35), (0, 1.38), ], c + Vector((0, -0.45, 0.3)), (0, -0.16, 1), 24)
    o.anel("Metal", 2.0, 0.09, c + Vector((0, -0.42, 0.02)), (0, -0.16, 1), lados=30, tubo=5)
    for i in range(3):
        for k in range(7):
            a = math.radians(200 + 140 * k / 6)
            r = 1.75 + i * 0.22
            o.caixa("Metal" if i == 2 else "Escuro", (0.16, 0.92, 0.5), c + Vector((math.cos(a) * r, -0.45 + math.sin(a) * r, -0.2 - i * 0.4)), giro=(0, -28, math.degrees(a)), chanfro=0.05)
    for l in LADOS:
        corpo(o, [(l * 0.25, 1.5, 5.6), (l * 1.3, 1.55, 6.3), (l * 1.9, 1.4, 7.6), (l * 1.7, 1.2, 9.0)], [0.3, 0.3, 0.2, 0.02], achatar=0.5, passos=14, lados=8, mat="Metal", chapas=False)
    o.cilindro("Metal", 0.45, 0.3, (0, 1.55, 5.6), (0, 1, 0.1), lados=16)
    o.cilindro("Luz", 0.28, 0.34, (0, 1.57, 5.6), (0, 1, 0.1), lados=14, chanfro=0)
    return o


def fantasma():
    """O espião: asa voadora baixa e recortada, com um olho só."""
    o = Ovni("Fantasma")
    o.fuselagem([(-5.2, 1.0, 0.4, 0.3, 0.8), (-2.6, 2.4, 1.0, 0.8, 0.75), (1.0, 2.2, 1.25, 0.9, 0.75), (4.6, 1.2, 0.7, 0.55, 0.8), (8.6, 0.1, 0.08, 0.08, 1)], (0, 0, 0), lados=22)
    for l in LADOS:
        # Asa em três pedaços, cada um mais para trás e mais fino.
        o.asa((l * 1.6, 0.4, 0), (l * 4.8, -1.8, 0.1), (7.6, 5.0), (1.0, 0.6), luz=False)
        o.asa((l * 4.7, -1.8, 0.1), (l * 7.6, -4.0, 0.5), (4.9, 2.7), (0.6, 0.34), luz=True)
        o.asa((l * 7.5, -4.0, 0.5), (l * 9.6, -6.2, 1.9), (2.7, 0.8), (0.34, 0.12))
        # Dentes no fundo da asa.
        for i in range(5):
            x = 2.6 + i * 1.15
            lamina(o, "Metal", [(-0.55, 0.5), (0, -1.5 + i * 0.1), (0.55, 0.5)], 0.22, virar((l * x, -3.6 - i * 0.42, 0.1 + i * 0.06), (0, 0, l * 14)))
        # Lemes inclinados para dentro.
        o.asa((l * 2.7, -3.0, 0.5), (l * 1.7, -5.0, 3.6), (3.2, 1.3), (0.34, 0.14), luz=True)
        # Entradas de ar, canhões escondidos e motores achatados.
        o.caixa("Escuro", (1.5, 2.6, 0.9), (l * 2.2, 1.6, 0.75), giro=(4, l * 10, l * 5), chanfro=0.25, afinar=(0.7, 0.8))
        o.caixa("Luz", (1.0, 0.12, 0.3), (l * 2.32, 2.9, 0.72), giro=(4, l * 10, l * 5), chanfro=0.03)
        o.canhao((l * 3.3, 1.6, -0.75), 3.4, 0.2)
        o.farol((l * 1.35, -5.0, 0.05), 0.62, (0, -1, 0), fundo=1.4)
        # Linhas de luz do nariz até a asa.
        o.cano("Luz", [(l * 0.25, 7.6, 0.18), (l * 1.05, 5.0, 0.42), (l * 2.0, 3.4, 0.35), (l * 4.4, 0.9, 0.3)], 0.07, lados=5, passos=6)
        # Foices de baixo.
        corpo(o, [(l * 2.0, 0.0, -0.8), (l * 2.9, 0.6, -2.4), (l * 2.6, 2.4, -3.6), (l * 1.7, 4.2, -3.8)], [0.42, 0.36, 0.24, 0.02], achatar=0.55, passos=14, lados=10, mat="Metal", chapas=False)
        corpo(o, [(l * 1.4, -2.2, -0.7), (l * 2.4, -2.4, -2.2), (l * 2.3, -1.0, -3.5), (l * 1.6, 0.6, -3.9)], [0.36, 0.32, 0.2, 0.02], achatar=0.55, passos=14, lados=10, mat="Metal", chapas=False)
    # Olho de baixo.
    o.farol((0, 1.6, -1.1), 0.85, (0, 0.6, -1), fundo=0.8, garras=6)
    # Capuz de lâminas em volta da cabeça.
    o.cratera((0, 0.6, 1.2), 1.5, 0.8)
    o.cabeca((0, 0.9, 2.7), 1.1, "ciclope")
    for l in LADOS:
        for i in range(4):
            x, y = 1.25 + i * 0.12, 0.4 - i * 0.72
            alto = 2.6 + i * 0.35
            lamina(o, "Escuro", [(-0.5, 0), (-0.75, alto), (0.0, alto * 0.86), (0.55, 0)], 0.24, virar((l * x, y, 1.3), (90, 0, 90 - l * 6)) @ Matrix.Rotation(math.radians(l * 9), 4, "Y"))
    lamina(o, "Escuro", [(-1.3, 0), (-0.7, 3.6), (0, 4.3), (0.7, 3.6), (1.3, 0)], 0.3, virar((0, -2.1, 1.2), (100, 0, 0)))
    o.haste("Luz", (0, -1.8, 2.0), (0, -2.3, 4.6), 0.07, lados=5)
    return o


TODOS = [eclipse, dragao, samurai, fantasma]
