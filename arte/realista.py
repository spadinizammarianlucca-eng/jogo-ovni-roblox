# Peças detalhadas para os OVNIs realistas (M15). Usa a mesma classe Ovni de pecas.py.
# Medidas em studs. X = direita, Y = frente, Z = cima.

import math
import random

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

from pecas import Ovni


def curva(pontos, r):
    """Altura do casco no raio r, seguindo uma curva suave pelos pontos (raio, altura)."""
    if r <= pontos[0][0]:
        return pontos[0][1]
    for (r0, z0), (r1, z1) in zip(pontos, pontos[1:]):
        if r <= r1:
            t = (r - r0) / (r1 - r0)
            t = t * t * (3 - 2 * t) * 0.35 + t * 0.65
            return z0 + (z1 - z0) * t
    return pontos[-1][1]


class Nave(Ovni):
    def __init__(self, nome, semente=1):
        super().__init__(nome)
        self.sorte = random.Random(semente)

    def torno(self, mat, perfil, pos=(0, 0, 0), direcao=(0, 0, 1), lados=48):
        """Gira um perfil (raio, altura) em volta do eixo."""
        temp = bmesh.new()
        voltas = []
        for r, z in perfil:
            if r < 0.001:
                voltas.append([temp.verts.new((0, 0, z))])
            else:
                voltas.append(
                    [
                        temp.verts.new((r * math.cos(2 * math.pi * i / lados), r * math.sin(2 * math.pi * i / lados), z))
                        for i in range(lados)
                    ]
                )
        for a, b in zip(voltas, voltas[1:]):
            for i in range(lados):
                j = (i + 1) % lados
                if len(a) == 1 and len(b) == 1:
                    continue
                if len(a) == 1:
                    temp.faces.new((a[0], b[i], b[j]))
                elif len(b) == 1:
                    temp.faces.new((a[i], b[0], a[j]))
                else:
                    temp.faces.new((a[i], b[i], b[j], a[j]))
        self._juntar(mat, temp, Matrix.Translation(pos) @ self._virar(direcao))

    def placa(self, mat, casco, a0, a1, r0, r1, grosso=0.16, baixo=False, folga=0.05, corte=0.0, partes=(5, 3)):
        """Placa de blindagem curva, que acompanha o casco. corte tira os cantos de fora."""
        temp = bmesh.new()
        na, nr = partes
        sinal = -1 if baixo else 1
        cima, fundo = [], []
        for j in range(nr + 1):
            r = r0 + (r1 - r0) * j / nr
            aperto = folga / max(r, 0.5) + corte * max(0, (j / nr - 0.6) / 0.4)
            la, lb = [], []
            for i in range(na + 1):
                a = a0 + aperto + (a1 - a0 - 2 * aperto) * i / na
                z = curva(casco, r)
                la.append(temp.verts.new((r * math.cos(a), r * math.sin(a), z + sinal * grosso)))
                lb.append(temp.verts.new((r * math.cos(a), r * math.sin(a), z - sinal * 0.12)))
            cima.append(la)
            fundo.append(lb)
        for j in range(nr):
            for i in range(na):
                temp.faces.new((cima[j][i], cima[j][i + 1], cima[j + 1][i + 1], cima[j + 1][i]))
                temp.faces.new((fundo[j][i], fundo[j + 1][i], fundo[j + 1][i + 1], fundo[j][i + 1]))
        for j in range(nr):
            for i in (0, na):
                temp.faces.new((cima[j][i], cima[j + 1][i], fundo[j + 1][i], fundo[j][i]))
        for i in range(na):
            for j in (0, nr):
                temp.faces.new((cima[j][i], fundo[j][i], fundo[j][i + 1], cima[j][i + 1]))
        bmesh.ops.recalc_face_normals(temp, faces=temp.faces[:])
        tops = {v for l in cima for v in l}
        quinas = [e for e in temp.edges if e.calc_face_angle(0) > 0.9 and all(v in tops for v in e.verts)]
        bmesh.ops.bevel(temp, geom=quinas, offset=0.05, segments=1, affect="EDGES")
        self._juntar(mat, temp, Matrix.Identity(4))

    def cinta(self, casco, n, r0, r1, mats=("Escuro",), giro=0.0, pular=(), **k):
        """Um anel inteiro de placas."""
        for i in range(n):
            if i in pular:
                continue
            a = giro + 2 * math.pi * i / n
            self.placa(mats[i % len(mats)], casco, a, a + 2 * math.pi / n, r0, r1, **k)

    def cano(self, mat, pontos, r, lados=8, passos=5):
        """Mangueira curva que passa pelos pontos."""
        p = [Vector(v) for v in pontos]
        p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
        linha = []
        for i in range(1, len(p) - 2):
            for s in range(passos):
                t = s / passos
                a, b, c, d = p[i - 1 : i + 3]
                linha.append(
                    0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t**3)
                )
        linha.append(p[-2])
        temp = bmesh.new()
        voltas = []
        cima = Vector((0.13, 0.2, 1)).normalized()
        for i, q in enumerate(linha):
            d = (linha[min(i + 1, len(linha) - 1)] - linha[max(i - 1, 0)]).normalized()
            x = d.cross(cima).normalized()
            y = x.cross(d)
            voltas.append(
                [
                    temp.verts.new(q + (x * math.cos(2 * math.pi * k / lados) + y * math.sin(2 * math.pi * k / lados)) * r)
                    for k in range(lados)
                ]
            )
        for a, b in zip(voltas, voltas[1:]):
            for k in range(lados):
                temp.faces.new((a[k], a[(k + 1) % lados], b[(k + 1) % lados], b[k]))
        for v in (voltas[0], voltas[-1]):
            temp.faces.new(v)
        self._juntar(mat, temp, Matrix.Identity(4))

    def miudezas(self, casco, quantas, r0, r1, a0=0.0, a1=2 * math.pi, baixo=False, alto=0.3):
        """Caixinhas, tampas e tubos espalhados entre as placas."""
        s = self.sorte
        sinal = -1 if baixo else 1
        for _ in range(quantas):
            r, a = s.uniform(r0, r1), s.uniform(a0, a1)
            z = curva(casco, r) + sinal * 0.05
            p = (r * math.cos(a), r * math.sin(a), z)
            mat = s.choice(("Escuro", "Metal", "Escuro"))
            if s.random() < 0.6:
                tam = (s.uniform(0.2, 0.7), s.uniform(0.15, 0.45), s.uniform(0.15, alto))
                self.caixa(mat, tam, p, giro=(0, 0, math.degrees(a) + s.choice((0, 90))), chanfro=0.04)
            else:
                self.cilindro(mat, s.uniform(0.08, 0.22), s.uniform(0.15, alto), p, lados=10, chanfro=0.03)

    def motor(self, pos, r, direcao, fundo=1.6, petalas=14):
        """Turbina com carcaça, pétalas e luz lá dentro."""
        d = Vector(direcao).normalized()
        p = Vector(pos)
        self.torno(
            "Escuro",
            [(0, -fundo), (r * 0.55, -fundo), (r * 0.8, -fundo * 0.8), (r, -fundo * 0.45), (r * 1.04, -0.1), (r * 0.98, 0),
             (r * 0.86, 0), (r * 0.8, -0.25), (r * 0.72, -fundo * 0.35), (0, -fundo * 0.35)],
            p, d, 24,
        )
        for f in (0.62, 0.34):
            self.anel("Metal", r * 1.0, r * 0.05, p - d * fundo * f, d, lados=24, tubo=5)
        self.torno("Luz", [(0, 0.02), (r * 0.42, 0), (r * 0.6, -0.06), (r * 0.6, -0.12)], p - d * fundo * 0.3, d, 22)
        self.torno("Escuro", [(r * 0.2, -0.1), (r * 0.17, 0.1), (r * 0.08, 0.24), (0, 0.28)], p - d * fundo * 0.28, d, 12)
        m = self._virar(d)
        for i in range(petalas):
            a = 2 * math.pi * i / petalas
            f = m @ Vector((math.cos(a), math.sin(a), 0))
            b = m @ Vector((-math.sin(a), math.cos(a), 0))
            temp = bmesh.new()
            w = math.pi * r / petalas * 0.86
            def pt(raio, z, lado):
                return temp.verts.new(p + f * raio + d * z + b * lado)
            v = [pt(r * 1.06, -0.25, -w), pt(r * 1.06, -0.25, w), pt(r * 0.88, 0.5 * r, w * 0.72), pt(r * 0.88, 0.5 * r, -w * 0.72)]
            u = [pt(r * 0.97, -0.25, -w), pt(r * 0.97, -0.25, w), pt(r * 0.82, 0.5 * r, w * 0.72), pt(r * 0.82, 0.5 * r, -w * 0.72)]
            temp.faces.new(v)
            temp.faces.new(u[::-1])
            for i2 in range(4):
                j2 = (i2 + 1) % 4
                temp.faces.new((v[i2], u[i2], u[j2], v[j2]))
            self._juntar("Metal", temp, Matrix.Identity(4))

    def canhao(self, pos, comprido, r, direcao=(0, 1, 0)):
        """Canhão longo com camisa de resfriamento e freio de boca."""
        d = Vector(direcao).normalized()
        p = Vector(pos)
        self.torno(
            "Escuro",
            [(0, -1.2), (r * 2.1, -1.1), (r * 2.4, -0.7), (r * 2.4, 0.5), (r * 1.9, 0.9), (r * 1.35, 1.05), (r * 1.35, comprido * 0.5),
             (r, comprido * 0.53), (r, comprido * 0.86), (r * 1.5, comprido * 0.88), (r * 1.5, comprido), (r * 0.8, comprido),
             (r * 0.7, comprido * 0.93), (0, comprido * 0.93)],
            p, d, 22,
        )
        self.cilindro("Luz", r * 0.68, 0.04, p + d * comprido * 0.935, d, lados=18, chanfro=0)
        for i in range(5):
            self.anel("Metal", r * 1.38, r * 0.16, p + d * (1.2 + (comprido * 0.5 - 1.3) * i / 4), d, lados=22, tubo=6)
        for i in range(4):
            a = math.pi / 4 + math.pi / 2 * i
            m = self._virar(d) @ Vector((math.cos(a) * r * 1.5, math.sin(a) * r * 1.5, 0))
            self.haste("Metal", p + m + d * comprido * 0.89, p + m + d * comprido * 0.99, r * 0.25, lados=6)
        self.anel("Metal", r * 2.42, r * 0.14, p - d * 0.1, d, lados=26, tubo=6)

    # ---- cabeça do piloto ----

    def _forma(self, mat, secoes, pos, s, lados=20):
        """Forma fechada feita de fatias: (altura, meia largura, frente, trás, quadrado)."""
        x, y, z = pos
        temp = bmesh.new()
        voltas = []
        for h, larg, frente, tras, q in secoes:
            volta = []
            for i in range(lados):
                a = 2 * math.pi * i / lados
                c, n = math.cos(a), math.sin(a)
                px = math.copysign(abs(c) ** q, c) * larg
                py = math.copysign(abs(n) ** q, n) * (frente if n > 0 else tras)
                volta.append(temp.verts.new((x + px * s, y + py * s, z + h * s)))
            voltas.append(volta)
        for a, b in zip(voltas, voltas[1:]):
            for i in range(lados):
                temp.faces.new((a[i], a[(i + 1) % lados], b[(i + 1) % lados], b[i]))
        temp.faces.new(voltas[0])
        temp.faces.new(voltas[-1])
        bmesh.ops.recalc_face_normals(temp, faces=temp.faces[:])
        arvore = BVHTree.FromBMesh(temp)
        self._juntar(mat, temp, Matrix.Identity(4))
        return arvore

    def _cunha(self, mat, pontos, pos, s, fundo=0.2):
        """Peça chata cortada na forma dos pontos, virada para a frente."""
        x, y, z = pos
        temp = bmesh.new()
        f = [temp.verts.new((x + a * s, y + (b + 0.03) * s, z + c * s)) for a, b, c in pontos]
        t = [temp.verts.new((x + a * s, y + (b - fundo) * s, z + c * s)) for a, b, c in pontos]
        temp.faces.new(f)
        temp.faces.new(t[::-1])
        for i in range(len(f)):
            j = (i + 1) % len(f)
            temp.faces.new((f[i], t[i], t[j], f[j]))
        self._juntar(mat, temp, Matrix.Identity(4))

    def cabeca(self, pos, s=1.0, rosto="olhos", mochila=False, listras=0, gola=True):
        """Capacete de piloto alienígena, com quatro rostos (desenho nosso)."""
        s *= 0.95
        x, y, z = pos[0], pos[1], pos[2] - 0.12 * s
        pos = (x, y, z)

        def p(a, b, c):
            return (x + a * s, y + b * s, z + c * s)

        cranio = [(-0.2, 0.86, 0.72, 1.0, 0.9), (0.1, 1.0, 0.86, 1.25, 0.9), (0.45, 1.03, 0.92, 1.5, 0.92), (0.8, 0.96, 0.82, 1.6, 0.95),
                  (1.08, 0.78, 0.6, 1.5, 1), (1.26, 0.5, 0.3, 1.2, 1), (1.34, 0.2, 0.05, 0.8, 1)]
        if rosto == "ciclope":
            cranio = [(h, l * 0.94, f, t * 0.8, 0.8) for h, l, f, t, _ in cranio]
        elif rosto == "mascara":
            cranio = [(h, l * 1.06, f, t * 0.86, 1) for h, l, f, t, _ in cranio]
        arvore = self._forma("Escuro", cranio, pos, s)
        self._forma("Metal", [(-0.95, 0.36, 0.75, 0.3, 0.8), (-0.8, 0.56, 0.98, 0.5, 0.75), (-0.45, 0.8, 1.02, 0.8, 0.8), (-0.12, 0.92, 0.9, 0.95, 0.85)], pos, s)
        self.torno("Escuro", [(0.55 * s, -1.7 * s), (0.62 * s, -1.3 * s), (0.5 * s, -0.9 * s), (0.55 * s, -0.5 * s)], p(0, -0.1, 0), lados=14)
        self.anel("Metal", 0.6 * s, 0.09 * s, p(0, -0.1, -1.3), lados=16, tubo=5)
        if gola:
            g = p(0, -0.2, -1.55)
            self.torno("Escuro", [(1.0 * s, -0.75 * s), (1.6 * s, -0.7 * s), (1.56 * s, -0.1 * s), (1.45 * s, 0.32 * s), (1.22 * s, 0.34 * s), (1.12 * s, 0.05 * s), (0.5 * s, -0.1 * s)], g, lados=26)
            self.torno("Metal", [(1.46 * s, 0.3 * s), (1.42 * s, 0.42 * s), (1.24 * s, 0.42 * s), (1.2 * s, 0.32 * s)], g, lados=26)
            for i in range(10):
                a = 2 * math.pi * (i + 0.5) / 10
                self.caixa("Metal" if i % 2 else "Escuro", (0.16 * s, 0.6 * s, 0.6 * s), (g[0] + 1.56 * s * math.cos(a), g[1] + 1.56 * s * math.sin(a), g[2] - 0.32 * s), giro=(0, 0, math.degrees(a)), chanfro=0.04)
        if rosto == "olhos":
            for l in (-1, 1):
                self._cunha("Luz", [(l * a, b, c) for a, b, c in ((0.1, 0.99, 0.02), (0.72, 0.72, 0.3), (0.86, 0.5, 0.27), (0.7, 0.74, 0.06), (0.14, 1.03, -0.12))], pos, s)
                self.caixa("Escuro", (0.95 * s, 0.34 * s, 0.16 * s), p(l * 0.45, 0.84, 0.32), giro=(-12, l * -22, l * -26), chanfro=0.05)
            for i in range(5):
                self.caixa("Escuro", (0.07 * s, 0.12 * s, 0.34 * s), p((i - 2) * 0.13, 1.0, -0.52), chanfro=0.02)
        elif rosto == "fenda":
            for l in (-1, 1):
                self._cunha("Luz", [(l * a, b, c) for a, b, c in ((0, 1.02, -0.02), (0.55, 0.86, 0.16), (0.92, 0.42, 0.22), (0.9, 0.46, 0.08), (0.5, 0.9, 0.0), (0, 1.04, -0.2))], pos, s)
                self._cunha("Escuro", [(l * a, b, c) for a, b, c in ((0, 1.14, 0.14), (0.6, 0.94, 0.32), (1.02, 0.42, 0.4), (0.98, 0.46, 0.22), (0.56, 0.97, 0.17), (0, 1.16, -0.02))], pos, s, 0.4)
                self._cunha("Metal", [(l * a, b, c) for a, b, c in ((0.04, 1.14, -0.24), (0.5, 0.98, -0.1), (0.62, 0.86, -0.5), (0.2, 1.08, -1.0), (0.04, 1.12, -1.0))], pos, s, 0.4)
        elif rosto == "mascara":
            for l in (-1, 1):
                self.torno("Escuro", [(0.4 * s, -0.4 * s), (0.42 * s, 0), (0.36 * s, 0.08 * s), (0.27 * s, 0.06 * s), (0.25 * s, -0.04 * s)], p(l * 0.44, 0.92, 0.06), (l * 0.25, 1, 0), 16)
                self.cilindro("Luz", 0.27 * s, 0.05 * s, p(l * 0.44, 0.93, 0.06), (l * 0.25, 1, 0), lados=16, chanfro=0)
                self.caixa("Escuro", (0.85 * s, 0.3 * s, 0.14 * s), p(l * 0.46, 0.86, 0.46), giro=(-10, l * -12, l * -16), chanfro=0.04)
            self.torno("Metal", [(0.42 * s, -0.5 * s), (0.4 * s, 0), (0.33 * s, 0.22 * s), (0.2 * s, 0.24 * s), (0, 0.18 * s)], p(0, 0.95, -0.6), (0, 1, -0.3), 14)
            for i in range(3):
                self.caixa("Escuro", (0.4 * s, 0.06 * s, 0.05 * s), p(0, 1.2, -0.56 - i * 0.12), chanfro=0.01)
        elif rosto == "ciclope":
            self.torno("Escuro", [(0.7 * s, -0.5 * s), (0.72 * s, 0.02 * s), (0.62 * s, 0.14 * s), (0.5 * s, 0.1 * s), (0.44 * s, -0.08 * s)], p(0, 0.88, 0.12), lados=22, direcao=(0, 1, 0.05))
            self.cilindro("Luz", 0.46 * s, 0.05 * s, p(0, 0.86, 0.12), (0, 1, 0.05), lados=20, chanfro=0)
            self.torno("Escuro", [(0.2 * s, -0.1 * s), (0.17 * s, 0.05 * s), (0, 0.1 * s)], p(0, 0.9, 0.12), (0, 1, 0.05), 12)
            for i in range(6):
                a = math.radians(30 + i * 60)
                self.haste("Metal", p(0.2 * math.cos(a), 0.94, 0.12 + 0.2 * math.sin(a)), p(0.5 * math.cos(a), 0.94, 0.12 + 0.5 * math.sin(a)), 0.035 * s, lados=5)
        for l in (-1, 1):
            if rosto != "fenda":
                self.cilindro("Escuro", 0.24 * s, 0.34 * s, p(l * 0.42, 0.98, -0.62), (l * 0.5, 1, -0.25), lados=12, chanfro=0.04)
                self.anel("Metal", 0.22 * s, 0.045 * s, p(l * 0.5, 1.14, -0.66), (l * 0.5, 1, -0.25), lados=14, tubo=5)
            self.cano("Escuro", [p(l * 0.6, 0.95, -0.75), p(l * 1.05, 0.7, -1.0), p(l * 1.15, -0.1, -1.15), p(l * 0.9, -0.8, -1.5)], 0.1 * s, lados=6, passos=4)
            self.cilindro("Metal", 0.34 * s, 0.2 * s, p(l * 1.0, -0.2, 0.2), (1, 0, 0), lados=16, chanfro=0.05)
            self.cilindro("Escuro", 0.2 * s, 0.28 * s, p(l * 1.02, -0.2, 0.2), (1, 0, 0), lados=12, chanfro=0.04)
        if listras:
            # Listras acesas, da testa até a nuca: mostram o grupo do OVNI.
            centro = Vector(p(0, -0.3, 0.3))
            for n in range(listras):
                dx = (n - (listras - 1) / 2) * 0.33 * s
                for i in range(9):
                    a = math.radians(38 + i * 14)
                    d = Vector((0, math.cos(a), math.sin(a)))
                    meio = centro + Vector((dx, 0, 0))
                    lugar, normal, _, _ = arvore.ray_cast(meio + d * 4 * s, -d)
                    if lugar:
                        giro = math.degrees(math.atan2(-normal.y, normal.z))
                        self.caixa("Escuro", (0.25 * s, 0.4 * s, 0.1 * s), lugar, giro=(giro, 0, 0), chanfro=0.02)
                        self.caixa("Luz", (0.15 * s, 0.33 * s, 0.17 * s), lugar, giro=(giro, 0, 0), chanfro=0.02)
        else:
            self.cano("Metal", [p(0, 0.75, 0.85), p(0, 0.2, 1.3), p(0, -0.7, 1.36), p(0, -1.4 if rosto == "olhos" else -1.1, 0.95)], 0.09 * s, lados=6, passos=4)
        if mochila:
            self.caixa("Escuro", (2.9 * s, 1.0 * s, 3.2 * s), p(0, -2.1, 0.3), chanfro=0.3 * s, afinar=(0.8, 0.9))
            for l in (-1, 1):
                self.cano("Escuro", [p(l * 0.6, -1.7, 1.4), p(l * 0.75, -1.2, 1.7), p(l * 0.7, -0.7, 1.1)], 0.12 * s, lados=6, passos=4)

    def piloto(self, pos, s=1.0):
        self.cabeca((pos[0], pos[1], pos[2] + 0.12 * s), s / 0.95, "olhos", gola=False)

    # ---- blindagem automática: cobre as formas simples com placas separadas ----

    def _semente(self, *numeros):
        return random.Random(str([round(abs(v), 1) for v in numeros]))

    def _chapa(self, mat, f, a0, a1, b0, b1, na=1, nb=1, alto=0.1, folga=0.045, quina=0.06):
        """Chapa que acompanha a superfície f(a, b) -> (ponto, para fora)."""
        temp = bmesh.new()
        ma, mb = (a0 + a1) / 2, (b0 + b1) / 2
        la = (f(a1, mb)[0] - f(a0, mb)[0]).length or 1
        lb = (f(ma, b1)[0] - f(ma, b0)[0]).length or 1
        if min(la, lb) < 0.3:
            temp.free()
            return

        def volta(tira, h):
            ia, ib = tira / la * (a1 - a0), tira / lb * (b1 - b0)
            grade = []
            for j in range(nb + 1):
                b = b0 + ib + (b1 - b0 - 2 * ib) * j / nb
                linha = []
                for i in range(na + 1):
                    ponto, fora = f(a0 + ia + (a1 - a0 - 2 * ia) * i / na, b)
                    linha.append(temp.verts.new(ponto + fora * h))
                grade.append(linha)
            return grade

        cima, baixo = volta(folga + quina, alto), volta(folga, -0.03)
        for j in range(nb):
            for i in range(na):
                temp.faces.new((cima[j][i], cima[j][i + 1], cima[j + 1][i + 1], cima[j + 1][i]))

        def borda(g):
            return g[0][:-1] + [l[-1] for l in g[:-1]] + g[-1][:0:-1] + [l[0] for l in g[:0:-1]]

        bc, bb = borda(cima), borda(baixo)
        for i in range(len(bc)):
            j = (i + 1) % len(bc)
            temp.faces.new((bb[i], bb[j], bc[j], bc[i]))
        temp.normal_update()
        meio = temp.faces[:][0]
        if meio.normal.dot(f(ma, mb)[1]) < 0:
            bmesh.ops.reverse_faces(temp, faces=temp.faces[:])
        malha = bpy.data.meshes.new("temp")
        temp.to_mesh(malha)
        temp.free()
        self.malhas[mat].from_mesh(malha)
        bpy.data.meshes.remove(malha)

    def _painel(self, f, a0, a1, b0, b1, s, na=1, nb=1, grade=True):
        """Escolhe o que vai num pedaço do casco: chapa, grade de ar, máquina ou luz."""
        ma, mb = (a0 + a1) / 2, (b0 + b1) / 2
        la, lb = (f(a1, mb)[0] - f(a0, mb)[0]).length, (f(ma, b1)[0] - f(ma, b0)[0]).length
        if min(la, lb) < 0.35:
            return
        sorte = s.random()
        if grade and sorte < 0.13 and min(la, lb) > 0.7:
            # Grade de ar: ripas de metal.
            n = max(3, min(6, int(lb / 0.24)))
            for i in range(n):
                self._chapa("Metal", f, a0, a1, b0 + (b1 - b0) * i / n, b0 + (b1 - b0) * (i + 0.8) / n, na, 1, 0.07, 0.02, 0.03)
            return
        if grade and sorte < 0.25 and min(la, lb) > 0.7:
            # Buraco com a máquina aparecendo.
            for _ in range(5):
                u, v = s.uniform(0.1, 0.6), s.uniform(0.1, 0.6)
                w, h = s.uniform(0.25, 0.4), s.uniform(0.2, 0.4)
                self._chapa(s.choice(("Metal", "Escuro")), f, a0 + (a1 - a0) * u, a0 + (a1 - a0) * (u + w), b0 + (b1 - b0) * v, b0 + (b1 - b0) * (v + h), 1, 1, s.uniform(0.06, 0.22), 0.0, 0.03)
            return
        mat = "Metal" if s.random() < 0.2 else "Escuro"
        alto = s.uniform(0.07, 0.15)
        self._chapa(mat, f, a0, a1, b0, b1, na, nb, alto)
        if min(la, lb) > 1.0 and s.random() < 0.45:
            # Tampa pequena em cima da chapa.
            def g(a, b):
                ponto, fora = f(a, b)
                return ponto + fora * alto, fora

            u, v = s.uniform(0.15, 0.5), s.uniform(0.15, 0.5)
            self._chapa("Metal" if mat == "Escuro" and s.random() < 0.5 else "Escuro", g, a0 + (a1 - a0) * u, a0 + (a1 - a0) * (u + 0.33), b0 + (b1 - b0) * v, b0 + (b1 - b0) * (v + 0.3), 1, 1, 0.07, 0.0, 0.03)

    def _repartir(self, f, a0, a1, b0, b1, s, alvo):
        """Corta uma face em pedaços desiguais."""
        ma, mb = (a0 + a1) / 2, (b0 + b1) / 2
        la, lb = (f(a1, mb)[0] - f(a0, mb)[0]).length, (f(ma, b1)[0] - f(ma, b0)[0]).length
        if max(la, lb) < alvo * s.uniform(0.9, 1.5):
            self._painel(f, a0, a1, b0, b1, s)
        elif la > lb:
            m = a0 + (a1 - a0) * s.uniform(0.36, 0.64)
            self._repartir(f, a0, m, b0, b1, s, alvo)
            self._repartir(f, m, a1, b0, b1, s, alvo)
        else:
            m = b0 + (b1 - b0) * s.uniform(0.36, 0.64)
            self._repartir(f, a0, a1, b0, m, s, alvo)
            self._repartir(f, a0, a1, m, b1, s, alvo)

    def caixa(self, mat, tamanho, pos, giro=(0, 0, 0), chanfro=0.12, afinar=None):
        super().caixa(mat, tamanho, pos, giro, chanfro, afinar)
        ordem = sorted(tamanho)
        if mat != "Escuro" or ordem[1] < 1.25 or ordem[2] < 1.5:
            return
        esq = pos[0] < -0.01
        lado = -1 if esq else 1
        px, gy, gz = pos[0] * lado, giro[1] * lado, giro[2] * lado
        m = (
            Matrix.Translation((px, pos[1], pos[2]))
            @ Matrix.Rotation(math.radians(gz), 4, "Z")
            @ Matrix.Rotation(math.radians(gy), 4, "Y")
            @ Matrix.Rotation(math.radians(giro[0]), 4, "X")
        )
        if esq:
            m = Matrix.Scale(-1, 4, (1, 0, 0)) @ m
        fx, fy = afinar or (1, 1)
        c = min(chanfro, ordem[0] * 0.3)
        t = [v / 2 for v in tamanho]
        s = self._semente(*tamanho, *pos)

        def canto(x, y, z):
            k = (z + 1) / 2
            return Vector((x * t[0] * (1 + (fx - 1) * k), y * t[1] * (1 + (fy - 1) * k), z * t[2]))

        for eixo in range(3):
            for sinal in (-1, 1):
                i, j = [k for k in range(3) if k != eixo]
                if min(tamanho[i], tamanho[j]) - 2 * c < 0.6:
                    continue

                def f(a, b, eixo=eixo, sinal=sinal, i=i, j=j):
                    def q(a, b):
                        v = [0, 0, 0]
                        v[eixo], v[i], v[j] = sinal, a * (1 - c / t[i]), b * (1 - c / t[j])
                        return m @ canto(*v)

                    o = q(a, b)
                    n = (q(a + 0.01, b) - o).cross(q(a, b + 0.01) - o).normalized()
                    fora = o - m @ Vector((0, 0, 0))
                    return o, n if n.dot(fora) > 0 else -n

                self._repartir(f, -1, 1, -1, 1, s, 1.45)

    def _girado(self, perfil, m):
        """Chapas em volta de um corpo redondo; perfil(b) -> (raio, altura), b de 0 a 1."""

        def f(a, b):
            def q(a, b):
                r, h = perfil(b)
                return m @ Vector((r * math.cos(a), r * math.sin(a), h))

            o = q(a, b)
            e = 0.004 if b < 0.99 else -0.004
            r, h = perfil(b)
            r2, h2 = perfil(b + e)
            n = Vector(((h2 - h), -(r2 - r), 0)).normalized() * (1 if e > 0 else -1)
            return o, (m.to_3x3() @ Vector((n.x * math.cos(a), n.x * math.sin(a), n.y))).normalized()

        return f

    def cilindro(self, mat, r, altura, pos, direcao=(0, 0, 1), r2=None, lados=20, chanfro=0.08):
        super().cilindro(mat, r, altura, pos, direcao, r2, lados, chanfro)
        rf = r if r2 is None else r2
        if mat != "Escuro" or max(r, rf) < 1.4 or min(r, rf) < 0.7:
            return
        m = Matrix.Translation(pos) @ self._virar(direcao)
        s = self._semente(r, altura, *pos)
        c = min(chanfro, altura * 0.3) / altura
        if altura > 0.55:
            f = self._girado(lambda b: (r + (rf - r) * b, (b - 0.5) * altura), m)
            n = max(6, round(2 * math.pi * max(r, rf) / 1.5))
            linhas = max(1, round(altura / 1.5))
            for j in range(linhas):
                giro = s.random() * 6
                for i in range(n):
                    a = giro + 2 * math.pi * i / n
                    b0, b1 = c + (1 - 2 * c) * j / linhas, c + (1 - 2 * c) * (j + 1) / linhas
                    self._painel(f, a, a + 2 * math.pi / n, b0, b1, s, 2)
        # Tampas largas também ganham chapas em anel.
        for raio, ponta in ((r, -1), (rf, 1)):
            if raio < 2.2:
                continue
            r0, r1 = raio * 0.45, raio - min(chanfro, 0.3)
            f = self._girado(lambda b, r0=r0, r1=r1, p=ponta: ((r1 + (r0 - r1) * b if p > 0 else r0 + (r1 - r0) * b), p * altura / 2), m)
            linhas = max(1, round((r1 - r0) / 1.4))
            for j in range(linhas):
                rm = r1 + (r0 - r1) * (j + 0.5) / linhas if ponta > 0 else r0 + (r1 - r0) * (j + 0.5) / linhas
                n = max(6, round(2 * math.pi * rm / 1.7))
                giro = s.random() * 6
                for i in range(n):
                    a = giro + 2 * math.pi * i / n
                    self._painel(f, a, a + 2 * math.pi / n, j / linhas, (j + 1) / linhas, s, 2)

    def esfera(self, mat, raios, pos, lados=20, aneis=12, cortar=None):
        super().esfera(mat, raios, pos, lados, aneis, cortar)
        if mat != "Escuro" or cortar is not None or max(raios) < 1.0:
            return
        s = self._semente(*raios, *pos)
        R = Vector(raios)

        def f(a, b):
            n = Vector((math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b)))
            fora = Vector((n.x / R.x, n.y / R.y, n.z / R.z)).normalized()
            return Vector(pos) + Vector((n.x * R.x, n.y * R.y, n.z * R.z)), fora

        grande = max(raios)
        linhas = max(3, min(7, round(math.pi * (R.x + R.z) / 2 / 1.9)))
        lim = math.radians(76)
        for j in range(linhas):
            b0, b1 = -lim + 2 * lim * j / linhas, -lim + 2 * lim * (j + 1) / linhas
            n = max(5, round(2 * math.pi * grande * math.cos((b0 + b1) / 2) / (1.7 if grande < 5 else 2.5)))
            giro = s.random() * 6
            for i in range(n):
                a = giro + 2 * math.pi * i / n
                self._painel(f, a, a + 2 * math.pi / n, b0, b1, s, 3, 2, grade=grande > 2)

    def haste(self, mat, a, b, r1, r2=None, lados=10):
        r2 = r1 if r2 is None else r2
        a, b = Vector(a), Vector(b)
        comprido = (b - a).length
        if mat != "Escuro" or r1 < 0.34 or comprido < 1.1 or r2 < 0.25:
            return super().haste(mat, a, b, r1, r2, lados)
        # Braço mecânico: miolo fino, duas mangas blindadas e um pistão.
        super().haste("Metal", a, b, r1 * 0.55, r2 * 0.55, 8)

        def r(t):
            return r1 + (r2 - r1) * t

        d = (b - a).normalized()
        for t0, t1, k in ((0.06, 0.46, 1.08), (0.54, 0.94, 1.0)):
            n = 8
            self.torno(
                "Escuro",
                [(r(t0) * 0.6, 0), (r(t0) * 0.98 * k, 0), (r(t0) * 1.12 * k, 0.14 * (t1 - t0) * comprido), (r(t1) * 1.08 * k, 0.8 * (t1 - t0) * comprido),
                 (r(t1) * 0.86 * k, (t1 - t0) * comprido), (r(t1) * 0.55, (t1 - t0) * comprido)],
                a.lerp(b, t0), d, n,
            )
        self.anel("Metal", r(0.5) * 0.72, r(0.5) * 0.12, a.lerp(b, 0.5), d, lados=12, tubo=5)
        lado = d.cross(Vector((0, 0, 1)))
        lado = lado.normalized() if lado.length > 0.1 else Vector((0, 1, 0))
        cima = lado.cross(d)
        if cima.z < 0:
            cima = -cima
        for l in (-1, 1):
            f = (cima + lado * 0.55 * l).normalized()
            p, q, m = a.lerp(b, 0.12) + f * r(0.12) * 1.3, a.lerp(b, 0.88) + f * r(0.88) * 1.3, a.lerp(b, 0.55) + f * r(0.5) * 1.3
            super().haste("Escuro", p, m, r1 * 0.17, lados=6)
            super().haste("Metal", m, q, r1 * 0.1, lados=6)

    def perna(self, pontos, r, garra=True):
        n = len(pontos) - 1
        for i in range(n):
            f1, f2 = 1 - 0.55 * i / n, 1 - 0.55 * (i + 1) / n
            a, b = Vector(pontos[i]), Vector(pontos[i + 1])
            if i == n - 1 and garra:
                # Pé: esporão blindado, com uma unha de cada lado.
                self.haste("Escuro", a, a.lerp(b, 0.55), r * f1, r * f2 * 0.8)
                d = (b - a).normalized()
                lado = d.cross(Vector((0, 0, 1)))
                lado = lado.normalized() if lado.length > 0.1 else Vector((1, 0, 0))
                super().haste("Metal", a.lerp(b, 0.5), b, r * f2 * 0.75, 0.03, lados=6)
                for l in (-1, 1):
                    super().haste("Metal", a.lerp(b, 0.5) + lado * l * r * 0.3, a.lerp(b, 0.85) + lado * l * r * 0.75, r * f2 * 0.42, 0.02, lados=5)
                continue
            self.haste("Escuro", a, b, r * f1, r * f2 * 0.85)
            eixo = (b - a).cross(Vector((0, 0, 1)))
            eixo = eixo.normalized() if eixo.length > 0.01 else Vector((1, 0, 0))
            k = r * f2
            self.torno("Escuro", [(k * 0.5, -k * 1.15), (k * 1.25, -k * 1.1), (k * 1.4, -k * 0.6), (k * 1.4, k * 0.6), (k * 1.25, k * 1.1), (k * 0.5, k * 1.15)], b, eixo, 14)
            for l in (-1, 1):
                self.anel("Metal", k * 0.98, k * 0.13, b + eixo * l * k * 1.14, eixo, lados=14, tubo=5)
                self.cilindro("Metal", k * 0.42, k * 0.3, b + eixo * l * k * 1.2, eixo, lados=8, chanfro=0.03)

    def anel(self, mat, R, r, pos, direcao=(0, 0, 1), lados=32, tubo=8, achatar=1.0):
        if mat == "Luz":
            tubo = 4
        super().anel(mat, R, r, pos, direcao, lados, tubo, achatar)
        if mat == "Escuro" and R > 3 and r > 0.25:
            # Aro grande: segmentos blindados em volta.
            m = Matrix.Translation(pos) @ self._virar(direcao)
            n = round(2 * math.pi * R / 1.5)
            q = r * 1.12
            ap = q * achatar

            def f(a, b):
                fora = Vector((math.cos(b) * math.cos(a), math.cos(b) * math.sin(a), math.sin(b)))
                return m @ Vector(((R + q * math.cos(b)) * math.cos(a), (R + q * math.cos(b)) * math.sin(a), ap * math.sin(b))), m.to_3x3() @ fora

            for i in range(n):
                a = 2 * math.pi * i / n
                self._chapa("Metal" if i % 4 == 0 else "Escuro", f, a, a + 2 * math.pi / n, -1.9, 1.9, 2, 5, 0.1)

    def farol(self, pos, r, direcao=(0, 1, 0), fundo=1.0, garras=0):
        """Para trás e para baixo vira turbina; para a frente, canhão de energia."""
        d = Vector(direcao).normalized()
        p = Vector(pos)
        if d.y < -0.5 or d.z < -0.7:
            self.motor(p + d * fundo * 0.5, r, d, fundo=max(fundo, r * 1.1), petalas=10)
            return
        b = p + d * fundo * 0.5
        c = max(fundo, r * 1.2)
        self.torno(
            "Escuro",
            [(0, -c * 1.1), (r * 0.5, -c * 1.1), (r * 0.72, -c * 0.85), (r * 0.78, -c * 0.62), (r * 1.0, -c * 0.55), (r * 1.04, -c * 0.2),
             (r * 0.9, -c * 0.16), (r * 0.9, r * 0.12), (r * 1.08, r * 0.16), (r * 1.08, r * 0.42), (r * 0.98, r * 0.5), (r * 0.8, r * 0.5),
             (r * 0.74, r * 0.1), (r * 0.62, r * 0.06), (r * 0.58, -r * 0.35), (r * 0.44, -r * 0.4), (0, -r * 0.42)],
            b, d, 22,
        )
        self.anel("Metal", r * 0.89, r * 0.06, b + d * r * 0.5, d, lados=22, tubo=5)
        self.anel("Metal", r * 0.8, r * 0.07, b - d * c * 0.72, d, lados=18, tubo=5)
        self.anel("Luz", r * 0.67, r * 0.045, b + d * r * 0.1, d, lados=20)
        self.torno("Luz", [(0, r * 0.1), (r * 0.2, r * 0.02), (r * 0.36, -r * 0.1)], b - d * r * 0.36, d, 14)
        m = self._virar(d)
        for i in range(8):
            a = 2 * math.pi * i / 8
            f = m @ Vector((math.cos(a), math.sin(a), 0))
            super().haste("Metal", b + f * r * 0.96 - d * r * 0.3, b + f * r * 0.96 + d * r * 0.2, r * 0.085, lados=5)
        for i in range(garras):
            a = 2 * math.pi * (i + 0.5) / garras
            f = m @ Vector((math.cos(a), math.sin(a), 0))
            k = b + f * r * 1.45 + d * r * 0.35
            super().haste("Escuro", b + f * r * 1.0 - d * r * 0.2, k, r * 0.17, r * 0.15, lados=6)
            super().haste("Metal", k, b + f * r * 1.05 + d * r * 1.1, r * 0.15, 0.03, lados=6)

    def cratera(self, pos, r, altura=1.4):
        x, y, z = pos
        self.cilindro("Escuro", r * 0.62, altura, (x, y, z - altura / 2), r2=r * 0.95, lados=28, chanfro=0.05)
        self.torno("Escuro", [(r * 0.6, -0.1), (r * 1.0, -0.2), (r * 1.08, 0.05), (r * 1.0, r * 0.18), (r * 0.8, r * 0.18), (r * 0.74, 0), (r * 0.6, -0.1)], pos, lados=30)
        self.anel("Metal", r * 0.92, r * 0.05, (x, y, z + r * 0.18), lados=30, tubo=5)

    # ---- cascos e asas de nave ----

    def fuselagem(self, secoes, pos=(0, 0, 0), alvo=1.5, lados=24):
        """Casco comprido. secoes, de trás para a frente: (y, meia largura, cima, baixo, quadrado)."""
        P = Vector(pos)
        ys = [c[0] for c in secoes]

        def corte(b):
            y = ys[0] + (ys[-1] - ys[0]) * b
            for u, v in zip(secoes, secoes[1:]):
                if y <= v[0] + 1e-6:
                    t = (y - u[0]) / (v[0] - u[0])
                    t = 0.6 * t + 0.4 * t * t * (3 - 2 * t)
                    return [y] + [u[k] + (v[k] - u[k]) * t for k in range(1, 5)]
            return list(secoes[-1])

        def ponto(a, b, k=1.0):
            y, larg, cima, baixo, q = corte(b)
            c, n = math.cos(a), math.sin(a)
            return P + Vector((math.copysign(abs(c) ** q, c) * larg * k, y, math.copysign(abs(n) ** q, n) * (cima if n > 0 else baixo) * k))

        temp = bmesh.new()
        voltas = [[temp.verts.new(ponto(2 * math.pi * i / lados, j / 16, 0.97)) for i in range(lados)] for j in range(17)]
        for u, v in zip(voltas, voltas[1:]):
            for i in range(lados):
                temp.faces.new((u[i], u[(i + 1) % lados], v[(i + 1) % lados], v[i]))
        temp.faces.new(voltas[0])
        temp.faces.new(voltas[-1])
        self._juntar("Escuro", temp, Matrix.Identity(4))
        comprido = ys[-1] - ys[0]
        linhas = max(3, round(comprido / alvo))
        for lado in (1, -1):
            s = self._semente(comprido, *pos)

            def f(a, b, lado=lado):
                def q(a, b):
                    v = ponto(a, b)
                    v.x = P.x + (v.x - P.x) * lado
                    return v

                o = q(a, b)
                e = 0.01 if b < 0.98 else -0.01
                n = (q(a + 0.02, b) - q(a - 0.02, b)).cross(q(a, b + e) - o).normalized()
                fora = o - P
                fora.y = 0
                return o, n if n.dot(fora) >= 0 else -n

            for j in range(linhas):
                _, larg, cima, baixo, _ = corte((j + 0.5) / linhas)
                n = max(2, round((larg + (cima + baixo) / 2) * 1.6 / alvo))
                d = s.uniform(-0.15, 0.15) if n > 2 else 0
                cortes = [-math.pi / 2] + [-math.pi / 2 + math.pi * i / n + d for i in range(1, n)] + [math.pi / 2]
                for a0, a1 in zip(cortes, cortes[1:]):
                    self._painel(f, a0, a1, j / linhas, (j + 1) / linhas, s, 3, 2)

    def asa(self, raiz, ponta, corda, grosso, luz=False):
        """Asa entre dois pontos. corda e grosso são (na raiz, na ponta)."""
        a, b = Vector(raiz), Vector(ponta)
        rumo = (b - a).normalized()
        frente = Vector((0, 1, 0))
        cima = rumo.cross(frente).normalized()
        if cima.z < 0 or (abs(cima.z) < 0.05 and cima.x < 0):
            cima = -cima
        temp = bmesh.new()
        pontas = []
        for o, c, g in ((a, corda[0], grosso[0]), (b, corda[1], grosso[1])):
            pontas.append([temp.verts.new(o + frente * c * u + cima * g * v) for u, v in ((0.5, 0), (0.28, 0.5), (-0.4, 0.42), (-0.5, 0), (-0.4, -0.42), (0.28, -0.5))])
        for i in range(6):
            temp.faces.new((pontas[0][i], pontas[1][i], pontas[1][(i + 1) % 6], pontas[0][(i + 1) % 6]))
        temp.faces.new(pontas[0])
        temp.faces.new(pontas[1])
        self._juntar("Escuro", temp, Matrix.Identity(4))
        for v in (1, -1):
            s = self._semente(*raiz, *ponta, v)

            def f(t, u, v=v):
                o, c, g = a.lerp(b, t), corda[0] + (corda[1] - corda[0]) * t, grosso[0] + (grosso[1] - grosso[0]) * t
                k = 0.5 + (0.42 - 0.5) * (0.28 - u) / 0.68
                return o + frente * c * u + cima * v * g * k, cima * v

            self._repartir(f, 0.03, 0.97, -0.38, 0.26, s, 1.5)
        # Bordo de ataque de metal, com luz se pedir.
        q, w = a + frente * corda[0] * 0.5, b + frente * corda[1] * 0.5
        super().haste("Metal", q, w, max(0.07, grosso[0] * 0.24), max(0.04, grosso[1] * 0.24), 6)
        if luz:
            m = cima * (grosso[0] + grosso[1]) * 0.25 + frente * (corda[0] + corda[1]) * 0.13 + cima * 0.12
            super().haste("Luz", a.lerp(b, 0.2) + m, a.lerp(b, 0.8) + m, 0.07, lados=6)
