# Monta um grupo de OVNIs e grava .blend, .glb, medidas e fotos.
# Uso: blender --background --python arte/gerar.py -- grupo0 <pasta de saída> [foto]

import importlib
import json
import math
import os
import sys

import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
grupo, saida = sys.argv[sys.argv.index("--") + 1 :][:2]
foto = "foto" in sys.argv
os.makedirs(saida, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
cena = bpy.context.scene
colecao = cena.collection

medidas = {}
grupos = []
for criar in importlib.import_module(grupo).TODOS:
    ovni = criar()
    objetos = ovni.terminar(colecao)
    grupos.append((ovni.nome, objetos))
    medidas[ovni.nome] = {}
    for obj in objetos:
        pontos = [v.co for v in obj.data.vertices]
        menor = Vector([min(p[i] for p in pontos) for i in range(3)])
        maior = Vector([max(p[i] for p in pontos) for i in range(3)])
        centro, tam = (menor + maior) / 2, maior - menor
        # Blender (x, y, z) vira Roblox (x, z, -y).
        medidas[ovni.nome][obj.name.split("_")[1]] = {
            "tamanho": [round(v, 3) for v in (tam.x, tam.z, tam.y)],
            "centro": [round(v, 3) for v in (centro.x, centro.z, -centro.y)],
            "triangulos": len(obj.data.polygons),
        }

with open(os.path.join(saida, f"{grupo}.json"), "w", encoding="utf8") as f:
    json.dump(medidas, f, indent=1)
for nome, partes in medidas.items():
    print("MEDIDA", nome, {k: v["triangulos"] for k, v in partes.items()})

bpy.ops.export_scene.gltf(
    filepath=os.path.join(saida, f"{grupo}.glb"), export_format="GLB", export_yup=True, export_apply=True
)

# Para as fotos e o .blend, espalha os OVNIs numa grade.
COLUNAS = 4
for i, (_, objetos) in enumerate(grupos):
    for obj in objetos:
        obj.location = ((i % COLUNAS) * 21, 0, -(i // COLUNAS) * 15)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(saida, f"{grupo}.blend"), compress=True)

if foto:
    mundo = bpy.data.worlds.new("Mundo")
    mundo.use_nodes = True
    mundo.node_tree.nodes["Background"].inputs[0].default_value = (0.2, 0.15, 0.27, 1)
    mundo.node_tree.nodes["Background"].inputs[1].default_value = 1.2
    cena.world = mundo
    for giro, forca in (((50, 0, 200), 4.5), ((65, 0, 130), 2)):
        sol = bpy.data.objects.new("Sol", bpy.data.lights.new("Sol", "SUN"))
        sol.data.energy = forca
        sol.rotation_euler = [math.radians(a) for a in giro]
        colecao.objects.link(sol)
    camera = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    colecao.objects.link(camera)
    cena.camera = camera
    camera.data.type = "ORTHO"
    linhas = math.ceil(len(grupos) / COLUNAS)
    camera.data.ortho_scale = COLUNAS * 21
    meio = Vector(((COLUNAS - 1) * 10.5, 0, -(linhas - 1) * 7.5))
    # De frente, um pouco de cima e de lado.
    camera.location = meio + Vector((22, 90, 32))
    camera.rotation_euler = (meio - camera.location).to_track_quat("-Z", "Y").to_euler()
    cena.render.engine = "BLENDER_EEVEE_NEXT"
    cena.eevee.taa_render_samples = 16
    cena.view_settings.view_transform = "Standard"
    cena.render.resolution_x, cena.render.resolution_y = 1600, int(1600 * linhas * 16 / (COLUNAS * 21))
    cena.render.filepath = os.path.join(saida, f"{grupo}.png")
    bpy.ops.render.render(write_still=True)
print("PRONTO")
