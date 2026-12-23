# Peças usadas para montar os OVNIs no Blender (M08).
# Medidas em studs. X = direita, Y = frente, Z = cima.
# Cada OVNI vira no máximo três malhas, uma por material: Escuro, Metal e Luz.

import math

import bmesh
import bpy
from mathutils import Matrix, Vector

MATERIAIS = {
    "Escuro": (0.045, 0.048, 0.058, 1),
    "Metal": (0.23, 0.235, 0.26, 1),
    "Luz": (1.0, 0.33, 0.04, 1),
}


def material(nome):
    mat = bpy.data.materials.get(nome)
    if mat:
        return mat
    mat = bpy.data.materials.new(nome)
    mat.use_nodes = True
    mat.diffuse_color = MATERIAIS[nome]
    no = mat.node_tree.nodes["Principled BSDF"]
    no.inputs["Base Color"].default_value = MATERIAIS[nome]
    if nome == "Luz":
        no.inputs["Emission Color"].default_value = MATERIAIS[nome]
        no.inputs["Emission Strength"].default_value = 6
    else:
        no.inputs["Metallic"].default_value = 0.75
        no.inputs["Roughness"].default_value = 0.42
    return mat


class Ovni:
    def __init__(self, nome):
        self.nome = nome
        self.malhas = {m: bmesh.new() for m in MATERIAIS}

    # ---- formas simples ----

    def _virar(self, direcao):
        return Vector(direcao).to_track_quat("Z", "Y").to_matrix().to_4x4()

    def caixa(self, mat, tamanho, pos, giro=(0, 0, 0), chanfro=0.12, afinar=None):
        """Caixa com cantos chanfrados. afinar=(x, y) encolhe a face de cima."""
        temp = bmesh.new()
        bmesh.ops.create_cube(temp, size=1)
        for v in temp.verts:
            if afinar and v.co.z > 0:
                v.co.x *= afinar[0]
                v.co.y *= afinar[1]
            v.co = Vector((v.co.x * tamanho[0], v.co.y * tamanho[1], v.co.z * tamanho[2]))
        c = min(chanfro, min(tamanho) * 0.3)
        if c > 0.01:
            bmesh.ops.bevel(temp, geom=temp.edges[:], offset=c, segments=1, affect="EDGES")
        g = [math.radians(a) for a in giro]
        m = Matrix.Translation(pos) @ Matrix.Rotation(g[2], 4, "Z") @ Matrix.Rotation(g[1], 4, "Y") @ Matrix.Rotation(g[0], 4, "X")
        self._juntar(mat, temp, m)

    def cilindro(self, mat, r, altura, pos, direcao=(0, 0, 1), r2=None, lados=20, chanfro=0.08):
        temp = bmesh.new()
        bmesh.ops.create_cone(
            temp, cap_ends=True, segments=lados, radius1=r, radius2=r if r2 is None else r2, depth=altura
        )
        c = min(chanfro, altura * 0.3, r * 0.3)
        if c > 0.01 and (r2 is None or r2 > 0.1):
            bordas = [e for e in temp.edges if any(len(f.verts) > 4 for f in e.link_faces)]
            bmesh.ops.bevel(temp, geom=bordas, offset=c, segments=1, affect="EDGES")
        self._juntar(mat, temp, Matrix.Translation(pos) @ self._virar(direcao))

    def esfera(self, mat, raios, pos, lados=20, aneis=12, cortar=None):
        """cortar = altura (-1 a 1) abaixo da qual a esfera é achatada."""
        temp = bmesh.new()
        bmesh.ops.create_uvsphere(temp, u_segments=lados, v_segments=aneis, radius=1)
        for v in temp.verts:
            if cortar is not None and v.co.z < cortar:
                v.co.z = cortar
            v.co = Vector((v.co.x * raios[0], v.co.y * raios[1], v.co.z * raios[2]))
        bmesh.ops.remove_doubles(temp, verts=temp.verts[:], dist=0.001)
        self._juntar(mat, temp, Matrix.Translation(pos))

    def anel(self, mat, R, r, pos, direcao=(0, 0, 1), lados=32, tubo=8, achatar=1.0):
        temp = bmesh.new()
        voltas = []
        for i in range(lados):
            a = 2 * math.pi * i / lados
            volta = []
            for j in range(tubo):
                b = 2 * math.pi * (j + 0.5) / tubo
                d = R + r * math.cos(b)
                volta.append(temp.verts.new((d * math.cos(a), d * math.sin(a), r * achatar * math.sin(b))))
            voltas.append(volta)
        for i in range(lados):
            for j in range(tubo):
                k, l = (i + 1) % lados, (j + 1) % tubo
                temp.faces.new((voltas[i][j], voltas[k][j], voltas[k][l], voltas[i][l]))
        self._juntar(mat, temp, Matrix.Translation(pos) @ self._virar(direcao))

    def haste(self, mat, a, b, r1, r2=None, lados=10):
        a, b = Vector(a), Vector(b)
        self.cilindro(mat, r1, (b - a).length, (a + b) / 2, b - a, r2=r2, lados=lados, chanfro=0.05)

    def _juntar(self, mat, temp, matriz):
        bmesh.ops.transform(temp, matrix=matriz, verts=temp.verts[:])
        bmesh.ops.recalc_face_normals(temp, faces=temp.faces[:])
        malha = bpy.data.meshes.new("temp")
        temp.to_mesh(malha)
        temp.free()
        self.malhas[mat].from_mesh(malha)
        bpy.data.meshes.remove(malha)

    # ---- peças prontas ----

    def farol(self, pos, r, direcao=(0, 1, 0), fundo=1.0, garras=0):
        """Turbina com luz no meio."""
        p, d = Vector(pos), Vector(direcao).normalized()
        self.cilindro("Escuro", r, fundo, p, d)
        self.cilindro("Escuro", r * 0.75, fundo * 0.6, p - d * fundo * 0.7, d, r2=r * 0.95)
        self.anel("Metal", r * 0.93, r * 0.14, p + d * fundo * 0.5, d, lados=20, tubo=6)
        self.cilindro("Luz", r * 0.72, 0.16, p + d * (fundo * 0.5 + 0.05), d, chanfro=0)
        self.anel("Escuro", r * 0.42, r * 0.07, p + d * (fundo * 0.5 + 0.15), d, lados=16, tubo=5)
        lado = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0))).normalized()
        cima = lado.cross(d)
        for i in range(garras):
            a = 2 * math.pi * (i + 0.5) / garras
            fora = lado * math.cos(a) + cima * math.sin(a)
            self.haste("Metal", p + fora * r * 0.95, p + fora * r * 1.25 + d * fundo * 0.95, r * 0.13, r * 0.04, lados=6)

    def perna(self, pontos, r, garra=True):
        """Perna ou braço com juntas nos pontos do meio."""
        n = len(pontos) - 1
        for i in range(n):
            f1 = 1 - 0.55 * i / n
            f2 = 1 - 0.55 * (i + 1) / n
            a, b = Vector(pontos[i]), Vector(pontos[i + 1])
            fim = i == n - 1 and garra
            self.haste("Escuro", a, b, r * f1, r * (0.12 if fim else f2 * 0.8))
            if not fim:
                eixo = (b - a).cross(Vector((0, 0, 1)))
                if eixo.length < 0.01:
                    eixo = Vector((1, 0, 0))
                self.cilindro("Metal", r * f2 * 1.35, r * 2.1 * f2, b, eixo, lados=12)
                self.haste("Metal", a.lerp(b, 0.2) + Vector((0, 0, r)), a.lerp(b, 0.8) + Vector((0, 0, r * 0.8)), r * 0.25, lados=6)

    def cabeca(self, pos, s=1.0, rosto="olhos", mochila=False, listras=0):
        """Capacete com rosto de robô (desenho nosso)."""
        x, y, z = pos

        def p(a, b, c):
            return (x + a * s, y + b * s, z + c * s)

        self.cilindro("Escuro", 0.75 * s, 1.0 * s, p(0, 0, -1.35), lados=14)
        self.anel("Metal", 0.78 * s, 0.13 * s, p(0, 0, -1.2), lados=16, tubo=6)
        self.esfera("Escuro", (1.28 * s, 1.4 * s, 1.35 * s), p(0, -0.1, 0.25), cortar=-0.1)
        self.anel("Metal", 1.27 * s, 0.13 * s, p(0, -0.1, 0.15), lados=24, tubo=6)
        self.caixa("Escuro", (2.3 * s, 0.75 * s, 0.22 * s), p(0, 1.15, 0.42), giro=(-14, 0, 0), chanfro=0.08 * s)
        self.caixa("Metal", (1.75 * s, 1.7 * s, 1.45 * s), p(0, 0.2, -0.45), chanfro=0.25 * s)
        for l in (-1, 1):
            self.cilindro("Escuro", 0.48 * s, 0.4 * s, p(l * 1.12, -0.1, -0.2), (1, 0, 0), lados=14)
            self.cilindro("Metal", 0.24 * s, 0.5 * s, p(l * 1.15, -0.1, -0.2), (1, 0, 0), lados=10)
        if rosto == "olhos":
            for l in (-1, 1):
                self.caixa("Luz", (0.5 * s, 0.14 * s, 0.24 * s), p(l * 0.42, 1.07, -0.1), giro=(0, l * 14, 0), chanfro=0.03)
            for i in range(5):
                self.caixa("Escuro", (0.13 * s, 0.14 * s, 0.42 * s), p((i - 2) * 0.26, 1.07, -0.8), chanfro=0.02)
        elif rosto == "fenda":
            self.caixa("Luz", (1.35 * s, 0.14 * s, 0.22 * s), p(0, 1.07, -0.12), chanfro=0.03)
            self.caixa("Escuro", (1.1 * s, 0.25 * s, 0.55 * s), p(0, 1.05, -0.8), chanfro=0.08)
        elif rosto == "mascara":
            for l in (-1, 1):
                self.cilindro("Escuro", 0.37 * s, 0.25 * s, p(l * 0.44, 1.05, -0.08), (0, 1, 0), lados=14)
                self.cilindro("Luz", 0.26 * s, 0.1 * s, p(l * 0.44, 1.2, -0.08), (0, 1, 0), lados=14, chanfro=0)
                self.cilindro("Escuro", 0.27 * s, 0.5 * s, p(l * 0.55, 1.15, -0.95), (l * 0.6, 0.7, -0.35), lados=12)
            self.cilindro("Metal", 0.4 * s, 0.55 * s, p(0, 1.2, -0.85), (0, 1, -0.3), r2=0.3 * s, lados=14)
        elif rosto == "ciclope":
            self.cilindro("Escuro", 0.58 * s, 0.3 * s, p(0, 1.05, -0.2), (0, 1, 0), lados=18)
            self.cilindro("Luz", 0.42 * s, 0.1 * s, p(0, 1.23, -0.2), (0, 1, 0), lados=18, chanfro=0)
        # Listras acesas no capacete, da testa até a nuca: mostram o grupo do OVNI.
        for n in range(listras):
            dx = (n - (listras - 1) / 2) * 0.36
            k = math.sqrt(1 - (dx / 1.28) ** 2)
            for i in range(9):
                a = math.radians(28 + i * 15)
                giro = math.degrees(math.atan2(1.35 * math.cos(a), -1.4 * math.sin(a)))
                lugar = p(dx, -0.1 + 1.42 * k * math.cos(a), 0.25 + 1.37 * k * math.sin(a))
                self.caixa("Luz", (0.2 * s, 0.4 * s, 0.1 * s), lugar, giro=(giro, 0, 0), chanfro=0.02)
        if mochila:
            self.caixa("Escuro", (2.9 * s, 1.0 * s, 3.4 * s), p(0, -1.9, 0.5), chanfro=0.3 * s, afinar=(0.8, 0.9))
            for i in range(4):
                self.caixa("Metal", (1.7 * s, 0.16 * s, 0.14 * s), p(0, -1.38, 0.9 + i * 0.32), chanfro=0.03)

    def cratera(self, pos, r, altura=1.4):
        """Cabine redonda de onde sai a cabeça."""
        x, y, z = pos
        self.cilindro("Escuro", r * 0.62, altura, (x, y, z - altura / 2), r2=r * 0.95, lados=28)
        self.anel("Escuro", r, r * 0.16, (x, y, z), lados=36, achatar=0.7)
        self.anel("Metal", r * 1.02, r * 0.05, (x, y, z + r * 0.1), lados=36, tubo=5)

    def parafusos(self, centro, r, n, direcao=(0, 0, 1), tam=0.13):
        c, d = Vector(centro), Vector(direcao).normalized()
        m = self._virar(d)
        for i in range(n):
            a = 2 * math.pi * i / n
            self.cilindro("Metal", tam, 0.14, c + m @ Vector((math.cos(a) * r, math.sin(a) * r, 0)), d, lados=6, chanfro=0)

    # ---- fim ----

    def terminar(self, colecao):
        objetos = []
        for mat, bm in self.malhas.items():
            if not bm.faces:
                bm.free()
                continue
            bmesh.ops.triangulate(bm, faces=bm.faces[:])
            malha = bpy.data.meshes.new(f"{self.nome}_{mat}")
            bm.to_mesh(malha)
            bm.free()
            malha.materials.append(material(mat))
            malha.shade_smooth()
            malha.set_sharp_from_angle(angle=math.radians(35))
            objeto = bpy.data.objects.new(malha.name, malha)
            colecao.objects.link(objeto)
            objetos.append(objeto)
        return objetos
