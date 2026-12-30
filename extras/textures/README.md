# Own particle textures

Sources of the textures and models in `addons\fx_particle\data`. Everything here is own work, made by script from
random numbers. No picture or model of the game or of anyone else is in it.

| File | What it is |
|---|---|
| `make_bands.py` | Makes `sand_bands_ca.png`: 4 x 4 long, torn bands of blowing sand, 512 x 512 each. Grey 200 everywhere, the shape is only in the alpha (highest 0.58), no painted light |
| `sand_bands_ca.png` | The sheet, source of `addons\fx_particle\data\sand_bands_ca.paa` |
| `sand_bands_preview.jpg` | The sheet on grey (left) and on dark (right), tinted like sand on the right |
| `make_clouds.py` | Makes `clouds_ca.png`: 4 x 4 soft, uneven clouds of dust or snow, grey 200, shape only in the alpha (highest 0.6), no painted light. Uses the noise of `make_bands.py` |
| `clouds_ca.png` | The sheet, source of `addons\fx_particle\data\clouds_ca.paa` |
| `clouds_preview.jpg` | The cloud sheet on grey and on dark |
| `make_spark.py` | Makes `sparks_ca.png`: 4 x 4 pictures of a glowing streak that tumbles, 128 x 128 each, with the colour painted in. `storm_fx_particle_Sparks` uses only the round one, the first in row 3 |
| `sparks_ca.png` | The sheet, source of `addons\fx_particle\data\sparks_ca.paa`, model `sparks.p3d` |
| `check_in_game.png` | First check in the game (2026-12-22): the ball and the square of the game, our band, our whole band sheet, our cloud. Alpha 1, 2 m, 15 m away |
| `streaks.py` | Writes the flat 3D models `streak_sand_1.p3d` to `streak_snow_night_4.p3d` of the streaks. They use four pictures of `sand_bands_ca.paa` |
| `make_quad.py` | Writes the particle model `addons\fx_particle\data\clouds.p3d` (MLOD): a flat square of 1 x 1 m with the texture. Corners, UVs and the side it faces are the same as in the particle model of the game, checked by comparing both after binarizing |

Make them again (Python with numpy and Pillow):

```powershell
python -I extras\textures\make_bands.py extras\textures\sand_bands_ca.png --preview $env:TEMP\bands
```

```powershell
python -I extras\textures\make_clouds.py extras\textures\clouds_ca.png --preview $env:TEMP\clouds
```

```powershell
hemtt utils paa convert extras\textures\sand_bands_ca.png addons\fx_particle\data\sand_bands_ca.paa
```

```powershell
python -I extras\textures\make_quad.py addons\fx_particle\data\clouds.p3d "zrn\storm\addons\fx_particle\data\clouds_ca.paa"
```

`clouds_ca.png` is converted the same way. The streaks have models of their own, all written by one script:

```powershell
python extras\textures\streaks.py
```

`--preview` saves the sheet on grey, on dark and on sand, to look at it. Another `--seed` gives other bands.
The PNG stays out of the mod, only the PAA is packed.
