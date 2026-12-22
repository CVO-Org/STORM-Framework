<p align="center">
<img alt="STORM Framework Logo" src="extras/branding/logo+storm+framework.png" width="300" height="300">
</p>

# STORM Framework

Dynamic, immersive weather events for Arma 3: sandstorms, snowstorms and more, with weather, fog, wind, particles, sound, post-processing and AI skill handled together, JIP and dedicated server compatible.

> [!WARNING]
> **Rebuilt from scratch and still in development.** Missions made for the old closed beta (0.5) don't work with this version. The looks of the storms are first estimates.
> The previous codebase is archived in the [`v0.5.0.8.broken`](https://github.com/CVO-Org/STORM-Framework/tree/v0.5.0.8.broken) branch. Its last release is [`v0.5.0.8.beta`](https://github.com/CVO-Org/STORM-Framework/releases/tag/v0.5.0.8.beta).

## Dependencies
- [CBA_A3](https://steamcommunity.com/workshop/filedetails/?id=450814997)
- [ACE3](https://steamcommunity.com/workshop/filedetails/?id=463939057)

<!-- workshop-skip -->
## Documentation
- [Design](extras/design/DESIGN.md) - how the rebuild works and why
- [Weather engine](extras/design/WEATHER-ENGINE.md) - what we know about the weather in Arma 3: measurements, quirks and rules for overcast, rain, snow, fog, wind and temperature
- [Own storms in a mission](extras/examples/description.ext) - example for `description.ext`
- [Own storms in a mod](extras/extension-template/README.md) - template for an extension mod, with a guide for beginners
<!-- /workshop-skip -->

## License
[Arma Public License No Derivatives (APL-ND)](LICENSE)

**Not covered by this license:** the 13 older wind recordings in `addons/fx_sound/data` (all `*.ogg` except `gust_*.ogg`). They were taken from another storm script and reworked, most of them probably from the "Alias Dust Storm Script". We don't have a clear source or license for them. The rights belong to their authors, and this project can't give you any permission to use them.

## Sound credits
The gust sounds `addons/fx_sound/data/gust_1.ogg` to `gust_8.ogg` are from the pack [Wind Gusts](https://freesound.org/people/ZIP.Creates/packs/40560/) by [ZIP.Creates](https://freesound.org/people/ZIP.Creates/) on freesound.org, released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). CC0 needs no credit, but thank you anyway. We made them mono and changed their volume and fades. Details in [`addons/fx_sound/data/LICENSE.md`](addons/fx_sound/data/LICENSE.md).
