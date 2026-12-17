    // Lightning of the storms in addons\presets\CfgStorm_More.hpp. Included at the end of CfgStorm_EffectPresets.

    class GVAR(NonLethal_Frequent): GVAR(NonLethal) {
        intervalMin = 6;
        intervalMax = 60;
    };

    class GVAR(Lethal_Rare): GVAR(Lethal) {
        intervalMin = 120;
        intervalMax = 900;
    };
