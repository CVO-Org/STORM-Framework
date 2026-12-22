"""Makes the texture sheet of STORM's own soft clouds: 4 x 4 pictures of soft, uneven clouds of dust or snow.

Own work, made only from random numbers: no picture of anyone else is used.

    python -I extras/textures/make_clouds.py <out.png> [--preview <dir>]

Like the bands, the colour is a flat grey of about 200 and the shape is only in the alpha. There is no painted
light, so the cloud doesn't look like a lit object and doesn't glow near lamps at night.
"""

import argparse
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # python -I leaves the folder of the script out
from make_bands import CELL, GREY, GRID, SHEET, fbm, smooth_noise, smoothstep

MARGIN = 24
PEAK_ALPHA = 0.6


def cloud(seed):
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:CELL, 0:CELL].astype(np.float32)
    u = x / (CELL - 1) - 0.5
    v = y / (CELL - 1) - 0.5

    # bend the space with noise: large bends for the outline, small ones for a torn edge
    wu = (fbm(rng, 2, 2, octaves=5) - 0.5) * 0.35
    wv = (fbm(rng, 2, 2, octaves=5) - 0.5) * 0.35
    uu, vv = u + wu, v + wv

    # a few large, overlapping lobes: the outline of the cloud. Some clouds are wide and flat, some rounder.
    # Added up and not the largest one taken, so there is no crease where two lobes meet
    flat = rng.uniform(1.0, 1.7)
    body = np.zeros_like(u)
    for _ in range(rng.integers(3, 6)):
        cx = rng.uniform(-0.12, 0.12)
        cy = rng.uniform(-0.06, 0.06)
        r = rng.uniform(0.2, 0.28)
        d2 = ((uu - cx) ** 2 + ((vv - cy) * flat) ** 2) / (r * r)
        body += np.exp(-d2) * rng.uniform(0.5, 1.0)
    body /= body.max()

    # density inside: soft and uneven, with thin places, but no lumps
    dens = smoothstep(0.15, 0.85, fbm(rng, 3, 3, octaves=5, gain=0.6))

    # torn edge: where the body is thin, fine noise decides
    edge_noise = fbm(rng, 5, 5, octaves=3)
    # a wide range, so the cloud fades out slowly and has no edge you could point at
    alpha = smoothstep(0.05, 1.1, body * (0.55 + 0.7 * edge_noise))
    alpha = alpha ** 1.2 * (0.3 + 0.7 * dens)

    # nothing may reach the border of the field
    px, py = x, y
    edge = np.minimum.reduce([px, py, CELL - 1 - px, CELL - 1 - py])
    alpha *= smoothstep(MARGIN, MARGIN + 60, edge)

    return alpha / max(alpha.max(), 1e-6) * PEAK_ALPHA


def main():
    p = argparse.ArgumentParser()
    p.add_argument("out")
    p.add_argument("--preview", help="folder for pictures of the sheet on grey and on dark")
    p.add_argument("--seed", type=int, default=8200)
    a = p.parse_args()

    alpha = np.zeros((SHEET, SHEET), np.float32)
    for i in range(GRID * GRID):
        r, c = divmod(i, GRID)
        alpha[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL] = cloud(a.seed + i)

    rng = np.random.default_rng(a.seed - 1)
    grey = GREY + (smooth_noise(rng, 8, 8, SHEET) - 0.5) * 4
    rgba = np.zeros((SHEET, SHEET, 4), np.uint8)
    rgba[..., 0] = rgba[..., 1] = rgba[..., 2] = np.clip(grey, 0, 255).astype(np.uint8)
    rgba[..., 3] = np.clip(alpha * 255 + 0.5, 0, 255).astype(np.uint8)
    Image.fromarray(rgba, "RGBA").save(a.out)

    if a.preview:
        os.makedirs(a.preview, exist_ok=True)
        tex = np.asarray(Image.fromarray(rgba, "RGBA"), np.float32)
        panels = []
        for bg, tint in (((128, 128, 128), (1, 1, 1)), ((30, 28, 26), (0.62 / 0.78, 0.52 / 0.78, 0.40 / 0.78))):
            t = tex.copy()
            t[..., :3] *= np.array(tint)
            img = Image.fromarray(np.clip(t, 0, 255).astype(np.uint8), "RGBA")
            base = Image.new("RGBA", img.size, bg + (255,))
            panels.append(Image.alpha_composite(base, img).convert("RGB").resize((800, 800), Image.LANCZOS))
        out = Image.new("RGB", (1600, 800))
        out.paste(panels[0], (0, 0))
        out.paste(panels[1], (800, 0))
        out.save(os.path.join(a.preview, "clouds_preview.jpg"), quality=90)


if __name__ == "__main__":
    main()
