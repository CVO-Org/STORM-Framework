    // Moving sand of Sandstorm_Drift. Included at the end of CfgStorm_EffectPresets.
    // Live particles of all of them at full intensity: about 3,700 by day, 4,100 at night

    // even haze around the player: 500, at night 1,250
    class GVAR(SandHaze): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(SandHaze);
        cloudletNight = QGVAR(SandHaze_Night);
        interval = 0.012;
        intervalNight = 0.004;
        leadTime = 3;
        leadTimeAir = 3;
        windTime = 2.5;
        height = 0;
    };

    // bands that the wind draws over the ground: 1,300
    class GVAR(SandBands): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(SandBands);
        cloudletNight = QGVAR(SandBands_Night);
        interval = 0.0017;
        leadTime = 2;
        leadTimeAir = 2;
        windTime = 1;
        height = 0.7;
        sources = 8;
        holdTime = 0.75;
        placeRadius = 20;
    };

    // wider veils between them: 600
    class GVAR(SandLow): GVAR(SandBands) {
        cloudlet = QGVAR(SandLow);
        cloudletNight = QGVAR(SandPuffs_Night);
        interval = 0.004;
        intervalNight = 0.02;
        windTime = 1.5;
        height = 0.6;
        sources = 2;
        holdTime = 0.2;
        placeRadius = 24;
    };

    // denser places that fly with the wind: 100 each
    class GVAR(SandPuffs): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(SandPuffs);
        cloudletNight = QGVAR(SandPuffs_Night);
        interval = 0.05;
        intervalNight = 0.035;
        leadTime = 3;
        leadTimeAir = 3;
        windTime = 2.5;
        height = 1.5;
        holdTime = 1.5;
        followWind = 0.7;
        placeRadius = 28;
        placeHeight = 1;
    };

    class GVAR(SandPuffs_Dark): GVAR(SandPuffs) {
        cloudlet = QGVAR(SandPuffs_Dark);
    };

    // the same above the horizon: 280
    class GVAR(SandPuffs_High): GVAR(SandPuffs) {
        cloudlet = QGVAR(SandPuffs_High);
        interval = 0.025;
        intervalNight = 0.018;
        height = 4;
        sources = 2;
        placeRadius = 35;
        placeHeight = 7;
    };

    // single grains close to the eyes: 750
    class GVAR(SandGrains): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(SandGrains);
        interval = 0.002;
        leadTime = 0.8;
        leadTimeAir = 0.8;
        windTime = 0.7;
        height = 1.5;
    };
