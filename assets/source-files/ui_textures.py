# Generates the original UI textures used by src/shared/UI/Theme.luau (Theme.Texture).
# All shapes are drawn here from code (no external art). Run: py assets/source-files/ui_textures.py
# Output: assets/ui-textures/*.png (white / grey on transparent so Roblox can tint them with ImageColor3).
import math
import os

from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "ui-textures")
os.makedirs(OUT, exist_ok=True)
SS = 4  # supersampling for smooth edges


def save(img: Image.Image, name: str, size: int):
    img.resize((size, size), Image.LANCZOS).save(os.path.join(OUT, name))


def stud_tile():
    # One square Roblox-style stud per 64 px cell, 2x2 cells: light top-left bevel, dark bottom-right bevel.
    # Grey on transparent: tint with ImageColor3, keep ImageTransparency high (0.8-0.9) for a subtle surface.
    n, cell = 128 * SS, 64 * SS
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for cx in range(2):
        for cy in range(2):
            x0, y0 = cx * cell + 14 * SS, cy * cell + 14 * SS
            x1, y1 = x0 + 36 * SS, y0 + 36 * SS
            b = 5 * SS
            d.rectangle([x0 + b, y0 + b, x1 + b, y1 + b], fill=(0, 0, 0, 150))          # drop shade
            d.rectangle([x0, y0, x1, y1], fill=(255, 255, 255, 120))                   # face
            d.polygon([(x0, y0), (x1, y0), (x1 - b, y0 + b), (x0 + b, y0 + b), (x0 + b, y1 - b), (x0, y1)],
                      fill=(255, 255, 255, 230))                                       # top-left light
            d.polygon([(x1, y0), (x1, y1), (x0, y1), (x0 + b, y1 - b), (x1 - b, y1 - b), (x1 - b, y0 + b)],
                      fill=(0, 0, 0, 120))                                             # bottom-right dark
    save(img, "stud_tile.png", 128)


def rays():
    n = 512 * SS
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c, r, count = n / 2, n * 0.5, 16
    for i in range(count):
        a = i / count * math.tau
        w = math.tau / count * 0.28
        d.polygon([(c, c), (c + r * math.cos(a - w), c + r * math.sin(a - w)), (c + r * math.cos(a + w), c + r * math.sin(a + w))],
                  fill=(255, 255, 255, 255))
    # fade toward the rim
    mask = Image.new("L", (n, n), 0)
    md = ImageDraw.Draw(mask)
    for k in range(64):
        t = k / 63
        rr = r * (1 - t)
        md.ellipse([c - rr, c - rr, c + rr, c + rr], fill=int(255 * t ** 0.6))
    a = img.getchannel("A")
    img.putalpha(Image.composite(a, Image.new("L", (n, n), 0), mask))
    save(img, "rays.png", 512)


def glow():
    n = 256 * SS
    img = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(img)
    c = n / 2
    for k in range(96):
        t = k / 95
        rr = c * (1 - t)
        d.ellipse([c - rr, c - rr, c + rr, c + rr], fill=int(255 * t ** 2.2))
    out = Image.new("RGBA", (n, n), (255, 255, 255, 0))
    out.putalpha(img)
    save(out, "glow.png", 256)


def burst():
    # Jagged impact star for CLASH: 14 uneven spikes. White fill; the UI layers a tinted copy behind as outline.
    n = 512 * SS
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = n / 2
    pts = []
    spikes = 14
    lengths = [0.49, 0.40, 0.47, 0.37, 0.50, 0.42, 0.46, 0.38, 0.49, 0.41, 0.45, 0.36, 0.48, 0.40]
    for i in range(spikes * 2):
        a = i / (spikes * 2) * math.tau - math.pi / 2
        rr = n * (lengths[i // 2] if i % 2 == 0 else 0.27)
        pts.append((c + rr * math.cos(a), c + rr * math.sin(a)))
    d.polygon(pts, fill=(255, 255, 255, 255))
    save(img, "burst.png", 512)


def ring():
    n = 256 * SS
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    w = 22 * SS
    d.ellipse([w / 2, w / 2, n - w / 2, n - w / 2], outline=(255, 255, 255, 255), width=w)
    save(img, "ring.png", 256)


def disc():
    n = 256 * SS
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    ImageDraw.Draw(img).ellipse([0, 0, n - 1, n - 1], fill=(255, 255, 255, 255))
    save(img, "disc.png", 256)


def diagonal():
    # Diagonal speed stripes for banners (tileable 128 px).
    n = 128 * SS
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    w = 18 * SS
    for k in range(-2, 4):
        x = k * n / 2
        d.polygon([(x, n), (x + w, n), (x + w + n, 0), (x + n, 0)], fill=(255, 255, 255, 255))
    save(img, "stripes.png", 128)


if __name__ == "__main__":
    stud_tile()
    rays()
    glow()
    burst()
    ring()
    disc()
    diagonal()
    print("ok", sorted(os.listdir(OUT)))


def wheel():
    # Daily wheel face: 8 segments in the UI palette, white dividers, dark rim with gold bulbs, studded hub.
    # Segment contents are drawn by the UI on top (rewards are not approved yet, so the art has no prizes).
    n = 512 * SS
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = n / 2
    rim, inner = n * 0.5 - 2 * SS, n * 0.43
    cols = [(255, 200, 70), (80, 170, 255), (255, 96, 96), (90, 220, 110), (170, 110, 255), (80, 240, 230), (255, 140, 50), (255, 150, 220)]
    d.ellipse([c - rim, c - rim, c + rim, c + rim], fill=(18, 22, 40, 255))
    d.ellipse([c - rim + 6 * SS, c - rim + 6 * SS, c + rim - 6 * SS, c + rim - 6 * SS], fill=(44, 52, 84, 255))
    for i, col in enumerate(cols):
        a0, a1 = i * 45 - 90 - 22.5, i * 45 - 90 + 22.5
        d.pieslice([c - inner, c - inner, c + inner, c + inner], a0, a1, fill=col + (255,))
        # inner shade band for depth
        d.pieslice([c - inner * 0.42, c - inner * 0.42, c + inner * 0.42, c + inner * 0.42], a0, a1,
                   fill=tuple(int(v * 0.8) for v in col) + (255,))
    for i in range(8):
        a = math.radians(i * 45 - 90 - 22.5)
        d.line([(c, c), (c + inner * math.cos(a), c + inner * math.sin(a))], fill=(255, 255, 255, 255), width=6 * SS)
    for i in range(24):  # rim bulbs
        a = math.radians(i * 15)
        r = (rim + inner) / 2
        x, y, b = c + r * math.cos(a), c + r * math.sin(a), 9 * SS
        d.ellipse([x - b, y - b, x + b, y + b], fill=(255, 230, 140, 255) if i % 2 == 0 else (255, 180, 60, 255))
    h = n * 0.09
    d.ellipse([c - h, c - h, c + h, c + h], fill=(18, 22, 40, 255))
    d.ellipse([c - h * 0.78, c - h * 0.78, c + h * 0.78, c + h * 0.78], fill=(255, 200, 70, 255))
    s = h * 0.36
    d.rectangle([c - s, c - s, c + s, c + s], fill=(255, 230, 140, 255))
    save(img, "wheel.png", 512)


def pointer():
    n = 128 * SS
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.polygon([(n * 0.14, n * 0.08), (n * 0.86, n * 0.08), (n * 0.5, n * 0.94)], fill=(18, 22, 40, 255))
    d.polygon([(n * 0.25, n * 0.16), (n * 0.75, n * 0.16), (n * 0.5, n * 0.78)], fill=(255, 255, 255, 255))
    save(img, "pointer.png", 128)


if __name__ == "__main__":
    wheel()
    pointer()
