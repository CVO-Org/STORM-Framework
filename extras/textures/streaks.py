"""Builds the models of the sand and snow streaks: addons/sfx_blowing/data/streak_sand_1.p3d to streak_sand_4.p3d and
streak_snow_1.p3d to streak_snow_4.p3d. The same with _night. They only differ in their
material.

    python extras/textures/streaks.py

A streak is 1 m long (the particle's size scales it) and lies along its forward axis, with the dense end in front. It is one
level plane with a face for the top and one for the bottom. Every model shows another cell of the texture sand_bands_ca.paa, which has 4 x 4.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mlod

DATA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "addons", "sfx_blowing", "data")
TEXTURE = r"zrn\storm\addons\sfx_blowing\data\sand_bands_ca.paa"
MATERIAL = r"zrn\storm\addons\sfx_blowing\data\streak_%s.rvmat"
# the part of a cell that has something in it, from top to bottom
TOP, BOTTOM = 0.38, 0.62
# column and row of each model: the ones that differ most
CELLS = [(3, 0), (1, 1), (2, 2), (3, 3)]


def build(kind, column, row):
    half = (BOTTOM - TOP) / 2
    points, normals, faces = [], [], []
    # front right, front left, back left, back right
    for z, side in ((0.5, 1), (0.5, -1), (-0.5, -1), (-0.5, 1)):
        points.append(dict(pos=[side * half, 0, z], flag=0, sel={}, mass=None))
    uv = [((column + u) / 4, (row + v) / 4) for u, v in ((0, TOP), (0, BOTTOM), (1, BOTTOM), (1, TOP))]
    for order in ((0, 1, 2, 3), (3, 2, 1, 0)):
        # lit like the ground below, from both sides: a streak is dust or snow, not a pane. Normals point inwards, so this is up
        normals.append([0.0, -1.0, 0.0])
        faces.append(dict(verts=[[k, len(normals) - 1, *uv[k]] for k in order], flags=0, tex=TEXTURE, mat=MATERIAL % kind, sel={}, uv2=None))
    tags = [(1, "#EndOfFile#", "eof", b"")]
    lod = dict(res=1.0, version=(28, 256), flags=0, points=points, normals=normals, faces=faces, tags=tags)
    return dict(version=257, lods=[lod])


for kind in ("sand", "snow", "sand_night", "snow_night"):
    for number, cell in enumerate(CELLS, 1):
        mlod.save(build(kind, *cell), os.path.join(DATA, f"streak_{kind}_{number}.p3d"))
