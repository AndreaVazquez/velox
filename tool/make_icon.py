"""Velox icon: a multiplication sign with speed lines, drawn at 4x and downsampled.

Usage: python3 tool/make_icon.py assets/icon android/app/src/main/res
then: dart run flutter_launcher_icons
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

SS = 4  # supersampling
TOP = (82, 99, 240)     # #5263F0
BOTTOM = (44, 56, 156)  # #2C389C
GOLD = (242, 193, 78)   # #F2C14E (dark-theme gold, brighter on indigo)
WHITE = (255, 255, 255)

def gradient(size):
    """Diagonal indigo gradient, computed small and scaled up."""
    n = 256
    g = Image.new('RGB', (n, n))
    px = g.load()
    for y in range(n):
        for x in range(n):
            t = (x + y) / (2 * n - 2)
            px[x, y] = tuple(round(TOP[i] + (BOTTOM[i] - TOP[i]) * t) for i in range(3))
    return g.resize((size, size), Image.BICUBIC)

def line(d, x0, y0, x1, y1, w, color):
    d.line([x0, y0, x1, y1], fill=color, width=w)
    for x, y in ((x0, y0), (x1, y1)):
        d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=color)

def mark(size, scale=1.0, mono=False):
    """A bold multiplication sign with three speed lines, transparent canvas.

    Design units are relative to the crossing of the sign. The arms run at
    45 degrees with a half-width of 46 and the lines are 48 wide. The middle
    line reaches into the wedge between the two left arms and stops 44 units
    short of them, so it stays separate even at notification size.
    """
    S = size * SS
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    u = S / 1024 * scale
    a, arm_half, lw, gap = 150, 46, 48, 44
    outer_end = -a - 120
    mid_end = -(arm_half + lw / 2 + gap) * math.sqrt(2)
    lines = [
        (-110, outer_end - 150, outer_end),
        (0, outer_end - 200, mid_end),
        (110, outer_end - 150, outer_end),
    ]
    # Centre the group, nudged 10 units left so the heavier sign sits centrally.
    left = min(x0 for _, x0, _ in lines) - lw / 2
    right = a + arm_half
    cx = S / 2 - ((left + right) / 2 + 10) * u
    cy = S / 2
    white = WHITE + (255,)
    gold = white if mono else GOLD + (255,)
    for dy, x0, x1 in lines:
        line(d, cx + x0 * u, cy + dy * u, cx + x1 * u, cy + dy * u, round(lw * u), gold)
    sw = round(2 * arm_half * u)
    line(d, cx - a * u, cy - a * u, cx + a * u, cy + a * u, sw, white)
    line(d, cx - a * u, cy + a * u, cx + a * u, cy - a * u, sw, white)
    return img.resize((size, size), Image.LANCZOS)

def full_icon(size=1024):
    bg = gradient(size).convert('RGBA')
    bg.alpha_composite(mark(size, scale=0.86))
    return bg

def macos_icon(size=1024):
    S = size * SS
    canvas = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    inset = 100 * SS
    side = S - 2 * inset
    # Soft shadow under the rounded square.
    shadow = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [inset, inset + 12 * SS, inset + side, inset + side + 12 * SS], radius=185 * SS, fill=(0, 0, 0, 90))
    shadow = shadow.filter(ImageFilter.GaussianBlur(14 * SS))
    canvas.alpha_composite(shadow)
    tile = gradient(side).convert('RGBA')
    tile.alpha_composite(mark(side // SS, scale=0.86).resize((side, side), Image.LANCZOS))
    mask = Image.new('L', (side, side), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, side - 1, side - 1], radius=185 * SS, fill=255)
    canvas.paste(tile, (inset, inset), mask)
    return canvas.resize((size, size), Image.LANCZOS)

if __name__ == '__main__':
    out = sys.argv[1]
    res = sys.argv[2]
    full_icon().convert('RGB').save(f'{out}/icon.png')
    # Adaptive foreground: content inside the 66 % safe circle.
    mark(1024, scale=0.72).save(f'{out}/icon_foreground.png')
    macos_icon().save(f'{out}/icon_macos.png')
    # Notification icon: white silhouette, 24 dp.
    for name, px in [('mdpi', 24), ('hdpi', 36), ('xhdpi', 48), ('xxhdpi', 72), ('xxxhdpi', 96)]:
        d = f'{res}/drawable-{name}'
        os.makedirs(d, exist_ok=True)
        mark(px, scale=1.18, mono=True).save(f'{d}/ic_notification.png')
    print('done')
