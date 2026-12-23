# Junta as medidas do Blender com os números das malhas no Roblox e grava src/shared/Config/Modelos.luau.
# Uso: python arte/passar_para_luau.py medidas.json [outra.json ...]
# Os números das malhas ficam em arte/malhas.json, no formato {"Recruta_Escuro": 123}.

import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
with open(os.path.join(AQUI, "malhas.json"), encoding="utf8") as f:
    malhas = json.load(f)

linhas = [
    "-- Modelos 3D dos OVNIs (M08). Arquivo gerado por arte/passar_para_luau.py: não edite à mão.",
    "-- tamanho e centro em studs; malha é o número dela no Roblox.",
    "",
    "return {",
]
for caminho in sys.argv[1:]:
    with open(caminho, encoding="utf8") as f:
        medidas = json.load(f)
    for ovni, partes in medidas.items():
        linhas.append(f"\t{ovni} = {{")
        for nome, p in partes.items():
            tamanho = ", ".join(str(v) for v in p["tamanho"])
            centro = ", ".join(str(v) for v in p["centro"])
            linhas.append(f"\t\t{nome} = {{")
            linhas.append(f"\t\t\tmalha = {malhas[f'{ovni}_{nome}']},")
            linhas.append(f"\t\t\ttamanho = {{ {tamanho} }},")
            linhas.append(f"\t\t\tcentro = {{ {centro} }},")
            linhas.append("\t\t},")
        linhas.append("\t},")
linhas.append("}")
with open(os.path.join(AQUI, "..", "src", "shared", "Config", "Modelos.luau"), "w", encoding="utf8", newline="\n") as f:
    f.write("\n".join(linhas) + "\n")
