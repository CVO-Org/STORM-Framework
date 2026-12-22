    // Lightning of the storms in addons\presets\CfgStorm_More.hpp. Included at the end of CfgStorm_EffectPresets.

    class GVAR(NonLethal_Frequent): GVAR(NonLethal) {
        intervalMin = 6;
        intervalMax = 60;
    };

    // A storm that comes with the wind: flashes on the horizon upwind, closer and from more sides as it grows, all around
    // at its highest intensity, then it moves on downwind. Harmless
    class GVAR(Approaching): GVAR(NonLethal) {
        intervalMax = 45;
        distanceMinStart = 3000;
        distanceMaxStart = 8000;
        directionMode = 1;
        spread = 360;
        spreadStart = 60;
    };

    // strikes on the horizon: first the flash, the rumble many seconds later
    class GVAR(Distant): GVAR(NonLethal) {
        intervalMin = 10;
        intervalMax = 90;
        distanceMin = 1500;
        distanceMax = 8000;
        attraction = 0;
    };

    // comes with the front of Approaching, so it can only hit somebody when the storm is above the players
    class GVAR(Lethal_Rare): GVAR(Lethal) {
        intervalMin = 120;
        intervalMax = 900;
        distanceMinStart = 3000;
        distanceMaxStart = 8000;
        directionMode = 1;
        spreadStart = 60;
    };
