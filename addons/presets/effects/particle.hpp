    // Particles. Included in CfgStorm_EffectPresets. What a single one looks like is in CfgCloudlets.hpp

    class GVAR(Dust_35): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(Dust_35);
        interval = 0.0114;      // the upper layer is Dust_High
        leadTime = 4;
        leadTimeAir = 6;
        windTime = 4;           // they fly with the wind for 12 seconds
    };
    class GVAR(Dust_50): GVAR(Dust_35) {
        cloudlet = QGVAR(Dust_50);
    };
    class GVAR(Dust_100): GVAR(Dust_35) {
        cloudlet = QGVAR(Dust_100);
    };
    // the upper layer of the dust, for a storm with one of the three above
    class GVAR(Dust_High): GVAR(Dust_35) {
        cloudlet = QGVAR(Dust_High);
        interval = 0.06;
    };


    class GVAR(SnowBurst_35): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(SnowBurst_35);
        interval = 0.008;
        leadTime = 4;
        leadTimeAir = 6;
        windTime = 4;
    };
    class GVAR(SnowBurst_50): GVAR(SnowBurst_35) {
        cloudlet = QGVAR(SnowBurst_50);
    };
    class GVAR(SnowBurst_75): GVAR(SnowBurst_35) {
        cloudlet = QGVAR(SnowBurst_75);
    };


    class GVAR(Branches): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(Branches);
        cloudletInside = QGVAR(Branches_Inside);
        interval = 0.05;
        altitudeMax = 60;
    };
    // half of them, for the sandstorms: there are few trees in the sand
    class GVAR(Branches_Light): GVAR(Branches) {
        interval = 0.1;
    };


    class GVAR(Snow): EGVAR(core_particle,base) {
        scope = 2;
        cloudlet = QGVAR(Snow);
        cloudletInside = QGVAR(Snow_Inside);
        interval = 0.001;
        leadTime = 2;
        leadTimeAir = 3;
        windTime = 1.5;
        height = 11;
    };
    class GVAR(Snow_25): GVAR(Snow) {
        cloudlet = QGVAR(Snow_25);
    };
