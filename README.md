<p align="center">
<img alt="STORM Framework Logo" src="extras/branding/logo+storm+framework.png" width="300" height="300">
</p>

# STORM Framework

Dynamic, immersive weather events for Arma 3: sandstorms, snowstorms and more, with weather, fog, wind, particles, sound, post-processing and AI skill handled together, JIP and dedicated server compatible.

> [!WARNING]
> **Rebuilt from scratch and still in development.** Missions made for the old closed beta (0.5) don't work with this version, and names can still change.
> The previous codebase is archived in the [`v0.5.0.8.broken`](https://github.com/CVO-Org/STORM-Framework/tree/v0.5.0.8.broken) branch. Its last release is [`v0.5.0.8.beta`](https://github.com/CVO-Org/STORM-Framework/releases/tag/v0.5.0.8.beta).

## Dependencies
- [CBA_A3](https://steamcommunity.com/workshop/filedetails/?id=450814997)
- [ACE3](https://steamcommunity.com/workshop/filedetails/?id=463939057)

## How to use it
The mod has to be loaded on the server and on all clients. There is one storm at a time: a new one blends into the running one, and at the end the weather from before comes back.

- **Zeus:** place the module **Storm** from the category STORM. Choose a storm, how strong it gets and how long that takes.
- **Eden editor:** the same module. It waits for a synchronised trigger. Without one, the storm starts with the mission.
- **Single lightning strikes and falling leaves** have modules of their own in the same category. Delete the module of a tree as Zeus, and its leaves stop.
- **Large meteors and space debris** are modules for Zeus, each harmless or lethal. They come down where you place the module.
- **Script**, on any machine:

```sqf
["storm_presets_Sandstorm", 600, 0.75] call storm_core_fnc_request;  // storm, seconds until it is there, strength 0 to 1
[600] call storm_core_fnc_stop;                                      // end it within 10 minutes
```

- **Your own storm:** start the scenario **STORM Editor** (Singleplayer > Scenarios). You see the storm in the game while you change it. Then copy it as text into the `description.ext` of your mission.
- **Watch and rate the storms:** start the scenario **STORM Feedback** (Singleplayer > Scenarios). Choose a storm in the list or play all of them, on any terrain. "Copy ratings" copies your ratings as text. Paste it into a [GitHub issue](https://github.com/CVO-Org/STORM-Framework/issues/new), so we can make the storms better.
- **Addon options:** particle amount, volume of the wind, falling leaves, blinking and more. If your frame rate drops in a storm, lower the particle amount first.

## Storms
There are 35 storms. Zeus, the Eden editor and the STORM Editor show these texts too, when you hold the mouse over a storm in the list.

<!-- storms: the texts are those of addons/presets/stringtable.xml, change both together -->

**Sand, dust and heat**

| Storm | What it is like | Class name |
|---|---|---|
| Sandstorm | Dense orange sand with strong wind. At full strength you see about 10 m. | `storm_presets_Sandstorm` |
| Sandstorm, light | A sandstorm with paler colours and less fog. | `storm_presets_Sandstorm_Light` |
| Sandstorm, red | A sandstorm of red dust. | `storm_presets_Sandstorm_Red` |
| Sandstorm, yellow | A sandstorm of pale yellow desert sand. | `storm_presets_Sandstorm_Yellow` |
| Sandstorm, brown | Dark brown dust that takes away much of the light. | `storm_presets_Sandstorm_Brown` |
| Sandstorm, drifting sand | Sand that drifts past in bands and clouds. You see farther than in the plain sandstorm. | `storm_presets_Sandstorm_Drift` |
| Sandstorm with dry lightning | A sandstorm with lightning that comes closer, and with less fog than the plain one. | `storm_presets_Sandstorm_Thunder` |
| Dust storm, green | A sandstorm with green light, for foreign worlds or chemicals in the air. | `storm_presets_Duststorm_Green` |
| Dust haze | Dust in hot, still air. Wind and clouds of the mission stay as they are. | `storm_presets_DustHaze` |
| Heatwave | A hot day without clouds: hard shadows, clear sight and shimmering air above the ground. | `storm_presets_Heatwave` |

**Snow and ice**

| Storm | What it is like | Class name |
|---|---|---|
| Snowstorm | Heavy snow with strong wind. At full strength you see about 10 m. | `storm_presets_SnowStorm` |
| Snowstorm, less fog | The snowstorm with a longer sight, about 25 m at full strength. | `storm_presets_SnowStorm_lessFog` |
| Snowstorm, white-out | The snowstorm with even more snow in the air. Sky and ground look the same. | `storm_presets_SnowStorm_WhiteOut` |
| Snowstorm, bleak | The snowstorm in dull, dark colours. | `storm_presets_SnowStorm_Bleak` |
| Snowstorm, calm | Dense snowfall with little wind and quiet sounds. | `storm_presets_SnowStorm_Calm` |
| Snowstorm, calm and bleak | Dense snowfall with little wind, in dull, dark colours. | `storm_presets_SnowStorm_Calm_Bleak` |
| Snowstorm with lightning | The snowstorm with lightning close by. The strikes are harmless. | `storm_presets_SnowStorm_Thunder` |
| Ground blizzard | No new snow: the wind blows lying snow along the ground. The air above stays clearer. | `storm_presets_GroundBlizzard` |
| Ice fog | Freezing fog on the ground with glittering ice crystals in still air. | `storm_presets_IceFog` |

**Rain, wind and fog**

| Storm | What it is like | Class name |
|---|---|---|
| Thunderstorm | Rain, wind and lightning that comes closer. Now and then a strike can kill. | `storm_presets_Thunderstorm` |
| Monsoon | Warm, heavy rain that splashes on the ground, with distant lightning. | `storm_presets_Monsoon` |
| Hurricane | The strongest wind, heavy rain and many strikes close by. Debris and strikes are harmless. | `storm_presets_Hurricane` |
| Gale (strong wind, no rain) | Strong wind without rain, weaker than a hurricane. Trees lose their leaves, loose things fly past, and you see as far as before. | `storm_presets_Gale` |
| Hailstorm | Hail that gets bigger with the strength of the storm. It is harmless. | `storm_presets_Hailstorm` |
| Hailstorm (dangerous) | The hailstorm with large stones above 80 % strength. They injure everyone without a roof. | `storm_presets_Hailstorm_Severe` |
| Dense fog | Thick fog under a closed cover of clouds. The wind stays as it is. | `storm_presets_DenseFog` |

**Special and science fiction**

| Storm | What it is like | Class name |
|---|---|---|
| Volcanic ash rain | Ash falls from a dark sky, with distant lightning and glowing rocks that fly past. The rocks are harmless. | `storm_presets_AshRain` |
| Armageddon | Burning meteors break through dark clouds in a rain of ash and embers. The ground shakes and lightning strikes. Nobody is harmed. | `storm_presets_Armageddon` |
| Armageddon (dangerous) | Armageddon with impacts close to the players. They kill, destroy vehicles and let buildings collapse. | `storm_presets_Armageddon_Severe` |
| Meteor shower | Meteors with long trails of fire cross a clear sky and hit the ground with a flash and a bang. Best at night. They are harmless. | `storm_presets_MeteorShower` |
| Meteor shower (dangerous) | The meteor shower with impacts close to the players. They kill and destroy vehicles. A roof protects. | `storm_presets_MeteorShower_Severe` |
| Nuclear fallout | Fine ash in sickly light. Compass and radios have problems. There is no radiation damage. | `storm_presets_NuclearFallout` |
| Wildfire smoke | Dense amber smoke with embers, and here and there burning grass, bushes and trees. The fires can't harm anyone. | `storm_presets_WildfireSmoke` |
| Firestorm | In the middle of the fire: flames all around, orange smoke, flying sparks and dry lightning. None of it can harm anyone. | `storm_presets_Firestorm` |
| Ion storm | Purple light and many strikes. Some can kill, and they leave fires on the ground and in trees. Compass, radios and devices fail. | `storm_presets_IonStorm` |

<!-- /storms -->

## Known limits
- **Rain and snow can come late.** They need clouds, and the clouds of the game change slowly. With a clear sky, rain or snow starts up to 40 minutes after the rest of the storm. The modules warn you before. Start the mission with clouds, then it comes in time.
- **Waves and distant lightning** only change if the mission has "Manual Override" for them in the weather settings of the Eden editor.
- **Other scripts and mods that change the weather** work against a running storm. The wind of ACE is paused for that time.
- **Aircraft:** in the sandstorms and snowstorms the fog is dense near the ground and thinner higher up, so pilots see more than infantry.
- **Mods with their own trees:** leaves fall from trees that STORM doesn't know as well, but it guesses the size of the crown and the kind of leaves.

<!-- workshop-skip -->
## Documentation
- [Design](docs/DESIGN.md) - how the rebuild works and why
- [Diagrams](docs/DIAGRAMS.md) - how a storm starts, changes and ends on the server and the clients, which add-on does what, and where the data is kept
- [Weather engine](docs/WEATHER-ENGINE.md) - what we know about the weather in Arma 3: measurements, quirks and rules for overcast, rain, snow, fog, wind and temperature
- [Own storms in a mission](extras/examples/description.ext) - example for `description.ext`
- [Own storms in a mod](extras/extension-template/README.md) - template for an extension mod, with a guide for beginners
<!-- /workshop-skip -->

## License
[Arma Public License No Derivatives (APL-ND)](LICENSE)

**Not covered by this license:** the 13 older wind recordings in `addons/fx_sound/data` (all `*.ogg` except `gust_*.ogg` and `ambience_hail_*.ogg`). They were taken from another storm script and reworked, most of them probably from the "Alias Dust Storm Script". We don't have a clear source or license for them. The rights belong to their authors, and this project can't give you any permission to use them.

## Sound credits
The thunder is cut from recordings on freesound.org by -CASK-, BobVoldar, CGEffex, GregorQuendel, InspectorJ, Shuhmi, Spennnyyy, lonemonk, pointedjack and qubodup ([CC BY](https://creativecommons.org/licenses/by/4.0/)) and others ([CC0](https://creativecommons.org/publicdomain/zero/1.0/)). Every file with its source, license and changes is in [`addons/sfx_lightning/data/LICENSE.md`](addons/sfx_lightning/data/LICENSE.md).

The hail (`addons/fx_sound/data/ambience_hail_*.ogg` and `addons/sfx_debris/data/hail_hit_*.ogg`) is cut from [Hailstorm.mp3](https://freesound.org/s/436145/) by [zecchi](https://freesound.org/people/zecchi/) on freesound.org, released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Details in [`addons/sfx_debris/data/LICENSE.md`](addons/sfx_debris/data/LICENSE.md).

The gust sounds `addons/fx_sound/data/gust_1.ogg` to `gust_8.ogg` are from the pack [Wind Gusts](https://freesound.org/people/ZIP.Creates/packs/40560/) by [ZIP.Creates](https://freesound.org/people/ZIP.Creates/) on freesound.org, released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). CC0 needs no credit, but thank you anyway. We made them mono and changed their volume and fades. Details in [`addons/fx_sound/data/LICENSE.md`](addons/fx_sound/data/LICENSE.md).
