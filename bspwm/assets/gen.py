#!/usr/bin/env python3
"""Gera os assets do tema automaton (NieR) a partir da especificação.

Saída em ~/Pictures/Wallpaper/automaton/:
  wallpaper.png      papel de parede (padrão 1920x1200)
  hud.png            só o HUD, para o preview do rofi
  energia-band.png   faixa do menu de energia do rofi

Uso: gen.py [LARGURAxALTURA]
Renderiza SVG com rsvg-convert; as fontes vêm do fontconfig (Jost, JetBrains Mono).
"""
import math
import subprocess
import sys
from pathlib import Path

# Tokens (Fundamentos)
PAPEL = "#D1CDB7"
PAPEL_ALTO = "#DEDAC8"
FAIXA = "#C4BFA6"
GRADE = "#C9C4AC"
LINHA = "#8E8A78"
TARJA = "#4E4B42"
TINTA = "#3A382F"

OUT = Path.home() / "Pictures" / "Wallpaper" / "automaton"


def pt(cx, cy, r, deg):
    a = math.radians(deg)
    return cx + r * math.cos(a), cy + r * math.sin(a)


def arc_band(cx, cy, r0, r1, a0, a1, fill):
    """Faixa anelar de r0 a r1 entre os ângulos a0→a1 (graus, sentido horário na tela)."""
    large = 1 if (a1 - a0) % 360 > 180 else 0
    x0, y0 = pt(cx, cy, r1, a0)
    x1, y1 = pt(cx, cy, r1, a1)
    x2, y2 = pt(cx, cy, r0, a1)
    x3, y3 = pt(cx, cy, r0, a0)
    return (f'<path d="M{x0:.2f},{y0:.2f} A{r1},{r1} 0 {large} 1 {x1:.2f},{y1:.2f} '
            f'L{x2:.2f},{y2:.2f} A{r0},{r0} 0 {large} 0 {x3:.2f},{y3:.2f} Z" fill="{fill}"/>')


def square(x, y, s, fill=TARJA):
    return f'<rect x="{x - s / 2:.2f}" y="{y - s / 2:.2f}" width="{s}" height="{s}" fill="{fill}"/>'


def hud(cx, cy, k=1.0, cross=True):
    """HUD circular. k escala os raios; os traços ficam com 1 px."""
    r = lambda v: v * k
    s = []
    c = lambda rad, extra="": s.append(
        f'<circle cx="{cx}" cy="{cy}" r="{r(rad):.2f}" fill="none" stroke="{LINHA}" stroke-width="1" {extra}/>')

    # arcos grossos em faixa
    s.append(arc_band(cx, cy, r(301), r(351), 160, 394, FAIXA))
    s.append(arc_band(cx, cy, r(301), r(351), 63, 117, FAIXA))
    # anel duplo externo e régua
    c(400)
    c(394)
    for i in range(120):
        ang = i * 3
        long_ = i % 5 == 0
        a, b = pt(cx, cy, r(394), ang), pt(cx, cy, r(394 - (14 if long_ else 8)), ang)
        s.append(f'<line x1="{a[0]:.2f}" y1="{a[1]:.2f}" x2="{b[0]:.2f}" y2="{b[1]:.2f}" '
                 f'stroke="{LINHA}" stroke-width="1"/>')
    c(300)
    # anel tracejado radial
    for i in range(120):
        ang = i * 3
        a, b = pt(cx, cy, r(262), ang), pt(cx, cy, r(252), ang)
        s.append(f'<line x1="{a[0]:.2f}" y1="{a[1]:.2f}" x2="{b[0]:.2f}" y2="{b[1]:.2f}" '
                 f'stroke="{FAIXA}" stroke-width="1.5"/>')
    c(220)
    c(96)
    # losango inscrito
    d = r(220)
    s.append(f'<polygon points="{cx},{cy - d} {cx + d},{cy} {cx},{cy + d} {cx - d},{cy}" '
             f'fill="none" stroke="{LINHA}" stroke-width="1"/>')
    # mira
    if cross:
        ext = r(450)
        s.append(f'<line x1="{cx - ext}" y1="{cy}" x2="{cx + ext}" y2="{cy}" stroke="{LINHA}" stroke-width="1"/>')
        s.append(f'<line x1="{cx}" y1="{cy - ext}" x2="{cx}" y2="{cy + ext}" stroke="{LINHA}" stroke-width="1"/>')
    # bloco escuro no sudeste
    s.append(arc_band(cx, cy, r(312), r(362), 43, 53, TARJA))
    # marcadores
    for ang in (0, 90, 180, 270):
        s.append(square(*pt(cx, cy, r(400), ang), max(5, 12 * k)))
        s.append(square(*pt(cx, cy, r(220), ang), max(4, 11 * k)))
    s.append(square(cx, cy, max(7, 26 * k)))
    return "\n".join(s)


def triangles(w, y_base, h=22, step=48, x0=12):
    s = []
    x = x0
    while x < w + step:
        s.append(f'<polygon points="{x - h / 2},{y_base} {x + h / 2},{y_base} {x},{y_base - h}" fill="{FAIXA}"/>')
        s.append(square(x + step / 2, y_base - 7, 6, FAIXA))
        x += step
    return "\n".join(s)


def svg(w, h, body, bg):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<rect width="{w}" height="{h}" fill="{bg}"/>\n{body}\n</svg>')


def render(name, content, w, h):
    OUT.mkdir(parents=True, exist_ok=True)
    src = OUT / f"{name}.svg"
    src.write_text(content, encoding="utf-8")
    subprocess.run(["rsvg-convert", "-w", str(w), "-h", str(h), "-o", str(OUT / f"{name}.png"), str(src)], check=True)
    src.unlink()
    print(OUT / f"{name}.png")


def wallpaper(W=1920, H=1200):
    # O desenho é feito em 1920x1200 e escalado para a resolução pedida.
    w, h = 1920, 1200
    foot = 1084       # linha dupla que separa o rodapé
    strip = 1158      # faixa inferior com "■ Acesso autorizado"
    b = []
    for x in range(0, w + 1, 40):
        b.append(f'<line x1="{x}" y1="0" x2="{x}" y2="{foot}" stroke="{GRADE}" stroke-width="1"/>')
    for y in range(0, foot, 40):
        b.append(f'<line x1="0" y1="{y}" x2="{w}" y2="{y}" stroke="{GRADE}" stroke-width="1"/>')
    # faixa vertical à esquerda
    b.append(f'<rect x="55" y="0" width="23" height="{foot}" fill="{FAIXA}"/>')
    b.append(f'<rect x="86" y="0" width="3" height="{foot}" fill="{FAIXA}"/>')
    # linha horizontal principal
    b.append(f'<line x1="90" y1="641" x2="{w}" y2="641" stroke="{LINHA}" stroke-width="1"/>')
    # HUD
    b.append(hud(1340, 641))
    b.append(f'<line x1="1340" y1="42" x2="1340" y2="{foot}" stroke="{LINHA}" stroke-width="1"/>')
    # título e subtítulo
    title = 'font-family="Jost" font-weight="600" font-size="58" letter-spacing="2.5"'
    b.append(f'<text x="155" y="612" {title} fill="{TARJA}">Unidade: Arch</text>')
    sub = 'font-family="Jost" font-weight="400" font-size="29" letter-spacing="3"'
    b.append(square(163, 684, 14))
    b.append(f'<text x="188" y="694" {sub} fill="{TARJA}">Pela glória da humanidade</text>')
    # rodapé: linha dupla, triângulos e faixa inferior
    b.append(f'<rect x="0" y="{foot}" width="{w}" height="{h - foot}" fill="{PAPEL}"/>')
    b.append(f'<line x1="0" y1="{foot + 0.5}" x2="{w}" y2="{foot + 0.5}" stroke="{LINHA}" stroke-width="1"/>')
    b.append(f'<line x1="0" y1="{foot + 5.5}" x2="{w}" y2="{foot + 5.5}" stroke="{LINHA}" stroke-width="1"/>')
    b.append(triangles(w, 1135))
    b.append(f'<rect x="0" y="{strip}" width="{w}" height="{h - strip}" fill="{FAIXA}"/>')
    b.append(f'<line x1="0" y1="{strip + 0.5}" x2="{w}" y2="{strip + 0.5}" stroke="{LINHA}" stroke-width="1"/>')
    b.append(square(23, 1180, 10))
    b.append(f'<text x="40" y="1185" font-family="JetBrainsMono Nerd Font" font-size="15" fill="{TINTA}">Acesso autorizado</text>')
    render("wallpaper", svg(w, h, "\n".join(b), PAPEL), W, H)


def hud_png(w=420, h=330):
    k = (min(w, h) / 2 - 10) / 410
    render("hud", svg(w, h, hud(w / 2, h / 2, k, cross=True), PAPEL), w, h)


def energia_band(w=1920, h=450):
    b = []
    for y in (0.5, 4.5, h - 5.5, h - 1.5):
        b.append(f'<line x1="0" y1="{y}" x2="{w}" y2="{y}" stroke="{LINHA}" stroke-width="1"/>')
    b.append(triangles(w, h - 23))
    render("energia-band", svg(w, h, "\n".join(b), PAPEL_ALTO), w, h)


if __name__ == "__main__":
    size = sys.argv[1] if len(sys.argv) > 1 else "1920x1200"
    W, H = (int(v) for v in size.lower().split("x"))
    wallpaper(W, H)
    hud_png()
    energia_band(W)
