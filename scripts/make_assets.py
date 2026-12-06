#!/usr/bin/env python3
"""Generate the PNG assets used by the Shadow Lab demo.

These are deliberately plain, alpha-transparent shapes: the shadow component
only ever looks at the alpha channel, so every asset here must have
transparency around the subject for the silhouette to be non-trivial.

Run from the repository root:

    python3 scripts/make_assets.py

Writes Resources/demo/*.png and @2x variants.
"""

from __future__ import annotations

import math
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "Resources" / "demo"

INK = (17, 24, 39, 255)
MUTED = (107, 114, 128, 255)
ACCENT = (99, 102, 241, 255)
AMBER = (245, 158, 11, 255)
RED = (239, 68, 68, 255)
WHITE = (255, 255, 255, 255)


def supersample(draw_fn, size, factor=4):
    """Draw at `factor`x and downsample, so edges stay anti-aliased."""
    big = Image.new("RGBA", (size[0] * factor, size[1] * factor), (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(big), factor)
    return big.resize(size, Image.LANCZOS)


def card(size=(460, 300)):
    def draw(d: ImageDraw.ImageDraw, f: int):
        w, h = size[0] * f, size[1] * f
        d.rounded_rectangle(
            (2 * f, 2 * f, w - 2 * f, h - 2 * f),
            radius=26 * f,
            fill=(255, 255, 255, 255),
            outline=(203, 213, 225, 255),
            width=2 * f,
        )
        d.rounded_rectangle(
            (2 * f, 2 * f, w - 2 * f, 58 * f),
            radius=26 * f,
            fill=ACCENT,
        )
        d.rectangle((2 * f, 30 * f, w - 2 * f, 58 * f), fill=ACCENT)
        for y, wid in ((96, 250), (126, 210), (156, 236)):
            d.rounded_rectangle(
                (28 * f, y * f, (28 + wid) * f, (y + 12) * f),
                radius=6 * f,
                fill=(226, 232, 240, 255),
            )
        d.rounded_rectangle(
            (28 * f, 206 * f, 150 * f, 250 * f), radius=10 * f, fill=ACCENT
        )
        d.rounded_rectangle(
            (168 * f, 206 * f, 290 * f, 250 * f),
            radius=10 * f,
            outline=(203, 213, 225, 255),
            width=2 * f,
        )

    return supersample(draw, size)


def badge(size=(320, 320)):
    def draw(d: ImageDraw.ImageDraw, f: int):
        w, h = size[0] * f, size[1] * f
        d.ellipse((2 * f, 2 * f, w - 2 * f, h - 2 * f), fill=AMBER)
        d.ellipse(
            (46 * f, 46 * f, w - 46 * f, h - 46 * f),
            outline=(255, 255, 255, 255),
            width=10 * f,
        )
        star(d, (w / 2, h / 2), 34 * f, 88 * f, 5, (255, 255, 255, 255))

    return supersample(draw, size)


def star(d, c, r_in, r_out, points, fill, start=-math.pi / 2):
    pts = []
    for i in range(points * 2):
        r = r_out if i % 2 == 0 else r_in
        a = start + i * math.pi / points
        pts.append((c[0] + r * math.cos(a), c[1] + r * math.sin(a)))
    d.polygon(pts, fill=fill)


def star_subject(size=(360, 360)):
    def draw(d: ImageDraw.ImageDraw, f: int):
        star(
            d,
            (size[0] * f / 2, size[1] * f / 2),
            70 * f,
            166 * f,
            5,
            RED,
        )

    return supersample(draw, size)


def wordmark(size=(560, 180)):
    def draw(d: ImageDraw.ImageDraw, f: int):
        try:
            font = ImageFont.truetype(
                "/System/Library/Fonts/Helvetica.ttc", 118 * f, index=1
            )
        except OSError:  # pragma: no cover - Windows / Linux fallback
            font = ImageFont.load_default()
        d.text((size[0] * f / 2, size[1] * f / 2), "shadow", font=font, fill=INK, anchor="mm")

    return supersample(draw, size)


def eyebrow(size=(520, 140)):
    def draw(d: ImageDraw.ImageDraw, f: int):
        w, h = size[0] * f, size[1] * f
        d.rounded_rectangle(
            (2 * f, 2 * f, w - 2 * f, h - 2 * f), radius=20 * f, fill=INK
        )
        try:
            font = ImageFont.truetype(
                "/System/Library/Fonts/Helvetica.ttc", 44 * f, index=1
            )
        except OSError:  # pragma: no cover
            font = ImageFont.load_default()
        d.text((w / 2, h / 2), "4D × Rust", font=font, fill=WHITE, anchor="mm")

    return supersample(draw, size)


def checker(size=(800, 440), cell=10):
    img = Image.new("RGBA", size, (255, 255, 255, 255))
    d = ImageDraw.Draw(img)
    for y in range(0, size[1], cell):
        for x in range(0, size[0], cell):
            if ((x // cell) + (y // cell)) % 2:
                d.rectangle((x, y, x + cell - 1, y + cell - 1), fill=(232, 234, 238, 255))
    return img


SUBJECTS = {
    "card": card,
    "badge": badge,
    "star": star_subject,
    "wordmark": wordmark,
    "eyebrow": eyebrow,
}


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    for name, fn in SUBJECTS.items():
        img = fn()
        img.save(OUT / f"{name}.png")
        big = img.resize((img.width * 2, img.height * 2), Image.LANCZOS)
        big.save(OUT / f"{name}@2x.png")
        print(f"{name}.png {img.width}x{img.height}")

    chk = checker()
    chk.save(OUT / "checker.png")
    print(f"checker.png {chk.width}x{chk.height}")


if __name__ == "__main__":
    main()
