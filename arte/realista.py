# Peças detalhadas para os OVNIs realistas (M15). Usa a mesma classe Ovni de pecas.py.
# Medidas em studs. X = direita, Y = frente, Z = cima.

import math
import random

import bmesh
from mathutils import Matrix, Vector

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

    def torno(self, mat, perfil, pos=(0, 0, 0), direcao=(0, 0, 1), lados=64):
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
            p, d, 40,
        )
        for f in (0.62, 0.34):
            self.anel("Metal", r * 1.0, r * 0.05, p - d * fundo * f, d, lados=40, tubo=6)
        self.torno("Luz", [(0, 0.02), (r * 0.42, 0), (r * 0.6, -0.06), (r * 0.6, -0.12)], p - d * fundo * 0.3, d, 32)
        self.torno("Escuro", [(r * 0.2, -0.1), (r * 0.17, 0.1), (r * 0.08, 0.24), (0, 0.28)], p - d * fundo * 0.28, d, 20)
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

    def piloto(self, pos, s=1.0):
        """Capacete de piloto alienígena: casco liso, visor em cunha e respirador (desenho nosso)."""
        x, y, z = pos

        def forma(mat, secoes, lados=28, tampa=True):
            # secoes: (altura, meia largura, frente, trás, quadrado)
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
            if tampa:
                temp.faces.new(voltas[0])
                temp.faces.new(voltas[-1])
            self._juntar(mat, temp, Matrix.Identity(4))

        # Crânio alongado para trás.
        forma("Escuro", [(-0.2, 0.86, 0.72, 1.0, 0.9), (0.1, 1.0, 0.86, 1.25, 0.9), (0.45, 1.03, 0.92, 1.5, 0.92), (0.8, 0.96, 0.82, 1.6, 0.95),
                         (1.08, 0.78, 0.6, 1.5, 1), (1.26, 0.5, 0.3, 1.2, 1), (1.34, 0.2, 0.05, 0.8, 1)])
        # Queixo e mandíbula de metal.
        forma("Metal", [(-0.95, 0.36, 0.75, 0.3, 0.8), (-0.8, 0.56, 0.98, 0.5, 0.75), (-0.45, 0.8, 1.02, 0.8, 0.8), (-0.12, 0.92, 0.9, 0.95, 0.85)])
        self.torno("Escuro", [(0.55, -1.7), (0.6, -1.3), (0.5, -0.9), (0.55, -0.5)], (x, y - 0.1 * s, z), lados=20)
        # Visor aceso, inclinado para o meio: dá o olhar bravo.
        for l in (-1, 1):
            temp = bmesh.new()
            pts = [(0.1, 0.99, 0.02), (0.72, 0.72, 0.3), (0.86, 0.5, 0.27), (0.7, 0.74, 0.06), (0.14, 1.03, -0.12)]
            f = [temp.verts.new((x + l * a * s, y + (b + 0.03) * s, z + c * s)) for a, b, c in pts]
            t = [temp.verts.new((x + l * a * s, y + (b - 0.2) * s, z + c * s)) for a, b, c in pts]
            temp.faces.new(f)
            temp.faces.new(t[::-1])
            for i in range(5):
                temp.faces.new((f[i], t[i], t[(i + 1) % 5], f[(i + 1) % 5]))
            self._juntar("Luz", temp, Matrix.Identity(4))
            # Sobrancelha blindada em cima do visor.
            self.caixa("Escuro", (0.95 * s, 0.34 * s, 0.16 * s), (x + l * 0.45 * s, y + 0.84 * s, z + 0.32 * s), giro=(-12, l * -22, l * -26), chanfro=0.05)
            # Respiradores e mangueiras.
            self.cilindro("Escuro", 0.24 * s, 0.34 * s, (x + l * 0.42 * s, y + 0.98 * s, z - 0.62 * s), (l * 0.5, 1, -0.25), lados=18, chanfro=0.04)
            self.anel("Metal", 0.22 * s, 0.045 * s, (x + l * 0.5 * s, y + 1.14 * s, z - 0.66 * s), (l * 0.5, 1, -0.25), lados=18, tubo=6)
            self.cano("Escuro", [(x + l * 0.6 * s, y + 0.95 * s, z - 0.75 * s), (x + l * 1.05 * s, y + 0.7 * s, z - 1.0 * s),
                                 (x + l * 1.15 * s, y - 0.1 * s, z - 1.15 * s), (x + l * 0.9 * s, y - 0.8 * s, z - 1.5 * s)], 0.11 * s)
            self.cilindro("Metal", 0.34 * s, 0.2 * s, (x + l * 1.0 * s, y - 0.2 * s, z + 0.2 * s), (1, 0, 0), lados=20, chanfro=0.05)
            self.cilindro("Escuro", 0.2 * s, 0.28 * s, (x + l * 1.02 * s, y - 0.2 * s, z + 0.2 * s), (1, 0, 0), lados=16, chanfro=0.04)
        for i in range(5):
            self.caixa("Escuro", (0.07 * s, 0.12 * s, 0.34 * s), (x + (i - 2) * 0.13 * s, y + 1.0 * s, z - 0.52 * s), chanfro=0.02)
        # Crista do alto até a nuca.
        self.cano("Metal", [(x, y + 0.75 * s, z + 0.85 * s), (x, y + 0.2 * s, z + 1.3 * s), (x, y - 0.7 * s, z + 1.36 * s), (x, y - 1.45 * s, z + 0.95 * s)], 0.09 * s)
