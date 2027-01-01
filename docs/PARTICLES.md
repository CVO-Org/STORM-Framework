# Particles - Reference and ideas

How particles work in Arma 3, how other games build storms, and what STORM can do better. It is meant for anyone who builds or changes a particle effect. Decisions are in [DESIGN.md](DESIGN.md#particles), not here.

Every statement has a mark that says where it comes from and how sure it is:

| Mark | Meaning | How sure |
|---|---|---|
| **M** | Measured or seen by us in game, in the tests and picture rounds up to 2026-12-17 | Measured |
| **F** | Read in the files of the game (2.22, config and textures of `data_f.pbo`, `bin.pbo`, `plants_f.pbo`, `functions_f.pbo`), not tested in game | Documented |
| **W** | From the BI wiki, page named or linked | Documented |
| **L** | From an article or talk, linked | Documented |
| **C** | Calculated from our config or patches | Follows from the numbers |
| **G** | Guess: it fits what we see, but nobody tested it | Not sure |

Contents: [Part 1: How particles work in Arma 3](#part-1-how-particles-work-in-arma-3) - [Part 2: How other games do it](#part-2-how-other-games-do-it) - [Part 3: Our particles](#part-3-our-particles) - [Not tested](#not-tested)

No test in game was made for this document. Values to start from are always **G** until a picture shows them.

## Part 1: How particles work in Arma 3

### Short version

1. Vectors in `CfgCloudlets` are `{x, up, y}`. In scripts they are `[x, y, up]`. Several classes of STORM have this wrong.
2. The limit depends on the video setting of the player: 15,000 on High, 12,000 on Normal, 9,000 on Low. Not 18,000.
3. The dust of the game uses a soft, shapeless picture: row 12 of `Universal`, picture 8 or 13. Ours uses two pictures with a clear edge, so it looks like balls or like objects.
4. The dust of the game is much darker than ours (often 0.2 to 0.6 instead of 0.65 to 1).
5. A billboard can't be stretched along its movement, and nothing follows a slope on land. Both can be imitated.

### Ways to create them

| Way | What it is | Good for |
|---|---|---|
| `CfgCloudlets` + `setParticleClass` | Everything in one class. Only from a mod, a mission can't bring one (**M**) | The normal case |
| `setParticleParams`, `setParticleRandom`, `setParticleCircle`, `setDropInterval` | The same from a script, with fewer options | Changing values while it runs |
| Both together | Class first, then `setParticleParams` for a few values. Options that only exist in the class stay (**W**, [Particle Effects](https://community.bistudio.com/wiki/Arma_3:_Particle_Effects)) | Night colours, slopes |
| `drop` | One single particle. Since 2.20 it returns an object (**W**, [drop](https://community.bistudio.com/wiki/drop)) | Few, exactly placed particles |

- `setParticleClass` can't calculate. One value like `"0.5 * speedSize"` can make the whole class useless (**W**, [setParticleClass](https://community.bistudio.com/wiki/setParticleClass)). Most dust classes of the game have such values, so copy the numbers and not the class.
- Only in the class, not in a script: `ignoreWind`, `blockAIVisibility`, `destroyOnWaterSurface`, `keepOnSurface`, `particleEffects`, `postEffects` and the `smoke...Coef` values (**W**).
- `blockAIVisibility` is `true` by default (**W**). Particles from `drop` can't turn it off, so they probably block the sight of the AI (**G**).
- `onSurface` with a `circleRadius` puts the particles on the surface. Since 2.22, a third value `true` in `setParticleCircle` turns that off (**W**, [setParticleCircle](https://community.bistudio.com/wiki/setParticleCircle)).

### Axis order

In config, all vectors are `{x, up, y}` (**W**, **M**). The classes of the game agree: their dust has `moveVelocity[] = {0, 1, 0}` to rise, and `positionVar[] = {5, 1, 5}` for a wide and flat area (**F**, `BombDust`). It is the same for `position`, `positionVar`, `moveVelocity`, `moveVelocityVar` and `circleVelocity`.

`positionVar` and `moveVelocityVar` most likely go in both directions, so 5 means -5 to +5 (**G**). The game never moves the centre to make up for it (**F**).

### Movement

| Value | What it does |
|---|---|
| `weight` / `volume` | The density. Air is 1.275 kg/m³: below it the particle rises, above it sinks (**W**) |
| `rubbing` | How strongly the air takes it along, wind included. A large `weight` works against it (**W**) |
| `moveVelocity` | Start speed in m/s. Without `rubbing` it stays |
| `randomDirectionPeriod`, `...Intensity` | A random push every few seconds (**W**). The game uses 0.1 s and 0.02 to 0.2 for dust (**F**) |
| `rotationVelocity` | Turns per second according to the wiki (**W**). The game uses 1 with a variation of 20 to 30 for dust (**F**), so these are probably not full turns (**G**) |
| `ignoreWind` | The wind doesn't push it any more (**W**) |

Densities to copy (**F**): floating dust 1.275 to 1.3, smoke that rises slowly 1.25, falling leaves 1.5 with `rubbing` 0.2, stones 10 to 40 with `rubbing` 0.

- With a density far below 1.275, a particle shoots up like a balloon. This is what our twigs do (see [part 3](#part-3-our-particles)).
- Particles with weight 1.28 and `rubbing` 0.5 to 1.2 reach the speed of the wind within a second or so (**M**).
- `bounceOnSurface` from 0 to 1 makes them collide with the ground, -1 turns it off. The wiki warns twice that it costs a lot of performance (**W**, [ParticleArray](https://community.bistudio.com/wiki/ParticleArray)). The game uses it mostly for stones, shards and cartridges, at 0.01 to 0.15 (**F**).
- **Buildings:** there is no setting for a collision with objects. Our ground sand flew into houses (**M**).
- **Slopes:** no setting follows the ground on land. `keepOnSurface` is documented for water (**W**), and all 15 classes of the game that use it are water effects (**F**). Our veils with it were hardly visible (**M**).

### Look

| Question | Answer |
|---|---|
| Billboard or model? | `Billboard` is a flat picture that always faces the camera. `SpaceObject` is a real 3D model, and only this one can use materials (**W**) |
| Pictures in a sheet | `particleFSNtieth` = rows in the sheet, `particleFSIndex` = row from 0, `particleFSFrameCount` = how many pictures. With `animationSpeed[] = {1000}` and `particleFSLoop = 0` only the last of them is shown (**W**) |
| Size, colour, alpha | Lists over the life time, blended in between (**W**) |
| Fading in and out | Only by alpha: start and end with 0, otherwise it pops (**C**) |
| Soft edge at the ground | Yes. The game fades a particle where it is close to something solid. Below 0.5 m only specks are left (**M**). Probably off on quality Low, which has `highQualityShader = 0` (**F**, effect **G**) |
| Fading near the camera | No setting found (**F**, **W**). Keep large particles out of the first 3 m (**G**) |
| Stretching along the movement | Not possible, there is no setting (**W**). Long models and the rain of the game can imitate it, see part 2 |
| Glow | `emissiveColor`, needs values around 10 to 100 (**W**, the sparks of the game use 10: **F**). Older classes use a negative alpha for it (**F**). By day it has a limit: embers with 30 to 300 were all the same dull brown in front of a bright smoke. With a `color` of {30, 0.4, 0.05} on top they are orange, with 0.8 for green already yellow (**M**, `Ash_Glowing`). A strong glow turns every picture into a flat disc of one colour. **For a real glow use both together:** a negative alpha of the `color`, which adds the particle to the picture, and an `emissiveColor` of about 100 to 300 (**M**, `Sparks` with -50 and {300, 90, 30}). Without the negative alpha, 10, 50 and 200 all looked the same. A 3D model with a glowing material (up to 200,000) was only a flat, pale grain (**M**). To pulse, both have to go down to almost 0. By day the glow is pale, and `CC_Wildfire` makes it duller (**M**) |
| Refraction | `Refract` as shape: RGB has no effect, alpha is the strength (**W**) |
| `particleEffects`, `postEffects` | Another effect that follows each particle, or that starts when it ends (**W**). The game uses it for burning shards with a smoke trail (**F**) |
| Sorting | Not documented. Keep the number of large overlapping particles low, then errors don't show (**G**) |

**Light.** Lamps and headlights light particles but not fog (**M**). In our night pictures, a ball near a lamp has the same brightness from edge to edge, and its neighbour is dark. So the light seems to be calculated once per particle or only at its corners, not for every pixel (**G**). Large particles therefore light up as a whole. Small ones show a soft cone of light instead.

**Colour.** The final colour is the picture times `color`. So a picture that is three times as dark needs three times the colour (**M**, `Universal_02`).

### Limits and cost

This is in the config of the game, `CfgVideoOptions >> Particles` in `bin.pbo` (**F**):

| Setting of the player | Soft limit | Hard limit | Full size particles | Thinning starts / ends at |
|---|---|---|---|---|
| Low | 7,000 | 9,000 | 20 | 50 / 200 m |
| Normal | 10,000 | 12,000 | 40 | 100 / 400 m |
| High | 13,000 | 15,000 | 60 | 200 / 800 m |

- The wiki says 18,000, from an old forum post (**W**, [setDropInterval](https://community.bistudio.com/wiki/setDropInterval)). The config fits our measurement better: with about 15,450 particles, smoke already disappeared too early (**M**).
- **So a storm with 12,000 flakes is over the limit on Low, and at the limit on Normal.** Smoke grenades would suffer there (**G**, until it is tested on these settings). `particlesQuality` returns 0, 1 or 2, so STORM could adapt the amount.
- "Full size particles" is `numFullSizeParticles`. The name sounds as if only so many large particles are drawn in full resolution (**G**).
- **Thinning:** far sources drop up to 4 times fewer particles of up to twice the size. The formula uses the distance and the zoom (**W**, values **F**). The classes of STORM turn this off with 1 and 1.
- **What costs:** mostly the covered pixels, so many large particles on top of each other near the camera (general rule, see part 2). Then bouncing (**W**). 3,000 old dust clouds or about 2,500 new sand particles didn't go below the cap of 100 fps on our PC (**M**).
- `onTimerScript` and `beforeDestroyScript` are paths to scripts that get the position of the particle (**W**). They can't move it. No class in the game's particle config uses them (**F**). Don't use them for thousands of particles.

### Textures and models that fit

All paths start with `\A3\data_f\` and exist in 2.22 (**F**). "Edge" is the steepest change of alpha between two pixels, at 128 x 128. Low means soft.

| Picture | How it looks | Edge | Brightness | Good for |
|---|---|---|---|---|
| `ParticleEffects\Universal\Universal`, row 12, picture 8 | Very soft, no shape at all | **0.04** | 214 | **Haze, thin dust, blowing snow** |
| The same, picture 1 | Soft star, a little more uneven | 0.07 | 214 | The same, for variety |
| The same, picture 13 | Torn patch of dust, darker at the bottom | 0.15 | 223 | Clouds of dust. 49 of about 80 dust classes of the game use it |
| The same, row 13, picture 2 | One dot, a fifth of the width: a `size` of 0.06 is a spark of 1 cm that nobody sees (**M**) | - | 241 | Sparks |
| The same, row 7 to 9 (48 pictures) | Round grey smoke that rolls | 0.15 | 115 | Smoke of fires |
| `...\Universal\Universal_02`, 8 rows, first 40 pictures | Dark grey smoke, uneven | 0.15 | 65 | Dark smoke, ash clouds |
| `cl_basic` | White ball, 64 x 64 | 0.10 | 255 | Flakes. **Too round for dust** |
| `...\Universal\smoke` | White cumulus cloud with drawn lumps | **0.55** | 205 | Thick smoke close up. **Too much like an object for dust** |
| `...\Universal\Universal`, row 13, picture 2 | One white dot | - | 241 | Grains, flakes, hail |
| The same, picture 6 | About 100 small dots in one picture | 0.55 | 241 | Fine snow, sand grains, spray |
| The same, picture 10 | Dense dots | 0.65 | 255 | Fine snow |
| `mrak1` to `mrak4` | Ragged real cloud, 2048 x 2048 | 0.35 | 232 | Far banks of dust or snow (**G**) |
| `...\Universal\Refract` | Bends the picture | - | - | Hot air |

Row and picture: rows count from 0, pictures from 1. Picture 8 of row 12 is `particleFSIndex = 12; particleFSFrameCount = 8; particleFSLoop = 0; animationSpeed[] = {1000};`.

Pictures 6 and 10 of row 13 look like a swarm of insects if a few of them are large and sharp. We have seen this with grains (**M**).

| Model (`SpaceObject`) | Good for |
|---|---|
| `\A3\Plants_F\_Leafs\leaf_damage_small_green.p3d`, `leaf_damage_big_green.p3d`, `leaf_Pines.p3d`, `leaf_OleaEuropaea.p3d`, `leaf_PopulusNigra.p3d` and 13 more | Leaves. The game uses the first one for leaves that fall |
| `\A3\data_f\cl_leaf.p3d`, `cl_leaf2.p3d`, `cl_leaf3.p3d`, `cl_leaf_dry.p3d` | Single leaves, also dry |
| `\A3\data_f\ParticleEffects\Hit_Leaves\Sticks.p3d`, `Sticks_Green.p3d` | Twigs |
| `\A3\data_f\ParticleEffects\Hit_Leaves\Leaves.p3d` | A yellow leaf |
| `\A3\data_f\cl_hay.p3d`, `cl_paper1.p3d`, `cl_plastic1.p3d` | Straw, paper, rubbish |
| `\A3\data_f\ParticleEffects\Universal\StoneSmall.p3d`, `Pstone\PStone.p3d` in the folder above | Small stones |

For rain and snow of the game itself (`setRain`), there are `snowflake4_ca.paa`, `snowflake8_ca.paa`, `snowflake16_ca.paa`, `RainDrops_CA.paa` and `rainNormal_ca.paa` in `\A3\data_f\` (**F**).

### How the game builds its own dust

Values from the config (**F**). They are a good measure of what looks right in this engine.

| Class | Picture | Life | Size | Colour | Highest alpha |
|---|---|---|---|---|---|
| `PersonDust1` (steps) | 12 / 13 | 2.6 s | 0.8 to 15 m | 0.5, 0.5, 0.5 | 0.25 |
| `LeftDust1` (car) | 12 / 13 | 2.6 s | 0.8 to 12 m | 0.2, 0.2, 0.2 | 0.25 |
| `CircleDustTankLong` | 12 / 13 | 10 s | 3 to 9 m | 0.21, 0.19, 0.15 | 0.12 |
| `HousePartDustLong` | 12 / 8 | 15 s | 3 to 8 m | 0.3, 0.3, 0.3 | 0.6 |
| `BombDust` | 12 / 13 | 15 s | 13 to 15 m | 0.6, 0.5, 0.4 | 0.5 |
| `BIS_fnc_sandstorm` (script) | 12 / 8 | 2 s | 5 m | 1, 0.9, 0.8 | 0.2 |
| **Ours, `Dust`** | `cl_basic` | 30 s | up to 7 m | 1, 0.95, 0.8 | 0.1 |
| **Ours, new clouds** | `smoke` | 8 s | 8 to 20 m | 0.32 to 0.85 | 0.18 |

72 of about 80 dust classes of the game use picture 8 or 13 of row 12.

## Part 2: How other games do it

No talk or article was found that explains the storms of Red Dead Redemption 2, The Division or Mad Max in detail. What follows comes from sources that were read, most of them about the single techniques. GDC Vault videos, the BI forum and the feedback tracker couldn't be opened.

### What a real storm looks like

- Sand moves over the ground in **streamers**: long, thin bands that join and split. They are about 0.2 m wide and 1 m apart. In strong wind they turn into clouds with streamers inside. **L**, [Baas and Sherman 2005](https://earthref.org/ERR/88093)
- Blown snow below 1.8 m is called drifting snow, above that it is blowing snow. **L**, [Wikipedia](https://en.wikipedia.org/wiki/Blowing_snow)
- So there are two layers: fast bands at the ground, and a haze above without a shape. A cloud is only a place where the haze is denser.

### Techniques

| Technique | What it does | Arma 3 |
|---|---|---|
| **Layers by distance** | Near flakes, middle and far ones are separate. Disney placed its snow as three layers in the depth of the camera. **L**, [Prep and Landing](https://media.disneyanimation.com/uploads/production/publication_asset/58/asset/prepEFX_xmasInJuly_sig2010.pdf) | **Yes.** One source per layer |
| **Grains plus haze** | Many small specks and a few large soft clouds, with the fog of the engine behind them. **L**, [Unreal forum](https://forums.unrealengine.com/t/any-idea-on-how-to-create-an-sandstorm-effect-in-unreal-engine-4/53773) | **Yes** |
| **Soft particles** | A particle fades where it touches something solid, so there is no hard line. **L**, [GPU Gems 3, chapter 23](https://developer.nvidia.com/gpugems/gpugems3/part-iv-image-effects/chapter-23-high-speed-screen-particles) | **Yes**, the game does it (**M**) |
| **Flipbooks** | A sheet with the pictures of a smoke simulation | **Yes**, rows 7 to 9 of `Universal` |
| **Smooth flipbooks, flow maps** | A second texture moves the picture, so few pictures are enough. Valve blends two layers to hide the restart. **L**, [Valve, SIGGRAPH 2010](https://cdn.akamai.steamstatic.com/apps/valve/2010/siggraph2010_vlachos_waterflow.pdf) | **No**, needs an own shader (**G**) |
| **Stretched billboards** | Unity can stretch a particle by its speed. **L**, [Unity manual](https://docs.unity3d.com/Manual/PartSysRendererModule.html) | **Imitate:** several small particles in a row that move together |
| **Lit smoke** | Light from six directions is stored in the texture, so a lamp lights only one side. **L**, [Unity](https://unity.com/blog/engine-platform/realistic-smoke-with-6-way-lighting-in-vfx-graph) | **No.** Use flat, evenly bright pictures instead, so no wrong light is painted in |
| **Fog that catches light** | Unreal calculates fog in small boxes, with light from lamps. Particles can add fog in one place. **L**, [Volumetric fog](https://dev.epicgames.com/documentation/en-us/unreal-engine/volumetric-fog-in-unreal-engine) | **No.** Imitate it with many small, very thin particles |
| **Particles in low resolution** | Large soft particles are drawn smaller and scaled up, because covered pixels are what costs. **L**, GPU Gems 3 | Not in our hands. The game may do it (**G**) |
| **Cards and sheets** | Large flat meshes with a moving texture, for example for far banks of dust | **Imitate** with a few large `mrak` billboards far away. A moving texture on a model was not looked into |
| **Fog cards** | Large flat planes with a soft fog texture between the camera and the background. Depth fade softens them where they cut the ground. **L**, [Dresssrosa Studios, YouTube](https://www.youtube.com/watch?v=-m2QmiOR2o8), only the title and the chapters were read | **Imitate** with far billboards, see below. Real flat cards need an own model and show a thin line from the side |
| **Pre-warming** | The effect starts at full density, as if it had run for a while | **Imitate:** drop faster for one life time after a source starts |
| **Swirls instead of a rigid curtain** | The wind field has eddies (curl noise), so particles don't all move the same way | **Imitate** with the random push (`randomDirectionPeriod`, `...Intensity`) and with groups of puffs that fly together |
| **Collision on the graphics card** | Snow cards in God of War Ragnarök hit the changed ground. **L**, [80.lv](https://80.lv/articles/santa-monica-s-senior-programmer-on-how-god-of-war-ragnar-k-s-snow-system-was-made) | **Imitate:** check the way with a script before the particle starts |
| **One gust for everything** | In Uncharted 4, one wave of wind moves all plants together. **L**, [Naughty Dog, SIGGRAPH 2016](https://www.advances.realtimerendering.com/other/2016/naughty_dog/NaughtyDog_TechArt_Final.pdf) | **Yes:** dust, sound and wind of STORM could use the same gust |

### Far banks instead of fog cards

Fog cards work well for a camera that doesn't move. In Arma the player walks around, so:

- **Billboards, not cards.** A billboard always faces the camera and never shows its thin edge. A flat `SpaceObject` card would need an own model and shows as a line from the side (**G**).
- **Far away, not near.** The game can't fade a particle near the camera, so a card or a large particle that the player walks through pops (**F**, **W**).
- **Values to start from (G):** 20 to 40 particles with `mrak1` to `mrak4`, 80 to 150 m away, 30 to 60 m large, alpha 0.15 to 0.25. They don't move and live long: `weight = 1.275`, `volume = 1`, `rubbing = 0`, `ignoreWind = 1`, `lifeTime = 30`. The game softens them where they touch the ground (**M**).
- The fog of a storm hides this distance already, so it is item 11 in the list below, with a small effect.

### The common idea

Nobody draws "a cloud". The look comes from many layers that are nearly invisible on their own. The rules for STORM:

1. One particle should hide about 10 % of what is behind it at most. More layers make it denser, not more alpha.
2. A soft picture without its own light and shadow.
3. Movement has to be visible in something small: bands and grains. The haze only gives depth.
4. The engine fog hides the distance, particles work only in the first 30 to 40 m.

### Other Arma mods

| Source | Idea | Licence |
|---|---|---|
| `BIS_fnc_sandstorm` in the game | 5 m puffs, only 2 s long, alpha 0.2, in an area of 20 x 20 m around the player | Part of the game. Only read |
| ALIAScartoons, weather scripts on the Workshop, for example the snow storm | Not looked into | **No licence found.** Don't copy anything |
| Rotor wash mods for Arma Reforger, for example [Better Rotor Wash](https://reforger.armaplatform.com/workshop/672358F1AE7137BE) | Thicker dust and snow | APL according to the search result. Another engine, so nothing to take over |

## Part 3: Our particles

### What is weak, and why

First the mistake that concerns most classes: the **vectors are written as `{x, y, up}`**. `positionVar[] = {20, 20, 7}` was meant as 40 m wide and 14 m high. The game reads it as 40 m high and 14 m deep. If the variation goes in both directions (**G**, see [Axis order](#axis-order)), this is where the particles start above a player on flat ground (**C**):

| Class | Starts at (metres from the ground) | Below the ground |
|---|---|---|
| `Snow`, `Ash`, `Hail` | -19 to +21 | 48 % |
| `Dust`, `SnowBurst`, `Smoke` | -13 to +7 | 65 % |
| `Branches` | -28 to +12 | 70 % |
| `Embers` | -43 to +17 | 72 % |
| `HeatShimmer` | -90 to +30 | 75 % |

So about half of the snow and two thirds of the dust probably cost performance and particle limit and are never seen. With the right order, the same number of particles looks about twice as dense.

Fixed in #168 (`Snow`, `Ash`, `Hail`, `Embers`, `HeatShimmer`) and in the PR after it (`Dust`, `SnowBurst`, `Smoke`, `Branches`, with the dust picture of the game).

| Preset | Weak point | Why |
|---|---|---|
| `Dust_35` to `Dust_100` | Hardly visible | Spread over up to 100 m, only about 20 of 600 within 30 m (**M**). Round white picture, bright colour |
| `SnowBurst` | The same | It is the dust in white |
| `Snow`, `Ash` | Thin. 12,000 particles are too many for Low and Normal | Axis order. Flakes live 12 s but fall only 4 s |
| `Hail` | Flies sideways at 12 m/s and only falls by its weight (**C**) | `moveVelocity[] = {0, 0, -12}` is south, not down |
| `Branches` | Rise to about 1,400 m (**M**) | Density 0.001, about 1,000 times lighter than air. Start speed up to 15 m/s upwards (**C**). `sizeVar = 3` with a size of 0.2 also gives strange sizes |
| `Embers`, `HeatShimmer` | Most of it is in the wrong place | Axis order |
| `Smoke_50`, `Smoke_100` | Round balls | Same picture and area as the dust |
| New clouds, round 2 and 3 | Look like objects, at night like an explosion | The picture `smoke` has hard edges and painted light. 8 to 20 m large, so few and big. See below |
| New ground sand, round 3 | Single puffs instead of bands, comes into houses | 1.5 to 5 m large and spread at random, no check of the way |
| New haze, round 3 | Round balls near lamps | `cl_basic` is flat in the middle with a clear edge. 9 to 16 m large |

### The four open problems

**1. At night near lamps, dust glows or looks like balls.** Three reasons (**G**, they fit the pictures):
- The dust has a colour of 0.5 to 0.85, the asphalt beside it is much darker. Under the same lamp, the dust is several times brighter.
- A large particle lights up as a whole, because the light isn't calculated per pixel.
- The fog behind it stays black, so every edge is visible.

What to do: a second set of classes for the night. Picture 8, not larger than 4 m, colour about 0.22, alpha 0.06, and twice as many of them. Then the lamp should have a soft cone of light. Switch with `sunOrMoon`, later perhaps with `getLightingAt`, which also returns the light of lamps at an object (**W**, [getLightingAt](https://community.bistudio.com/wiki/getLightingAt)).

**2. Clouds look like objects and not like denser dust.** Don't draw a cloud, make a **denser place**: 10 to 15 small, soft puffs, close together, that fly with the wind as a group. Each one is nearly invisible, only together they are a cloud with a shape that is different every time. For this, the source must move with the wind for 1 to 2 s while it drops, and then jump to a new place upwind. `fnc_moveSources` sets the position every frame already, so this is a small addition.

**3. Sand and snow that sweep over the ground.** A band is a row of 8 small puffs, 1 m apart, that fly one behind the other. This imitates the streamers and needs no stretching. For slopes and houses, a script checks each band before it starts:

```sqf
// idea, only checked with the linter, not tested in game. _life is the life time of the particles in seconds
private _point = player getPos [random 25, random 360];
private _start = AGLToASL [_point select 0, _point select 1, 0.7];
private _normal = surfaceNormal _start;

// the wind, but parallel to the slope
private _velocity = wind vectorDiff (_normal vectorMultiply (wind vectorDotProduct _normal));
private _end = _start vectorAdd (_velocity vectorMultiply _life);

// hill or edge on the way, wall on the way, roof above
if ( abs ((_end select 2) - getTerrainHeightASL _end - 0.7) > 0.7 ) exitWith {};
if ( lineIntersectsSurfaces [_start, _end, objNull, objNull, true, 1] isNotEqualTo [] ) exitWith {};
if ( lineIntersectsSurfaces [_start, _start vectorAdd [0, 0, 20], objNull, objNull, true, 1] isNotEqualTo [] ) exitWith {};
```

- The class needs `ignoreWind = 1` and `rubbing = 0`, so that the particles keep this speed. The speed comes from `setParticleParams` after `setParticleClass`. It is open whether this works again and again on the same source; search results mention a bug report about it that couldn't be opened.
- First step without a slope: leave the wind on, keep the life at 1.2 s. At 12 m/s and 5 degrees, the height is then wrong by about 1.3 m at the end (**C**).
- About 30 bands per second need about 90 line checks per second. That should be cheap (**G**).
- Keep the middle at 0.7 m or higher, because the game fades out everything lower (**M**).

**4. Twigs and hail.** Both are mistakes in the numbers, see the values below. Twigs get the density of the falling leaves of the game.

### Improvements, sorted by effect against effort

| # | What | Effect | Effort |
|---|---|---|---|
| 1 | Correct the axis order in all classes, and the density of the twigs | Large, for all storms | Small |
| 2 | Picture 8 and 13 of row 12 instead of `cl_basic` and `smoke` for everything that is dust, haze or blown snow | Large | Small |
| 3 | Dust stays within 30 m and 5 m height, darker colours | Large | Small |
| 4 | Fewer flakes: 6,000 with a life of 6 s. Keep every storm below 6,000 to 7,000 particles, so it works on every setting | Large for players on Low and Normal | Small |
| 5 | Classes for the night | Large at night | Medium |
| 6 | Denser places: sources that fly with the wind | Large | Medium |
| 7 | Bands over the ground, first without slopes, then with | Large, also for GroundBlizzard | Medium to large |
| 8 | Leaves and paper for Gale and Sandstorm | Medium | Small |
| 9 | Amount by `particlesQuality` | Medium, only Low and Normal | Small |
| 10 | Own textures | Medium to large | Large |
| 11 | Far banks with `mrak` pictures, 80 to 150 m away | Small in fog | Small |
| 12 | ~~Pre-warming~~: not wanted. A player can wait a few seconds until the storm has filled the air (Zorn, 2026-12-22) | - | - |

### Values to start from

All **G**. Vectors are `{x, up, y}`. `height` of the preset is 0, except for snow and hail. For row 12, every class also needs `particleFSNtieth = 16; particleFSIndex = 12; particleFSLoop = 0; animationSpeed[] = {1000};`.

| | Haze | Denser place | Band | Night haze |
|---|---|---|---|---|
| Picture (`particleFSFrameCount`) | 8 | 13 and 8 mixed | 8 | 8 |
| `lifeTime` ± | 6 ± 2 | 4 ± 1 | 2 ± 0.3 | 5 ± 1 |
| `size[]` | {4, 6, 8, 9} | {1.5, 3, 4.5, 6} | {0.6, 1, 1.4, 1.8} | {2, 3, 4} |
| Colour by day (sand) | 0.6, 0.5, 0.38 | 0.5, 0.41, 0.3 | 0.62, 0.52, 0.4 | 0.22, 0.18, 0.14 |
| `alpha` over the life | 0, 0.1, 0.1, 0 | 0, 0.12, 0.08, 0 | 0, 0.3, 0.25, 0 | 0, 0.06, 0.06, 0 |
| `position` / `positionVar` | {0, 2.5, 0} / {30, 2.5, 30} | {0, 1.5, 0} / {3, 1, 3} | {0, 0, 0} / {0.2, 0.05, 0.2} | {0, 2.5, 0} / {25, 2.5, 25} |
| `weight` / `volume` / `rubbing` | 1.28 / 1 / 0.5 | 1.28 / 1 / 0.5 | 1.275 / 1 / 0 with `ignoreWind` | 1.28 / 1 / 0.5 |
| Live particles | 500 | 200 | 500 | 1,000 |

- With 500 haze particles, about 14 % of the view is hidden at 10 m and 36 % at 30 m (**C**, rough estimate: number x area x alpha of the picture). That fits a dust haze without hiding the near things.
- For snow the same, with a colour of 0.8, 0.85, 0.9 by day.
- Start with the same turning as the game: `rotationVelocity = 1`, `rotationVelocityVar = 20`.

Corrections of the old classes:

| Class | New values |
|---|---|
| `Snow`, `Ash` | `position[] = {0, 3, 0}`, `positionVar[] = {20, 7, 20}`, `moveVelocityVar[] = {5, 0, 5}`, `circleVelocity[] = {0, 0, 0}`, `lifeTime = 6` |
| `Hail` | The same area, `moveVelocity[] = {0, -12, 0}`, `moveVelocityVar[] = {1, 3, 1}`. Life 3 stays |
| `Branches` | `weight = 1.5`, `volume = 1`, `rubbing = 0.2`, `position[] = {0, 3, 0}`, `positionVar[] = {25, 3, 25}`, `moveVelocity[] = {0, 1, 0}`, `moveVelocityVar[] = {3, 2, 3}`, `circleVelocity[] = {0, 0, 0}`, `circleRadius = 0`, `size[] = {1}`, `sizeVar = 0.3`, `bounceOnSurface = 0.05` |
| Leaves (new) | As `Branches`, with `leaf_damage_small_green.p3d` and size 0.8 |
| `Embers` | `position[] = {0, 2, 0}`, `positionVar[] = {30, 4, 30}`, `moveVelocity[] = {0, 0.3, 0}`, `moveVelocityVar[] = {1, 0.5, 1}` |
| `HeatShimmer` | `position[] = {0, 0.8, 0}`, `positionVar[] = {60, 0.5, 60}`, `moveVelocity[] = {0, 0.2, 0}` |
| `Dust`, `SnowBurst`, `Smoke` | `weight = 1.28`, `rubbing = 0.5`, `moveVelocityVar[] = {1, 0.6, 1}`, `sizeVar = 0.8`, `lifeTime = 12`, sources 4 s upwind. With `rubbing` 0.013 and up to 5 m/s in any direction, they flew crisscross and collected around a player who stood still |
| `Dust_High`, `Smoke_High`, `SnowHaze_High`, `Dust_Cloud_Own_High` (new) | The upper layer: starts at 4 to 15 m, about 1.4 times as large, `rubbing = 0.7`, so it is faster in the wind. `positionVar` instead of a `circleRadius`, so the clouds are also right above the player |

### Would own textures help?

Yes, but not first. Row 12 is enough for haze and denser places. An own texture helps for two things the game has no picture for (**F**): a **long, torn band**, and a soft cloud without painted light in several shapes.

How to make them:

1. Paint or render a sheet of 2048 x 2048 with 4 x 4 pictures. Krita or GIMP are enough for bands, Blender can render smoke. Grey around 200, nearly the same brightness everywhere, only the alpha has a shape. No picture touches the border of its field.
2. Save it as PNG with alpha and convert it: `hemtt utils paa convert dust_ca.png dust_ca.paa`.
3. Build a flat square in Object Builder (Arma 3 Tools) with this texture, like `Universal.p3d`. That model is the `particleShape`.
4. For bands: `angleVar = 0` and no turning, then the band should stay level in the picture (**G**). It looks right when the wind comes from the side, less so when you look into it.

Own work has no licence problem. Pictures from the internet need a licence that allows it.

**Done (#175, 2026-12-22):** two own sheets, made by script in `extras\textures` (texture, model and preview), classes in `addons\fx_particle\CfgCloudlets_Own.hpp`:
- `Dust_Cloud_Own` 1 to 4: soft clouds without painted light, one row of the sheet per class. The modifier `Drift` of `Sandstorm` uses them instead of `SandHaze` and `SandLow`. At night, lit by the lamps, they look like soft dust, which the `smoke` picture of `SandLow` couldn't do. `SandHaze` and `SandLow` stay in the mod for missions.
- The [streamers](DESIGN.md#streamers) `SandStreamers` and `SnowStreamers` (2026-12-29), since 0.6.3 in `addons\sfx_blowing`: long, thin, torn streaks as flat 3D particles 10 to 16 cm above the ground, in short gusts. They replaced the bands made from pictures of the game. As billboards they turned with the camera. The game ignores the picture settings (`particleFSNtieth` and so on) of `SpaceObject` particles, so they can't be animated.
- Pictures of 2026-12-25 (**M**):
  - A source that stands still for about a second only makes a lump, also with a long life. A burst of the streamers therefore lasts 2.5 s, 25 m of a band in a wind of 10 m/s.
  - Snow patches that lie on the ground (`UniversalOnSurface`, `keepOnSurface`) weren't visible at all. Removed again.
  - Ice crystals of 14 mm can't be seen, neither by day nor at night.
  - One source makes at most 1,000 particles per second. For splashes that live 0.2 s, that is only enough for an area of about 8 m around the player.
- The game shows one picture of the sheet per class (checked close up). For now each class takes the first picture of one row and a preset uses four classes. Whether one class can show other or random pictures is not tested yet.

### Test plan

Five experiments, sorted by what they tell us. Variants go into `tools\pictures\storms\variants.hpp`, their classes into `addons\fx_particle`. The views `motion`, `dark` and `house` exist only on the local branch `sandstorm-look`. Every run needs a go of the test coordinator.

| # | Question | Variants | Look at |
|---|---|---|---|
| 1 | Is the axis order right, and does the variation go both ways? | Old and corrected `Snow`, `Hail` and `Branches`, the same number of particles | Are there about twice as many flakes? Does hail fall, do twigs stay low? |
| 2 | Is it the picture? | `Sandstorm_haze` from round 3 four times, only with another picture: `cl_basic`, `smoke`, picture 13, picture 8 | Balls and edges, by day and at night near lamps |
| 3 | What makes the night bright? | Picture 8 with: day values, colour 0.22, size 4 m, both | Is there a cone of light instead of balls? |
| 4 | Denser places | One large cloud, 12 puffs at random, 12 puffs as a group that flies with the wind | Does it look like dust or like an object? Needs `motion` |
| 5 | Bands over the ground | Single puffs, rows of 8, rows of 8 with slope and house check | Runway, house and a slope. The slope needs a new view in the mission |

```powershell
.\tools\pictures.ps1 particles -Preset Snow,Hail,Branches -Name axis_old
```

```powershell
.\tools\pictures.ps1 storms -Storm Sandstorm_pic_basic,Sandstorm_pic_smoke,Sandstorm_pic_13,Sandstorm_pic_8 -Intensity 100 -View foot,dark -Time day,night -Name picture
```

The names `Sandstorm_pic_...` don't exist yet. One more check without pictures: 12,000 flakes and a smoke grenade on Low, Normal and High, to confirm the particle limits.

## Not tested

- Everything marked **G**, most of all: variation in both directions, light per particle, `setParticleParams` again and again, and the effect of `numFullSizeParticles`.
- What the soft limit does in contrast to the hard one.
- Whether sand can also be drawn by the rain of the game, which can make long drops (`dropWidth`, `dropHeight`, **W**, [setRain](https://community.bistudio.com/wiki/setRain)). It would need rain and an overcast of 0.5, so it's only an idea.
