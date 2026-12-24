# Desenha as texturas de metal gasto dos OVNIs (M13). Tudo por conta, sem imagens de fora.
# Uso: python arte/texturas.py <pasta de saída> [tamanho]
# Cada material vira quatro imagens que se repetem sem emenda: cor, relevo, aspereza e metal.

import os
import sys

import numpy as np
from PIL import Image, ImageDraw

saida = sys.argv[1]
LADO = int(sys.argv[2]) if len(sys.argv) > 2 else 1024
os.makedirs(saida, exist_ok=True)


def ruido(semente, forca, esticar=(1, 1)):
    """Manchas de 0 a 1 que se repetem sem emenda. forca maior = manchas maiores."""
    r = np.random.default_rng(semente)
    fy = np.fft.fftfreq(LADO)[:, None] * LADO * esticar[1]
    fx = np.fft.fftfreq(LADO)[None, :] * LADO * esticar[0]
    f = np.sqrt(fx**2 + fy**2)
    f[0, 0] = 1
    onda = np.fft.fft2(r.standard_normal((LADO, LADO))) / f**forca
    onda[0, 0] = 0
    n = np.real(np.fft.ifft2(onda))
    ordem = np.sort(n, axis=None)
    baixo, alto = ordem[int(n.size * 0.005)], ordem[int(n.size * 0.995)]
    return np.clip((n - baixo) / (alto - baixo), 0, 1)


def degrau(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def tela():
    img = Image.new("L", (LADO * 2, LADO * 2), 0)
    return img, ImageDraw.Draw(img)


def pronta(img):
    return np.asarray(img.resize((LADO, LADO), Image.LANCZOS), dtype=float) / 255


def repetir(desenhar):
    """Desenha também nas cópias vizinhas, para a imagem se repetir sem emenda."""
    for dx in (-2 * LADO, 0, 2 * LADO):
        for dy in (-2 * LADO, 0, 2 * LADO):
            desenhar(dx, dy)


def arranhoes(semente, quantos, comprido, largura=1.0):
    r = np.random.default_rng(semente)
    img, d = tela()
    for _ in range(quantos):
        x, y = r.uniform(0, 2 * LADO, 2)
        # Quase todos na mesma direção, como quem raspou voando.
        a = r.normal(0.35, 0.35) if r.random() < 0.7 else r.uniform(0, np.pi)
        c = r.uniform(0.2, 1) * comprido * 2 * LADO
        curva = r.normal(0, 0.12)
        pontos = [(x + np.cos(a + curva * t) * c * t, y + np.sin(a + curva * t) * c * t) for t in np.linspace(0, 1, 7)]
        grosso = max(1, round(r.uniform(0.6, 1.8) * largura * LADO / 512))
        claro = int(r.uniform(110, 255))
        repetir(lambda dx, dy: d.line([(px + dx, py + dy) for px, py in pontos], fill=claro, width=grosso))
    return pronta(img)


def placas(semente):
    """Emendas das placas e rebites. Devolve os riscos, os rebites e o tom de cada placa."""
    r = np.random.default_rng(semente)
    riscos, dr = tela()
    rebites, db = tela()
    tons = Image.new("L", (LADO * 2, LADO * 2), 128)
    dt = ImageDraw.Draw(tons)
    lado = 2 * LADO
    g = max(2, round(lado / 300))
    linhas = [0, 0.27, 0.5, 0.79, 1]
    for i in range(4):
        y1, y2 = linhas[i] * lado, linhas[i + 1] * lado
        cortes = np.sort((np.array([0, 0.3, 0.68]) + r.uniform(0, 0.3)) % 1) * lado
        for j in range(3):
            x1 = cortes[j]
            x2 = cortes[(j + 1) % 3] + (lado if j == 2 else 0)
            tom = int(r.uniform(96, 160))
            def placa(dx, dy):
                dt.rectangle((x1 + dx, y1 + dy, x2 + dx, y2 + dy), fill=tom)
            repetir(placa)
            def borda(dx, dy):
                dr.rectangle((x1 + dx, y1 + dy, x2 + dx, y2 + dy), outline=255, width=g)
                m, b = lado * 0.018, lado * 0.0055
                for k in range(7):
                    for y in (y1 + m, y2 - m):
                        x = x1 + m + (x2 - x1 - 2 * m) * k / 6
                        db.ellipse((x + dx - b, y + dy - b, x + dx + b, y + dy + b), fill=255)
            repetir(borda)
    return pronta(riscos), pronta(rebites), pronta(tons)


def borrar(v, raio):
    f = np.sqrt(np.fft.fftfreq(LADO)[:, None] ** 2 + np.fft.fftfreq(LADO)[None, :] ** 2)
    return np.real(np.fft.ifft2(np.fft.fft2(v) * np.exp(-2 * (np.pi * f * raio) ** 2)))


def misturar(cor, nova, peso):
    return cor * (1 - peso[..., None]) + np.array(nova) * peso[..., None]


def gravar(nome, cor, altura, aspero, metal, relevo):
    dx = (np.roll(altura, -1, 1) - np.roll(altura, 1, 1)) * relevo * LADO / 512
    dy = (np.roll(altura, -1, 0) - np.roll(altura, 1, 0)) * relevo * LADO / 512
    n = np.dstack((-dx, dy, np.ones_like(dx)))
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    imagens = {"Cor": cor, "Relevo": n * 0.5 + 0.5, "Aspereza": aspero, "Metal": metal}
    for tipo, v in imagens.items():
        Image.fromarray((np.clip(v, 0, 1) * 255).astype(np.uint8)).save(
            os.path.join(saida, f"{nome}{tipo}.png"), optimize=True
        )


def casco():
    """Blindagem pintada: tinta lascada, metal aparecendo, ferrugem e fuligem."""
    riscos, rebites, tons = placas(7)
    manchas, fino, grosso = ruido(1, 1.6), ruido(2, 0.7), ruido(3, 2.2)
    perto_da_borda = np.clip(borrar(riscos, LADO / 60) * 3.2, 0, 1)
    lascas = degrau(0.655, 0.69, manchas * 0.5 + fino * 0.3 + perto_da_borda * 0.27)
    fundos = arranhoes(11, 38, 0.16, 1.3)
    finos = arranhoes(12, 170, 0.09, 0.6)
    nu = np.clip(lascas + fundos * 0.95 + finos * 0.45, 0, 1)
    volta = np.clip(borrar(lascas, LADO / 110) * 1.7, 0, 1) * (1 - lascas)
    escorrido = degrau(0.52, 0.85, ruido(4, 1.5, (0.9, 0.12))) * degrau(0.35, 0.7, grosso)
    ferrugem = np.clip(volta * 0.65 + escorrido * 0.4, 0, 1)
    fuligem = degrau(0.55, 0.95, ruido(5, 2.4))

    cor = np.ones((LADO, LADO, 3)) * (0.5 + (tons - 0.5) * 0.35 + (fino - 0.5) * 0.08)[..., None]
    cor = misturar(cor, (0.4, 0.25, 0.15), ferrugem * 0.75)
    cor = misturar(cor, (0.93, 0.92, 0.9), nu * 0.85)
    cor = misturar(cor, (0.13, 0.12, 0.12), fuligem * 0.6)
    cor = misturar(cor, (0.1, 0.1, 0.1), np.clip(riscos, 0, 1) * 0.85)
    altura = -lascas * 0.35 - fundos * 0.5 - finos * 0.12 - riscos * 1.3 + borrar(rebites, LADO / 500) * 0.9 + fino * 0.12
    aspero = 0.55 + (fino - 0.5) * 0.2 - nu * 0.22 + ferrugem * 0.3 + fuligem * 0.25
    metal = 0.25 + nu * 0.55 - ferrugem * 0.2
    gravar("Casco", cor, altura, aspero, metal, 1.6)


def aco():
    """Metal sem tinta: escovado, riscado, amassado e sujo."""
    escovado = ruido(21, 0.7, (0.06, 1))
    manchas, fino, amassado = ruido(22, 1.7), ruido(23, 0.8), ruido(24, 2.6)
    fundos = arranhoes(31, 55, 0.18, 1.3)
    finos = arranhoes(32, 320, 0.1, 0.6)
    ferrugem = degrau(0.62, 0.8, manchas * 0.75 + fino * 0.25)
    fuligem = degrau(0.5, 0.95, ruido(25, 2.2))
    cor = np.ones((LADO, LADO, 3)) * (0.74 + (escovado - 0.5) * 0.16 + (manchas - 0.5) * 0.14)[..., None]
    cor = misturar(cor, (0.48, 0.31, 0.2), ferrugem * 0.6)
    cor = misturar(cor, (0.2, 0.19, 0.18), fuligem * 0.5)
    cor = misturar(cor, (1, 0.99, 0.97), np.clip(finos * 0.4 + fundos * 0.75, 0, 1))
    altura = amassado * 9 + escovado * 0.1 - fundos * 0.5 - finos * 0.12 - ferrugem * 0.2
    aspero = 0.4 + (escovado - 0.5) * 0.2 + ferrugem * 0.35 + fuligem * 0.25 - finos * 0.12
    metal = 0.75 - ferrugem * 0.5 - fuligem * 0.2
    gravar("Aco", cor, altura, aspero, metal, 1.4)


casco()
aco()
