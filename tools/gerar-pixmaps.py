#!/usr/bin/env python3
"""Gera as imagens do tema IceWM "luna-calm": o visual do Windows XP (Luna)
redesenhado com a paleta do cwm-config (Tango sky blue #729fcf, Sky Blue 2
#3465a4, Sky Blue 3 #204a87, cinzas calm #262626/#3a3a3a/#d4d4d4).

Uso: python3 gerar-pixmaps.py <pasta-do-tema>
Precisa de Pillow e do convert (ImageMagick) para gravar os .xpm.
"""
import os
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1] if len(sys.argv) > 1 else "luna-calm"
TMP = tempfile.mkdtemp()

TITLE_H = 26      # TitleBarHeight
BORDER = 4        # BorderSizeX / BorderSizeY
CORNER_X = 8      # CornerSizeX
TASKBAR_H = 30

FONT_BOLD_IT = "/usr/share/fonts/fonts-go/Go-Bold-Italic.ttf"


def hexrgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def vgrad(w, h, stops):
    """Gradiente vertical; stops = [(posicao 0..1, '#rrggbb'), ...]."""
    img = Image.new("RGBA", (w, h))
    px = img.load()
    stops = [(p, hexrgb(c)) for p, c in stops]
    for y in range(h):
        t = y / max(h - 1, 1)
        for i in range(len(stops) - 1):
            p0, c0 = stops[i]
            p1, c1 = stops[i + 1]
            if p0 <= t <= p1:
                c = mix(c0, c1, (t - p0) / max(p1 - p0, 1e-6))
                break
        else:
            c = stops[-1][1]
        for x in range(w):
            px[x, y] = c + (255,)
    return img


def save(img, path):
    """Grava em .xpm passando por um .png (o IceWM le xpm)."""
    png = os.path.join(TMP, os.path.basename(path) + ".png")
    img.save(png)
    subprocess.run(["convert", png, path], check=True)


# --- paletas -------------------------------------------------------------
ACT = [(0, "#b4d0ee"), (0.12, "#8fb6e0"), (0.5, "#729fcf"), (0.55, "#4f82c0"), (1, "#3465a4")]
INA = [(0, "#9da3aa"), (0.12, "#7f858c"), (0.5, "#666b72"), (0.55, "#55595f"), (1, "#45484d")]
EDGE_A, EDGE_I = "#204a87", "#3a3a3a"

# --- barra de titulo -----------------------------------------------------
for s, stops, edge in (("A", ACT, EDGE_A), ("I", INA, EDGE_I)):
    mid = vgrad(4, TITLE_H, stops)
    for part in "STPMB":                       # pedacos esticaveis do titulo
        save(mid, f"{OUT}/title{s}{part}.xpm")
    # pontas arredondadas (esquerda e direita)
    for side in "LR":
        cap = vgrad(6, TITLE_H, stops)
        d = ImageDraw.Draw(cap)
        e = hexrgb(edge) + (255,)
        if side == "L":
            d.line([(0, 6), (0, TITLE_H)], fill=e)
            for (x, y) in [(0, 0), (1, 0), (2, 0), (0, 1), (0, 2), (1, 1)]:
                cap.putpixel((x, y), (0, 0, 0, 0))
            d.line([(2, 1), (1, 2), (1, 5)], fill=e)
        else:
            d.line([(5, 6), (5, TITLE_H)], fill=e)
            for (x, y) in [(5, 0), (4, 0), (3, 0), (5, 1), (5, 2), (4, 1)]:
                cap.putpixel((x, y), (0, 0, 0, 0))
            d.line([(3, 1), (4, 2), (4, 5)], fill=e)
        save(cap, f"{OUT}/title{s}{side}.xpm")

# --- moldura -------------------------------------------------------------
for s, base, edge in (("A", "#3465a4", EDGE_A), ("I", "#55595f", EDGE_I)):
    side = Image.new("RGBA", (BORDER, 1), hexrgb(base) + (255,))
    side.putpixel((0, 0), hexrgb(edge) + (255,))
    save(side, f"{OUT}/frame{s}L.xpm")
    save(side.transpose(Image.FLIP_LEFT_RIGHT), f"{OUT}/frame{s}R.xpm")
    bot = Image.new("RGBA", (1, BORDER), hexrgb(base) + (255,))
    bot.putpixel((0, BORDER - 1), hexrgb(edge) + (255,))
    save(bot, f"{OUT}/frame{s}B.xpm")
    top = Image.new("RGBA", (1, BORDER), hexrgb(base) + (255,))
    top.putpixel((0, 0), hexrgb(edge) + (255,))
    save(top, f"{OUT}/frame{s}T.xpm")
    # cantos de cima: continuam o gradiente do titulo
    stops = ACT if s == "A" else INA
    for c in ("TL", "TR"):
        corner = vgrad(CORNER_X, BORDER + TITLE_H, [(0, stops[0][1])] + stops[1:])
        d = ImageDraw.Draw(corner)
        e = hexrgb(edge) + (255,)
        x0 = 0 if c == "TL" else CORNER_X - 1
        d.line([(x0, 6), (x0, BORDER + TITLE_H)], fill=e)
        for (x, y) in [(0, 0), (1, 0), (2, 0), (3, 0), (0, 1), (1, 1), (0, 2), (0, 3)]:
            xx = x if c == "TL" else CORNER_X - 1 - x
            corner.putpixel((xx, y), (0, 0, 0, 0))
        save(corner, f"{OUT}/frame{s}{c}.xpm")
    for c in ("BL", "BR"):
        corner = Image.new("RGBA", (CORNER_X, BORDER), hexrgb(base) + (255,))
        d = ImageDraw.Draw(corner)
        e = hexrgb(edge) + (255,)
        d.line([(0, BORDER - 1), (CORNER_X, BORDER - 1)], fill=e)
        x0 = 0 if c == "BL" else CORNER_X - 1
        d.line([(x0, 0), (x0, BORDER)], fill=e)
        save(corner, f"{OUT}/frame{s}{c}.xpm")

# --- botoes do titulo (duas metades: normal em cima, apertado embaixo) ---
BW = 22


def button(face, glyph, pressed=False, hover=False):
    img = Image.new("RGBA", (BW, TITLE_H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    top, bottom = face
    if hover:
        top, bottom = mix(hexrgb(top), (255, 255, 255), 0.25), mix(hexrgb(bottom), (255, 255, 255), 0.2)
        top = "#%02x%02x%02x" % top
        bottom = "#%02x%02x%02x" % bottom
    if pressed:
        top, bottom = bottom, top
    g = vgrad(BW - 2, BW - 2, [(0, top), (1, bottom)])
    mask = Image.new("L", g.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, BW - 3, BW - 3], radius=3, fill=255)
    oy = (TITLE_H - BW) // 2 + 1
    img.paste(g, (1, oy), mask)
    d.rounded_rectangle([1, oy, BW - 2, oy + BW - 3], radius=3, outline=(255, 255, 255, 230))
    w = (255, 255, 255, 255)
    cx, cy = BW // 2, oy + (BW - 2) // 2
    if glyph == "x":
        d.line([(cx - 4, cy - 4), (cx + 4, cy + 4)], fill=w, width=2)
        d.line([(cx - 4, cy + 4), (cx + 4, cy - 4)], fill=w, width=2)
    elif glyph == "max":
        d.rectangle([cx - 5, cy - 5, cx + 5, cy + 5], outline=w)
        d.line([(cx - 5, cy - 4), (cx + 5, cy - 4)], fill=w, width=2)
    elif glyph == "min":
        d.line([(cx - 4, cy + 4), (cx + 2, cy + 4)], fill=w, width=3)
    elif glyph == "res":
        d.rectangle([cx - 2, cy - 5, cx + 5, cy + 2], outline=w)
        d.rectangle([cx - 5, cy - 2, cx + 2, cy + 5], outline=w, fill=hexrgb(top) + (255,))
        d.line([(cx - 5, cy - 1), (cx + 2, cy - 1)], fill=w)
    return img


def stacked(a, b):
    img = Image.new("RGBA", (BW, TITLE_H * 2), (0, 0, 0, 0))
    img.paste(a, (0, 0))
    img.paste(b, (0, TITLE_H))
    return img


BLUE_FACE = ("#8fb6e0", "#3465a4")
RED_FACE = ("#ef2929", "#a40000")          # Tango Scarlet Red, como o X do XP
GRAY_FACE = ("#8a8f96", "#55595f")
for name, glyph, face in (("close", "x", RED_FACE), ("maximize", "max", BLUE_FACE),
                          ("minimize", "min", BLUE_FACE), ("restore", "res", BLUE_FACE)):
    save(stacked(button(face, glyph), button(face, glyph, pressed=True)), f"{OUT}/{name}A.xpm")
    save(stacked(button(face, glyph, hover=True), button(face, glyph, pressed=True)), f"{OUT}/{name}O.xpm")
    gface = GRAY_FACE if name != "close" else ("#b06a6a", "#7a4545")
    save(stacked(button(gface, glyph), button(gface, glyph, pressed=True)), f"{OUT}/{name}I.xpm")

# --- barra de tarefas ----------------------------------------------------
# Sem pixmaps: a barra e plana e escura, no estilo do dwm, so com cores
# do tema e o logo padrao do IceWM.

print("imagens geradas em", OUT)
