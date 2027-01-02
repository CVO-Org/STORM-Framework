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

- **Zeus:** place the module **Storm** from the category STORM. Choose a storm, its modifiers, how strong it gets and how long that takes.
- **Eden editor:** the same module. It waits for a synchronised trigger. Without one, the storm starts with the mission.
- **Single lightning strikes and leaf fall** have modules of their own in the same category. Delete the module of a tree as Zeus, and its leaves stop.
- **Large meteors and space debris** are modules for Zeus, each harmless or lethal. They come down where you place the module.
- **Script**, on any machine:

```sqf
["Sandstorm", 600, 0.75] call storm_core_fnc_request;            // storm, seconds until it is there, strength 0 to 1
["Sandstorm", 600, 0.75, ["Red"]] call storm_core_fnc_request;   // the same with the modifier "Red"
[600] call storm_core_fnc_stop;                                  // end it within 10 minutes
```

- **Your own storm:** start the scenario **STORM Editor** (Singleplayer > Scenarios). You see the storm in the game while you change it. Then copy it as text into the `description.ext` of your mission.
- **Watch and rate the storms:** start the scenario **STORM Feedback** (Singleplayer > Scenarios). Choose a storm in the list or play all of them, on any terrain. "Copy ratings" copies your ratings as text. Paste it into a [GitHub issue](https://github.com/CVO-Org/STORM-Framework/issues/new), so we can make the storms better.
- **Wind without a storm:** you always hear the wind. In the addon options, a server or a mission can also let it blow leaves from the trees and sand or snow over the ground, and irritate the eyes. The stronger the wind, the more.
- **Birds:** flocks of crows sit in the trees near the players and call. They fly off from shots, explosions, vehicles, aircraft, lightning, earthquakes and storms, and come back when it has been quiet for a while. You see them while they fly. They are off by default. Turn them on with the module **Birds: in this mission** in the Eden editor, with the addon option "Birds" of the server, or on the server by script: `storm_fx_avifauna_mode = 2;`. More modules for Eden and Zeus: **Birds: tree** puts a flock into one tree or onto an object, **Birds: scare a tree** makes the nearest flock fly off, **Birds: remove flocks** clears a place or the whole map and can keep it free of birds, and **Birds: circle of crows** lets crows circle over a place, a unit or a vehicle. While the birds are on, crows also circle over a place where several dead have been lying for some minutes (addon option "Crows over the fallen"). The option "Mark players" lets them circle over players who are down; it is off by default because it gives their position away.
- **Addon options:** particle amount, volume of the wind, leaf fall, birds, blinking and more. If your frame rate drops in a storm, lower the particle amount first. A server or a mission can force these options. For a fair PvP, force "Particle amount" to 100 % and turn "Fewer particles at low frame rate" off.

## Storms
There are 21 storms, and some of them have modifiers. Zeus, the Eden editor and the STORM Editor show these texts too, when you hold the mouse over a storm in the list.

<!-- storms: the texts are those of addons/presets/stringtable.xml, change both together -->

**Sand, dust and heat**

| Storm | What it is like | Class name | Modifiers |
|---|---|---|---|
| Sandstorm | Dense orange sand with strong wind. At full strength you see about 30 m. | `Sandstorm` | `LessFog`, `Red`, `Yellow`, `Brown`, `Green`, `Pale`, `Drift`, `Thunder` |
| Dust haze | Dust in hot, still air. Wind and clouds of the mission stay as they are. | `DustHaze` | - |
| Heatwave | A hot day without clouds: hard shadows, clear sight and shimmering air above the ground. | `Heatwave` | - |

**Snow and ice**

| Storm | What it is like | Class name | Modifiers |
|---|---|---|---|
| Snowstorm | Heavy snow with strong wind. At full strength you see about 25 m. | `Snowstorm` | `Bleak`, `LessFog`, `Thunder` |
| Calm snowfall | Dense snowfall with little wind and quiet sounds. | `CalmSnowfall` | `Bleak` |
| White-out | The snowstorm with even more snow in the air. Sky and ground look the same. | `Whiteout` | - |
| Ground blizzard | No new snow: the wind blows lying snow along the ground. | `GroundBlizzard` | - |
| Ice fog | Freezing fog with glittering ice crystals in still air. | `IceFog` | - |

**Rain, wind and fog**

| Storm | What it is like | Class name | Modifiers |
|---|---|---|---|
| Thunderstorm | Rain, wind and lightning that comes closer. Now and then a strike can kill. | `Thunderstorm` | - |
| Monsoon | Warm, heavy rain that splashes on the ground, with distant lightning. | `Monsoon` | - |
| Hurricane | The strongest wind, heavy rain and many strikes close by. Debris and strikes are harmless. | `Hurricane` | - |
| Gale (strong wind, no rain) | Strong wind without rain, weaker than a hurricane. Trees lose their leaves, loose things fly past, and you see as far as before. | `Gale` | - |
| Hailstorm | Hail that gets bigger with the strength of the storm. It is harmless. | `Hailstorm` | `Severe` |
| Dense fog | Thick fog under a closed cover of clouds. The wind stays as it is. | `DenseFog` | - |

**Special and science fiction**

| Storm | What it is like | Class name | Modifiers |
|---|---|---|---|
| Volcanic ash rain | Ash falls from a dark sky, with distant lightning and glowing rocks that fly past. The rocks are harmless. | `AshRain` | - |
| Armageddon | Burning meteors break through dark clouds in a rain of ash and embers. The ground shakes and lightning strikes. Nobody is harmed. | `Armageddon` | `Severe` |
| Meteor shower | Meteors with long trails of fire cross a clear sky and hit the ground with a flash and a bang. Best at night. They are harmless. | `MeteorShower` | `Severe` |
| Nuclear fallout | Fine ash in sickly light. Compass and radios have problems. There is no radiation damage. | `NuclearFallout` | - |
| Wildfire smoke | Dense amber smoke with embers, and here and there burning grass, bushes and trees. The fires can't harm anyone. | `WildfireSmoke` | - |
| Firestorm | In the middle of the fire: flames all around, orange smoke, flying sparks and dry lightning. None of it can harm anyone. | `Firestorm` | - |
| Ion storm | Purple light and many strikes. Some can kill, and they leave fires on the ground and in trees. Compass, radios and devices fail. | `IonStorm` | - |

**Modifiers**

A modifier changes one thing about a storm. You can switch on several, the last one wins where two change the same thing.

| Modifier | Storm | What it changes |
|---|---|---|
| Less fog (`LessFog`) | Sandstorm, Snowstorm | You see farther than in the plain storm. |
| Red (`Red`) | Sandstorm | Red dust. |
| Yellow (`Yellow`) | Sandstorm | Pale yellow desert sand. |
| Brown (`Brown`) | Sandstorm | Dark brown dust that takes away much of the light. |
| Green (`Green`) | Sandstorm | Green light, for foreign worlds or chemicals in the air. |
| Pale (`Pale`) | Sandstorm | Paler colours. |
| Drifting sand (`Drift`) | Sandstorm | Sand that drifts past in streamers and clouds. You see farther than in the plain storm. |
| Lightning (`Thunder`) | Sandstorm, Snowstorm | Lightning that comes closer and disturbs compass and radios. The strikes are harmless. |
| Bleak (`Bleak`) | Snowstorm, Calm snowfall | Dull, dark colours. |
| Dangerous (`Severe`) | Hailstorm | Large stones above 80 % strength. They injure everyone without a roof. |
| Dangerous (`Severe`) | Armageddon | Impacts close to the players. They kill, destroy vehicles and let buildings collapse. |
| Dangerous (`Severe`) | Meteor shower | Impacts close to the players. They kill and destroy vehicles. A roof protects. |

<!-- /storms -->

## Known limits
- **Rain and snow can come late.** They need clouds, and the clouds of the game change slowly. With a clear sky, rain or snow starts up to 40 minutes after the rest of the storm. The modules warn you before. Start the mission with clouds, then it comes in time.
- **Waves and distant lightning** only change if the mission has "Manual Override" for them in the weather settings of the Eden editor.
- **Other scripts and mods that change the weather** work against a running storm. The wind of ACE is paused for that time.
- **Aircraft:** the fog of most storms is the same at every altitude, so pilots are in it too. Only in the snowstorms it gets thinner higher up.
- **Mods with their own trees:** leaves fall from trees that STORM doesn't know as well, but it guesses the size of the crown and the kind of leaves.
- **Birds:** there are only crows, and you only see them in the air. The crow of the game can't sit, so a flock in a tree is heard and not seen. The earthquake of the base game doesn't frighten them, only the one of the Zeus module of ZEN.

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

**Not covered by this license:** the 13 older wind recordings in `addons/fx_wind/data` (all `*.ogg` except `gust_*.ogg`). They were taken from another storm script and reworked, most of them probably from the "Alias Dust Storm Script". We don't have a clear source or license for them. The rights belong to their authors, and this project can't give you any permission to use them.

## Sound credits
The thunder is cut from recordings on freesound.org by -CASK-, BobVoldar, CGEffex, GregorQuendel, InspectorJ, Shuhmi, Spennnyyy, lonemonk, pointedjack and qubodup ([CC BY](https://creativecommons.org/licenses/by/4.0/)) and others ([CC0](https://creativecommons.org/publicdomain/zero/1.0/)). Every file with its source, license and changes is in [`addons/fx_lightning/data/LICENSE.md`](addons/fx_lightning/data/LICENSE.md).

The hail (`addons/presets/data/ambience_hail_*.ogg` and `addons/fx_debris/data/hail_hit_*.ogg`) is cut from [Hailstorm.mp3](https://freesound.org/s/436145/) by [zecchi](https://freesound.org/people/zecchi/) on freesound.org, released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Details in [`addons/fx_debris/data/LICENSE.md`](addons/fx_debris/data/LICENSE.md).

The crows and their wings (`addons/fx_avifauna/data`) are cut from recordings on freesound.org by Borgory, iwanPlays, TheKingOfGeeks360, qubodup, Jofae, Kinoton, anebulafont, _stubb and a user who has left the site, all released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). CC0 needs no credit, but thank you anyway. Every file with its source and changes is in [`addons/fx_avifauna/data/LICENSE.md`](addons/fx_avifauna/data/LICENSE.md).

The gust sounds `addons/fx_wind/data/gust_1.ogg` to `gust_8.ogg` are from the pack [Wind Gusts](https://freesound.org/people/ZIP.Creates/packs/40560/) by [ZIP.Creates](https://freesound.org/people/ZIP.Creates/) on freesound.org, released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). CC0 needs no credit, but thank you anyway. We made them mono and changed their volume and fades. Details in [`addons/fx_wind/data/LICENSE.md`](addons/fx_wind/data/LICENSE.md).
