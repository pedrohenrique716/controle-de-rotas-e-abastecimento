#!/usr/bin/env python3
"""Gera o ícone do app: rota branca sobre fundo roxo, nas cinco densidades.

Uso:  python3 tools/gerar-icone.py
Requer Pillow (pip install Pillow). Os PNGs são gravados em
android/res/mipmap-<densidade>/ic_launcher.png, prontos para o build.
Para usar sua própria arte, basta substituir os PNGs gerados mantendo
os mesmos nomes e tamanhos.
"""

import math
import os

from PIL import Image, ImageDraw

ROXO = (130, 10, 209)  # #820AD1
BRANCO = (255, 255, 255)
DENSIDADES = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "android", "res")


def desenhar(tamanho):
    escala = 4  # desenha maior e reduz, para suavizar as bordas
    s = tamanho * escala
    img = Image.new("RGB", (s, s), ROXO)
    d = ImageDraw.Draw(img)

    # Rota sinuosa do ponto de partida (embaixo à esquerda) até a seta
    pontos = []
    for i in range(101):
        t = i / 100
        x = 0.22 + 0.56 * t
        y = 0.78 - 0.52 * t + 0.13 * math.sin(t * math.pi * 2.2)
        pontos.append((x * s, y * s))
    d.line(pontos, fill=BRANCO, width=int(0.055 * s), joint="curve")

    # Ponto de partida
    r = 0.055 * s
    cx, cy = pontos[0]
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=BRANCO)

    # Pin de localização no meio da rota
    px, py = 0.47 * s, 0.40 * s
    pr = 0.085 * s
    d.ellipse([px - pr, py - pr, px + pr, py + pr], fill=BRANCO)
    d.polygon([(px - pr * 0.72, py + pr * 0.55),
               (px + pr * 0.72, py + pr * 0.55),
               (px, py + pr * 1.75)], fill=BRANCO)
    buraco = pr * 0.42
    d.ellipse([px - buraco, py - buraco, px + buraco, py + buraco], fill=ROXO)

    # Seta de navegação no fim da rota
    ax, ay = pontos[-1]
    d.polygon([(ax + 0.10 * s, ay - 0.02 * s),
               (ax - 0.05 * s, ay - 0.075 * s),
               (ax - 0.015 * s, ay + 0.015 * s),
               (ax - 0.05 * s, ay + 0.085 * s)], fill=BRANCO)

    return img.resize((tamanho, tamanho), Image.LANCZOS)


def main():
    for densidade, tamanho in DENSIDADES.items():
        pasta = os.path.join(BASE, f"mipmap-{densidade}")
        os.makedirs(pasta, exist_ok=True)
        caminho = os.path.join(pasta, "ic_launcher.png")
        desenhar(tamanho).save(caminho)
        print("gerado", caminho, f"{tamanho}x{tamanho}")


if __name__ == "__main__":
    main()
