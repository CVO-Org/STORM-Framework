// Copy of CfgStorm_EffectPresets in extras\examples\description.ext, for the suite stormPresets. Change both together.
// Included in cfg_presets.hpp

import storm_fx_weather_fog_Dynamic_40 from CfgStorm_EffectPresets;
import storm_fx_post_CC_ColdSnow from CfgStorm_EffectPresets;

// denser fog, everything else as in the mod
class myMission_fog_WhiteOut: storm_fx_weather_fog_Dynamic_40 {
    value = 0.6;                                // density, 0 to 1. The mod has 0.4
};

// a darker picture
class myMission_post_Dark: storm_fx_post_CC_ColdSnow {
    brightness = 0.6;
};
