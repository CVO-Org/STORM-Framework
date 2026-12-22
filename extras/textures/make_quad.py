"""Writes a flat square particle model (MLOD p3d): one LOD, one quad of 1 x 1 m in the XY plane, UVs 0..1.

The same shape as the particle model of the game: corners at +-0.5 m, z = 0, the top of the picture at +y.
HEMTT binarizes it when the mod is built.

    python -I extras/textures/make_quad.py <out.p3d> <texture path>

Example:
    python -I extras/textures/make_quad.py addons/fx_particle/data/sand_bands.p3d zrn\\storm\\addons\\fx_particle\\data\\sand_bands_ca.paa

MLOD layout: https://community.bistudio.com/wiki/P3D_File_Format_-_MLOD
"""

import struct
import sys


ORDER = [0, 1, 3, 2]
NORMAL = (0.0, 0.0, 1.0)


def asciiz(s):
    return s.encode("ascii") + b"\0"


def tag(name, data):
    return b"\x01" + asciiz(name) + struct.pack("<I", len(data)) + data


def build(texture, flip=False):
    # corners: x, y, z, u, v. The same corners and UVs as the particle model of the game
    points = [
        (0.5, 0.5, 0.0, 0.0, 0.0),
        (-0.5, 0.5, 0.0, 1.0, 0.0),
        (0.5, -0.5, 0.0, 0.0, 1.0),
        (-0.5, -0.5, 0.0, 1.0, 1.0),
    ]
    order = ORDER
    if flip:
        order = order[::-1]
    normal = NORMAL

    out = bytearray()
    out += b"MLOD" + struct.pack("<II", 257, 1)

    lod = bytearray()
    lod += b"P3DM" + struct.pack("<II", 0x1C, 0x100)
    lod += struct.pack("<IIII", len(points), 1, 1, 0)
    for x, y, z, _, _ in points:
        lod += struct.pack("<fffI", x, y, z, 0)
    lod += struct.pack("<fff", *normal)

    # one face with 4 corners
    lod += struct.pack("<I", 4)
    for i in order:
        lod += struct.pack("<IIff", i, 0, points[i][3], points[i][4])
    lod += struct.pack("<I", 0)  # face flags
    lod += asciiz(texture) + asciiz("")

    lod += b"TAGG"
    # UV set 0, the same UVs again (Object Builder writes it)
    uv = struct.pack("<I", 0)
    for i in order:
        uv += struct.pack("<ff", points[i][3], points[i][4])
    lod += tag("#UVSet#", uv)
    lod += tag("#EndOfFile#", b"")
    lod += struct.pack("<f", 1.0)  # resolution of the LOD

    out += lod
    return bytes(out)


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)
    flip = "--flip" in sys.argv
    with open(sys.argv[1], "wb") as f:
        f.write(build(sys.argv[2], flip))


if __name__ == "__main__":
    main()
