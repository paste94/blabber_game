"""Genera l'icona di Blabber per Android.

Fumetto giallo con una B scura su sfondo scuro, colori presi da
lib/theme/app_theme.dart. Produce:
  - assets/icon/blabber_icon_1024.png          (master)
  - res/mipmap-*/ic_launcher.png               (icona classica)
  - res/mipmap-*/ic_launcher_foreground.png    (icona adattiva, primo piano)
  - res/mipmap-*/ic_launcher_monochrome.png    (icone a tema, Android 13+)

Uso (serve Pillow):
  python3 tool/generate_icon.py <percorso Roboto-Black.ttf>
Roboto-Black.ttf si trova nell'SDK Flutter in
bin/cache/artifacts/material_fonts/.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "android", "app", "src", "main", "res")

BG = (0x10, 0x14, 0x18, 255)  # AppColors.background
ACCENT = (0xFF, 0xC9, 0x28, 255)  # AppColors.accent
TEAM_A = (0x3D, 0x8B, 0xFF, 255)  # AppColors.teamA
TEAM_B = (0xFF, 0x8A, 0x3D, 255)  # AppColors.teamB
WHITE = (255, 255, 255, 255)
CLEAR = (0, 0, 0, 0)
SS = 4  # supersampling per bordi morbidi

DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
LEGACY_DP = 48
ADAPTIVE_DP = 108

# Quota del lato occupata dal disegno.
LEGACY_ART = 0.66
# Nell'icona adattiva il disegno deve stare nel cerchio sicuro (66/108).
ADAPTIVE_ART = 0.46


def draw_art(img, box, font_path, bubble, letter, dots):
    """Fumetto con coda in basso a sinistra, B al centro, puntini squadre."""
    d = ImageDraw.Draw(img)  # su RGBA sovrascrive: CLEAR "buca" il disegno
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    by1 = y0 + h * 0.80
    d.rounded_rectangle((x0, y0, x1, by1), radius=w * 0.24, fill=bubble)
    d.polygon(
        [(x0 + w * 0.25, by1 - 2), (x0 + w * 0.50, by1 - 2), (x0 + w * 0.16, y1)],
        fill=bubble,
    )
    font = ImageFont.truetype(font_path, int((by1 - y0) * 0.80))
    d.text(((x0 + x1) / 2, (y0 + by1) / 2), "B", font=font, fill=letter, anchor="mm")
    if dots:
        r = w * 0.065
        for i, color in enumerate(dots):
            cx = x1 - w * 0.30 + i * r * 2.9
            cy = y1 - r * 1.1
            d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=color)


def render(size, art, font_path, background=None, rounded=False, **style):
    big = int(round(size * SS))
    img = Image.new("RGBA", (big, big), CLEAR)
    if background:
        d = ImageDraw.Draw(img)
        if rounded:
            d.rounded_rectangle((0, 0, big - 1, big - 1), radius=big * 0.22, fill=background)
        else:
            d.rectangle((0, 0, big, big), fill=background)
    side = big * art
    off = (big - side) / 2
    # Leggera spinta in basso: la coda fa sembrare il fumetto più in alto.
    draw_art(img, (off, off + side * 0.02, off + side, off + side * 1.02), font_path, **style)
    return img.resize((int(round(size)), int(round(size))), Image.LANCZOS)


COLOR = dict(bubble=ACCENT, letter=BG, dots=(TEAM_A, TEAM_B))
MONO = dict(bubble=WHITE, letter=CLEAR, dots=None)


def main():
    font = sys.argv[1]
    os.makedirs(os.path.join(ROOT, "assets", "icon"), exist_ok=True)
    render(1024, LEGACY_ART, font, background=BG, rounded=True, **COLOR).save(
        os.path.join(ROOT, "assets", "icon", "blabber_icon_1024.png")
    )
    for name, scale in DENSITIES.items():
        folder = os.path.join(RES, f"mipmap-{name}")
        os.makedirs(folder, exist_ok=True)
        render(LEGACY_DP * scale, LEGACY_ART, font, background=BG, rounded=True, **COLOR).save(
            os.path.join(folder, "ic_launcher.png")
        )
        render(ADAPTIVE_DP * scale, ADAPTIVE_ART, font, **COLOR).save(
            os.path.join(folder, "ic_launcher_foreground.png")
        )
        render(ADAPTIVE_DP * scale, ADAPTIVE_ART, font, **MONO).save(
            os.path.join(folder, "ic_launcher_monochrome.png")
        )
    print("Icone generate.")


if __name__ == "__main__":
    main()
