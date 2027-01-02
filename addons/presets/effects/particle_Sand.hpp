    // Moving sand, made for the modifier Drift of Sandstorm. Included in CfgStorm_EffectPresets. It has the own
    // clouds of particle_Own.hpp instead of SandHaze and SandLow now; these two stay for missions. The denser clouds that fly with the wind
    // are the plumes of fx_blowing
    // Live particles of all of them at full intensity: about 1,900 by day, 2,100 at night

    // even haze around the player: 500, at night 1,250
    class GVAR(SandHaze): EGVAR(core_particle,base) {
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

    // wider veils between them: 600
    class GVAR(SandLow): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(SandLow);
        cloudletNight = QGVAR(SandLow_Night);
        interval = 0.004;
        intervalNight = 0.02;
        leadTime = 2;
        leadTimeAir = 2;
        windTime = 1.5;
        height = 0.6;
        sources = 2;
        holdTime = 0.2;
        placeRadius = 24;
    };

    // single grains close to the eyes: 750
    class GVAR(SandGrains): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(SandGrains);
        cloudletInside = QGVAR(SandGrains_Inside);
        interval = 0.002;
        leadTime = 0.8;
        leadTimeAir = 0.8;
        windTime = 0.7;
        height = 1.5;
    };

    // --- Snow of GroundBlizzard: about 500 live particles by day, 1,000 at night. The streamers and plumes of fx_blowing come on top
    class GVAR(SnowHaze): GVAR(SandHaze) {
        cloudlet = QGVAR(SnowHaze);
        cloudletNight = QGVAR(SnowHaze_Night);
        intervalNight = 0.005;
    };
    // The upper layer of the haze, for the snowstorms: 150, at night 300. Not for GroundBlizzard, where the air above is clear
    class GVAR(SnowHaze_High): GVAR(SnowHaze) {
        cloudlet = QGVAR(SnowHaze_High);
        cloudletNight = QGVAR(SnowHaze_High_Night);
        interval = 0.047;
        intervalNight = 0.023;
    };
    // Frozen mist close to the ground, for IceFog: 470 live particles
    class GVAR(FrostMist): GVAR(SnowHaze) {
        cloudlet = QGVAR(FrostMist);
        cloudletNight = QGVAR(FrostMist_Night);
        interval = 0.03;
        intervalNight = 0.012;
        windTime = 0;
        altitudeMax = 40;
    };
