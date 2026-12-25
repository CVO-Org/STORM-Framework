    // Particles of the storms in addons\presets\CfgStorm_More.hpp. Included at the end of CfgStorm_EffectPresets.

    // volcanic ash: 6,000 live particles
    class GVAR(Ash): GVAR(Snow) {
        cloudlet = QGVAR(Ash);
    };
    // fine fallout: 2,000
    class GVAR(Ash_Light): GVAR(Ash) {
        interval = 0.003;
    };

    // smoke of a large fire: 3,000 each
    class GVAR(Smoke_50): GVAR(Dust_35) {
        cloudlet = QGVAR(Smoke_50);
    };
    class GVAR(Smoke_100): GVAR(Dust_35) {
        cloudlet = QGVAR(Smoke_100);
    };

    // glowing embers in the wind: 1,000
    class GVAR(Embers): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Embers);
        interval = 0.008;
        leadTime = 3;
        leadTimeAir = 5;
    };

    // hailstones that bounce on the ground: 6,000
    class GVAR(Hail): GVAR(Snow) {
        cloudlet = QGVAR(Hail);
        interval = 0.0005;
        leadTime = 1;
        leadTimeAir = 2;
        windTime = 0.5;
    };

    // hot air above the ground: 160
    class GVAR(HeatShimmer): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(HeatShimmer);
        interval = 0.05;
        leadTime = 2;
        leadTimeAir = 2;
        windTime = 0;
        height = 0;
    };

    // leaves, dry leaves and twigs of Gale: 700, 350 and 60
    class GVAR(Leaves): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Leaves);
        interval = 0.01;
        leadTime = 2;
        leadTimeAir = 2;
        windTime = 2;
        height = 0;
    };
    class GVAR(Leaves_Dry): GVAR(Leaves) {
        cloudlet = QGVAR(Leaves_Dry);
        interval = 0.02;
    };
    class GVAR(Twigs): GVAR(Leaves) {
        cloudlet = QGVAR(Twigs);
        interval = 0.12;
    };
