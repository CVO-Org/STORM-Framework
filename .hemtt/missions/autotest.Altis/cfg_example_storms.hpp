// Copy of CfgStorm_Presets in extras\examples\description.ext, for the suite stormPresets. Change both together.
// Included in cfg_presets.hpp

import storm_presets_SnowStorm from CfgStorm_Presets;

// The snowstorm of the mod with three changes. What isn't here stays as it is
class myMission_WhiteOut: storm_presets_SnowStorm {
    displayName = "White-out";                  // name in the lists of the modules
    description = "Snow so dense that you lose sight of your own feet.";    // tooltip there, what the storm is like

    class fog: fog           { presets[] = {"myMission_fog_WhiteOut"}; };
    class post: post         { presets[] = {"myMission_post_Dark", "storm_fx_post_FG_Storm_10"}; };
    class ai_skill: ai_skill { coef = 0.5; };   // the AI sees and aims better than in the storm of the mod: half of the effect, also at full intensity
};

// A storm from nothing: effects that aren't in the list are not changed. Here weather and AI stay as they are
class myMission_DustOnly {
    scope = 2;                                  // 2: can be used, 0: only a base for other classes
    displayName = "Dust";
    description = "Only dust in the air, with the weather of the mission.";

    class particle { presets[] = {"storm_fx_particle_Dust_50", "storm_fx_particle_Branches"}; coef = 1; };
    class sound    { presets[] = {"storm_fx_sound_WindBursts"}; coef = 0.5; };
};
