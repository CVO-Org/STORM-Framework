#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // The server changes it for everyone, every frame in storm_fx_wind_fnc_windLoop. So there is no onUpdate
    class wind {
        runOn = "server";
        onApply  = QFUNC(apply);
        onRemove = QFUNC(remove);
        property = "wind";
        defaultPreset = QGVAR(Default);
        slot = "wind";

        class entries {
            ENTRY_NUMBER_EMPTY(speed,0,60,0.5,"m/s");
            ENTRY_NUMBER_EMPTY(gusts,0,1,0.01,"");
            ENTRY_NUMBER_EMPTY(gustPause,1,120,1,"s");
        };
    };
};

class CfgStorm_EffectPresets {
    class EGVAR(core_sound,base);

    // All values are those at intensity 1. With less they are between the wind from before the storm and the preset. "" leaves a value as it
    // is. A storm only changes what it needs:
    // wind_speed = 15;
    // wind_gusts = 1;
    class GVAR(Default) {
        scope = 2;
        effect = "wind";

        speed = "";         // m/s, the direction stays. 10 is a fresh breeze, 20 a gale, 32 a hurricane
        gusts = "";         // 0..1. With a speed and the setting "Advanced", the storm makes its own gusts: at 1 up to 40 % on top of the wind. Otherwise the engine's gusts
        gustPause = "";     // average seconds between two of the storm's own gusts. "" is 12
    };


    #include "CfgStorm_Sounds.hpp"
};
