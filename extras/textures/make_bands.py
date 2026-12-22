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
PEAK_ALPHA = 0.75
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
    """One streak: a few thin threads of sand side by side, nearly as long as the field and about a tenth as high.
    The first version was a soft band only 2.5 times as long as high, which looked like a blob in the game."""
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:CELL, 0:CELL].astype(np.float32)
    u = x / (CELL - 1)  # 0..1 along the streak
    v = y / (CELL - 1)  # 0..1 across

    # centre line: a slow, flat wave and a little tilt
    line = smooth_noise(rng, 2, 1)[0]  # one value per column, 0..1
    tilt = rng.uniform(-0.03, 0.03)
    centre = 0.5 + (line - 0.5) * 0.05 + tilt * (u - 0.5)

    # ends: each streak starts and stops at another place. The head, where the gust lifts the sand, is a bit
    # thicker and denser, the tail thins out
    start = rng.uniform(0.04, 0.08)
    stop = rng.uniform(0.92, 0.96)
    head = rng.uniform(0.2, 0.5)
    rise = smoothstep(start, start + rng.uniform(0.08, 0.15), u)
    fall = 1 - smoothstep(stop - rng.uniform(0.3, 0.5), stop, u)
    length = rise * fall * (0.6 + 0.4 * np.exp(-((u - head) / 0.25) ** 2))
    taper = 0.3 + 0.7 * rise * fall

    def thread(line, half, tear_amp):
        # a thread with torn edges: the distance to its line moves with noise that is stretched along the wind
        tear = fbm(rng, 3, 24, octaves=3) - 0.5
        dist = np.abs(v - line) + tear * tear_amp
        return (1 - smoothstep(0.0, 1.0, dist / (half * 2.0))) ** 1.5

    # 3 to 5 threads close together, each with its own breaks along the length
    across = np.zeros((CELL, CELL), np.float32)
    for i in range(rng.integers(3, 6)):
        off = 0 if i == 0 else rng.uniform(-0.045, 0.045)
        tline = centre + off + (smooth_noise(rng, 3, 1)[0] - 0.5) * 0.012
        half = rng.uniform(0.009, 0.015) * (1.4 if i == 0 else 1.0) * taper
        part = smoothstep(0.25, 0.6, smooth_noise(rng, 6, 1))  # breaks: a thread is not there along all the length
        strength = 1.0 if i == 0 else rng.uniform(0.45, 0.85)
        across = np.maximum(across, thread(tline, half, 0.008) * part * strength)

    # a faint veil around the threads, so they belong together
    veil = (1 - smoothstep(0.0, 1.0, np.abs(v - centre) / 0.065)) ** 2 * 0.3
    # fine streaks inside, in the direction of the wind
    streak = smoothstep(0.2, 0.8, fbm(rng, 2, 64, octaves=3))

    alpha = np.maximum(across * (0.5 + 0.5 * streak), veil) * length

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
