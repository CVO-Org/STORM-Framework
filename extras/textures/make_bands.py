"""Makes the texture sheet of STORM's own sand bands: 4 x 4 pictures of long, torn bands of blowing sand.

Own work, made only from random numbers: no picture of anyone else is used.

    python -I extras/textures/make_bands.py <out.png> [--preview <dir>]

The colour is a flat grey of about 200 everywhere. The shape is only in the alpha, so the game can colour it
with color[] and there is no painted light or shadow in it.
"""

import argparse
import os

import numpy as np
from PIL import Image

SHEET = 2048
GRID = 4
CELL = SHEET // GRID  # 512
MARGIN = 28  # pixels at the border of each field that stay at alpha 0
PEAK_ALPHA = 0.58
GREY = 200


def smooth_noise(rng, cells_x, cells_y, size=CELL):
    """Value noise: a small grid of random numbers, blown up smoothly. Few cells in x make long streaks."""
    grid = rng.random((cells_y + 3, cells_x + 3)).astype(np.float32)
    img = Image.fromarray(grid, mode="F")
    big = img.resize((size * (cells_x + 3) // cells_x, size * (cells_y + 3) // cells_y), Image.BICUBIC)
    a = np.asarray(big, dtype=np.float32)
    ox = (a.shape[1] - size) // 2
    oy = (a.shape[0] - size) // 2
    return a[oy:oy + size, ox:ox + size]


def fbm(rng, cells_x, cells_y, octaves=4, gain=0.5):
    total = np.zeros((CELL, CELL), np.float32)
    amp, norm = 1.0, 0.0
    for o in range(octaves):
        f = 2 ** o
        total += amp * smooth_noise(rng, cells_x * f, cells_y * f)
        norm += amp
        amp *= gain
    return total / norm  # about 0..1, mostly around 0.5


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def band(seed):
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:CELL, 0:CELL].astype(np.float32)
    u = x / (CELL - 1)  # 0..1 along the band
    v = y / (CELL - 1)  # 0..1 across

    # centre line: a slow wave, a little tilt
    line = smooth_noise(rng, 2, 1)[0]  # one value per column, 0..1
    tilt = rng.uniform(-0.04, 0.04)
    centre = 0.5 + (line - 0.5) * 0.10 + tilt * (u - 0.5)

    # thickness along the band: uneven
    thick_noise = smooth_noise(rng, 4, 1)[0]
    half = rng.uniform(0.035, 0.06) * (0.5 + 1.0 * thick_noise)

    # ends: each band starts and stops at another place. One end is denser (where the gust lifts the sand),
    # the other one thins out into a long tail
    start = rng.uniform(0.05, 0.10)
    stop = rng.uniform(0.90, 0.95)
    head = rng.uniform(0.25, 0.75)
    rise = smoothstep(start, start + rng.uniform(0.15, 0.3), u)
    fall = 1 - smoothstep(stop - rng.uniform(0.15, 0.35), stop, u)
    weight = 0.55 + 0.45 * np.exp(-((u - head) / 0.3) ** 2)
    length = rise * fall * weight
    half = half * (0.15 + 0.85 * rise * fall)

    def strand(centre, half, tear_amp):
        # torn edges: move the distance to the centre line with noise that is stretched along the wind
        tear = fbm(rng, 4, 16, octaves=4) - 0.5
        dist = np.abs(v - centre) + tear * tear_amp
        s = 1 - smoothstep(0.0, 1.0, dist / (half * 2.0))
        return s ** 1.8

    across = strand(centre, half, 0.07)
    # a few thin wisps above and below the main band
    for _ in range(rng.integers(2, 5)):
        off = rng.choice([-1, 1]) * rng.uniform(0.04, 0.10)
        wline = centre + off + (smooth_noise(rng, 3, 1)[0] - 0.5) * 0.05
        wpart = smoothstep(0.3, 0.7, smooth_noise(rng, 3, 1))  # a wisp is only along part of the band
        across = np.maximum(across, strand(wline, half * rng.uniform(0.3, 0.5), 0.035) * wpart * rng.uniform(0.4, 0.8))

    # fine streaks inside: long thin lines in the direction of the wind
    streak = smoothstep(0.2, 0.8, fbm(rng, 2, 48, octaves=3))
    # holes: soft gaps along the band, so it is not one solid tube
    holes = smoothstep(0.25, 0.75, fbm(rng, 7, 5, octaves=3))

    alpha = across * length * (0.35 + 0.65 * streak) * (0.3 + 0.7 * holes)

    # nothing may reach the border of the field
    edge = np.minimum.reduce([x, y, CELL - 1 - x, CELL - 1 - y])
    alpha *= smoothstep(MARGIN, MARGIN + 40, edge)

    alpha = alpha / max(alpha.max(), 1e-6) * PEAK_ALPHA
    return alpha


def main():
    p = argparse.ArgumentParser()
    p.add_argument("out")
    p.add_argument("--preview", help="folder for pictures of the sheet on grey and on dark")
    p.add_argument("--seed", type=int, default=7100)
    a = p.parse_args()

    alpha = np.zeros((SHEET, SHEET), np.float32)
    for i in range(GRID * GRID):
        r, c = divmod(i, GRID)
        alpha[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL] = band(a.seed + i)

    rng = np.random.default_rng(a.seed - 1)
    # nearly no brightness variation: +- 2
    grey = GREY + (smooth_noise(rng, 8, 8, SHEET) - 0.5) * 4
    rgba = np.zeros((SHEET, SHEET, 4), np.uint8)
    rgba[..., 0] = rgba[..., 1] = rgba[..., 2] = np.clip(grey, 0, 255).astype(np.uint8)
    rgba[..., 3] = np.clip(alpha * 255 + 0.5, 0, 255).astype(np.uint8)
    Image.fromarray(rgba, "RGBA").save(a.out)

    if a.preview:
        os.makedirs(a.preview, exist_ok=True)
        tex = Image.fromarray(rgba, "RGBA")
        for name, bg in (("grey", (128, 128, 128)), ("dark", (30, 28, 26)), ("sand", (150, 120, 85))):
            base = Image.new("RGBA", tex.size, bg + (255,))
            # in game the colour comes from color[]: tint it like sand for the preview
            tinted = np.asarray(tex, np.float32).copy()
            tinted[..., :3] *= np.array([0.62, 0.52, 0.40]) / 0.78 if name != "grey" else 1
            tinted = Image.fromarray(np.clip(tinted, 0, 255).astype(np.uint8), "RGBA")
            out = Image.alpha_composite(base, tinted).convert("RGB")
            out.resize((1024, 1024), Image.LANCZOS).save(os.path.join(a.preview, f"bands_{name}.png"))


if __name__ == "__main__":
    main()
