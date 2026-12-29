"""Makes the texture sheet of STORM's own sparks: 4 x 4 pictures of one short, glowing streak that tumbles.

From picture to picture the streak gets shorter until it is a dot, then longer again, so the animation has no jump.
Own work, only calculated. The colour is painted in: yellow in the middle, orange, dark red at the edge.

    python -I extras/textures/make_spark.py <out.png>
"""

import sys

import numpy as np
from PIL import Image

GRID = 4
CELL = 128
LENGTH = 0.27  # half of the longest streak, as a share of the picture
RADIUS = 0.055  # where the glow is about half as strong
# distance to the middle line in RADIUS, and the colour there
STEPS = [0.0, 0.5, 1.0, 1.8, 3.0]
RED = [255, 255, 255, 220, 170]
GREEN = [190, 130, 65, 25, 10]
BLUE = [50, 20, 5, 0, 0]


def main():
    y, x = np.mgrid[0:CELL, 0:CELL].astype(np.float32)
    x = (x - (CELL - 1) / 2) / CELL
    y = (y - (CELL - 1) / 2) / CELL
    sheet = np.zeros((GRID * CELL, GRID * CELL, 4), np.uint8)
    for i in range(GRID * GRID):
        half = LENGTH * abs(np.cos(np.pi * i / (GRID * GRID)))
        distance = np.hypot(np.maximum(np.abs(x) - half, 0), y) / RADIUS
        field = np.zeros((CELL, CELL, 4), np.uint8)
        for channel, values in enumerate((RED, GREEN, BLUE)):
            field[..., channel] = np.interp(distance, STEPS, values).astype(np.uint8)
        alpha = 1 / (1 + distance ** 4) * np.clip(4 - distance, 0, 1)
        field[..., 3] = (alpha * 255 + 0.5).astype(np.uint8)
        row, column = divmod(i, GRID)
        sheet[row * CELL:(row + 1) * CELL, column * CELL:(column + 1) * CELL] = field
    Image.fromarray(sheet, "RGBA").save(sys.argv[1])


if __name__ == "__main__":
    main()
