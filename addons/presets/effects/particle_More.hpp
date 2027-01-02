    // Particles of the storms in CfgStorm_More.hpp. Included in CfgStorm_EffectPresets.

    // volcanic ash: 6,000 live particles
    class GVAR(Ash): GVAR(Snow) {
        cloudlet = QGVAR(Ash);
        cloudletInside = QGVAR(Ash_Inside);
    };
    // fine fallout: 2,000
    class GVAR(Ash_Light): GVAR(Ash) {
        interval = 0.003;
    };

    // smoke of a large fire: 1,500 each
    class GVAR(Smoke_50): GVAR(Dust_35) {
        cloudlet = QGVAR(Smoke_50);
    };
    class GVAR(Smoke_100): GVAR(Dust_35) {
        cloudlet = QGVAR(Smoke_100);
    };
    // the upper layer, for a storm with both of them
    class GVAR(Smoke_High): GVAR(Dust_35) {
        cloudlet = QGVAR(Smoke_High);
        interval = 0.02;
    };

    // glowing embers in the wind: 1,000
    class GVAR(Embers): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(Embers);
        cloudletInside = QGVAR(Embers_Inside);
        interval = 0.008;
        leadTime = 3;
        leadTimeAir = 5;
    };

    // larger, more of them and closer to the player, for a storm that is all about fire: 1,200
    class GVAR(Ash_Glowing): GVAR(Embers) {
        cloudlet = QGVAR(Ash_Glowing);
        cloudletNight = QGVAR(Ash_Glowing_Night);
        cloudletInside = QGVAR(Ash_Glowing_Inside);
        interval = 0.005;
    };

    // sparks of a fire that glow in the dark, on top of the ash: 350
    class GVAR(Sparks): GVAR(Embers) {
        cloudlet = QGVAR(Sparks);
        cloudletInside = QGVAR(Sparks_Inside);
        interval = 0.01;
    };
    // softer sparks, to mix with them: 700
    class GVAR(Sparks_Soft): GVAR(Sparks) {
        cloudlet = QGVAR(Sparks_Soft);
        cloudletInside = QGVAR(Sparks_Soft_Inside);
        interval = 0.005;
    };

    // hailstones that bounce on the ground: 3,000
    class GVAR(Hail): GVAR(Snow) {
        cloudlet = QGVAR(Hail);
        cloudletInside = QGVAR(Hail_Inside);
        interval = 0.001;
        leadTime = 1;
        leadTimeAir = 2;
        windTime = 0.5;
    };
    // The stronger the hail, the larger the stones: these come on top above half intensity. 1,300
    class GVAR(Hail_Large): GVAR(Hail) {
        cloudlet = QGVAR(Hail_Large);
        cloudletInside = QGVAR(Hail_Large_Inside);
        interval = 0.003;
        intensityStart = 0.5;
    };

    // rain that splashes on the ground: 220
    class GVAR(RainSplash): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(RainSplash);
        cloudletInside = QGVAR(RainSplash_Inside);
        interval = 0.001;
        leadTime = 0.5;
        leadTimeAir = 0.5;
        windTime = 0;
        height = 0;
        needsRain = 1;
        altitudeMax = 15;
    };

    // glittering ice in very cold air: 1,250
    class GVAR(IceCrystals): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(IceCrystals);
        cloudletInside = QGVAR(IceCrystals_Inside);
        interval = 0.004;
        leadTime = 1;
        leadTimeAir = 1;
        windTime = 0;
        height = 1;
    };

    // hot air above the ground: 320
    class GVAR(HeatShimmer): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(HeatShimmer);
        interval = 0.025;
        leadTime = 2;
        leadTimeAir = 2;
        windTime = 0;
        height = 0;
        altitudeMax = 20;
    };

    // leaves, dry leaves and twigs of Gale: 700, 350 and 60
    class GVAR(Leaves): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(Leaves);
        cloudletInside = QGVAR(Leaves_Inside);
        interval = 0.01;
        leadTime = 2;
        leadTimeAir = 2;
        windTime = 2;
        height = 0;
        altitudeMax = 30;
    };
    class GVAR(Leaves_Dry): GVAR(Leaves) {
        cloudlet = QGVAR(Leaves_Dry);
        cloudletInside = QGVAR(Leaves_Dry_Inside);
        interval = 0.02;
    };
    class GVAR(Twigs): GVAR(Leaves) {
        cloudlet = QGVAR(Twigs);
        cloudletInside = QGVAR(Twigs_Inside);
        interval = 0.12;
    };
