// Copy of CfgStorms in extras\examples\description.ext, for the suite stormPresets. Change both together.
// Included in cfg_presets.hpp

import Snowstorm from CfgStorms;

// The snowstorm of the mod with three changes. What isn't here stays as it is
class myMission_WhiteOut: Snowstorm {
    displayName = "White-out";                  // name in the lists of the modules
    description = "Snow so dense that you lose sight of your own feet.";    // tooltip there, what the storm is like

    fog_viewDistance = 8;                       // metres. The mod has 13
    class postProcessing: postProcessing {
        colorCorrections = "myMission_post_Dark";
    };
    ai_skill_coef = 0.5;                        // the AI sees and aims better than in the storm of the mod: half of the effect, also at full intensity
};

// A storm from nothing: effects that aren't in it are not changed. Here weather and AI stay as they are.
// Only the birds leave in every storm. avifauna = ""; would leave them calm, avifauna_coef = 0.3; would only make them call less
class myMission_DustOnly {
    scope = 2;                                  // 2: can be used, 0: only a base for other classes
    displayName = "Dust";
    description = "Only dust in the air, with the weather of the mission.";

    particles[] = {"storm_presets_Dust_50", "storm_presets_Branches"};
    sounds[] = {"storm_fx_wind_WindBursts"};
    sounds_coef = 0.5;
};

// An own modifier for a storm of the mod: a class with the same name, without import. Everything else of the storm stays
class Sandstorm {
    class modifiers {
        class myMission_Night {
            displayName = "Night";              // name in the list of modifiers
            description = "A darker sandstorm.";

            class postProcessing { colorCorrections = "myMission_post_Dark"; };
        };
        // not in the example: for the suite modifiers
        class autotest_Dark {
            displayName = "Autotest dark";
            class postProcessing { colorCorrections = "storm_presets_CC_Ash"; };
        };
    };
};
