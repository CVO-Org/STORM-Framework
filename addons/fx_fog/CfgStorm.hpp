#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // The server changes it for everyone
    class fog {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "fog";
        defaultPreset = QGVAR(Default);
        slot = "fog";

        class entries {
            ENTRY_NUMBER_LOG(viewDistance,0.5,5000,0.5,"m");
            ENTRY_NUMBER(halfHeight,0,500,1,"m");
            ENTRY_NUMBER_EMPTY(altitude,-500,5000,10,"m");
        };
    };
};

class CfgStorm_EffectPresets {
    // Fog, by how far one can see. STORM calculates the values of the game from it, for every terrain. A storm only changes the distance:
    // fog_viewDistance = 30;
    class GVAR(Default) {
        scope = 2;
        effect = "fog";

        // Metres that one can see at intensity 1, on the ground where most players are. At this distance an outline can just be guessed.
        // With less intensity it is further: with 13 m, half of it is about 90 m
        viewDistance = 1000;
        // Only for a fog that is made by hand for one terrain, no storm of the mod uses it. Metres further up where the fog is only half as
        // dense. 0: the same at every altitude. 44: mountains and aircraft are above it. 18: it lies on the ground. A sight of less than about
        // 16 m is only possible with a fog that gets thinner, so 0 becomes 88 then
        halfHeight = 0;
        // Optional, metres above sea level: the view distance counts there and not where the players are, for fog in a valley
        altitude = "";
    };
};
