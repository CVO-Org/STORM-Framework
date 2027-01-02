// The start of the addon. The game reads this file, and this file includes all others.

class CfgPatches {
    class mytag_mystorms_storms {
        name = "My Storms";
        author = "Your Name";
        requiredVersion = 2.20;

        // Your addon is loaded after these. Add the addon of an effect here before you use the effect
        requiredAddons[] = {
            "storm_core",
            "storm_core_particle",
            "storm_core_sound",
            "storm_core_post",
            "storm_fx_weather",
            "storm_fx_wind",
            "storm_fx_fog",
            "storm_fx_skill",
            "storm_fx_lightning",
            "storm_fx_blink",
            "storm_presets"         // dust, snow, colours and everything else that belongs to no single effect
        };

        units[] = {};
        weapons[] = {};
    };
};


// The storms
#include "CfgStorms.hpp"

// The parts of the storms, one file per effect
class CfgStorm_EffectPresets {
    #include "effects\weather.hpp"
    #include "effects\fog.hpp"
    #include "effects\particle.hpp"
    #include "effects\sound.hpp"
    #include "effects\post.hpp"
    #include "effects\ai_skill.hpp"
    #include "effects\lightning.hpp"
    #include "effects\blink.hpp"
};

// Own particles and sound files
#include "CfgCloudlets.hpp"
#include "CfgSounds.hpp"
