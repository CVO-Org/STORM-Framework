    // Particles with STORM's own textures, see CfgCloudlets_Own.hpp. Included at the end of CfgStorm_EffectPresets.
    // Sandstorm_Drift uses the clouds. The streaks aren't used by any storm yet.

    // Streaks of sand and snow, drawn out by the wind like SandBands: 4 presets with one picture each, at different heights, 3 places
    // each. About 150 live streaks each, 600 together, day and night
    class GVAR(Sand_Band_Own): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Sand_Band_Own);
        cloudletNight = QGVAR(Sand_Band_Own_Night);
        interval = 0.03;
        leadTime = 2;
        leadTimeAir = 2;
        windTime = 2;
        height = 0.25;
        sources = 3;
        holdTime = 2.5;         // long enough for a long band. After a second it is only a lump
        placeRadius = 20;
    };
    class GVAR(Sand_Band_Own_2): GVAR(Sand_Band_Own) {
        cloudlet = QGVAR(Sand_Band_Own_2);
        cloudletNight = QGVAR(Sand_Band_Own_2_Night);
        height = 0.4;
    };
    class GVAR(Sand_Band_Own_3): GVAR(Sand_Band_Own) {
        cloudlet = QGVAR(Sand_Band_Own_3);
        cloudletNight = QGVAR(Sand_Band_Own_3_Night);
        height = 0.65;
    };
    class GVAR(Sand_Band_Own_4): GVAR(Sand_Band_Own) {
        cloudlet = QGVAR(Sand_Band_Own_4);
        cloudletNight = QGVAR(Sand_Band_Own_4_Night);
        height = 1.1;
    };
    class GVAR(Snow_Band_Own): GVAR(Sand_Band_Own) {
        cloudlet = QGVAR(Snow_Band_Own);
        cloudletNight = QGVAR(Snow_Band_Own_Night);
        height = 0.25;
    };
    class GVAR(Snow_Band_Own_2): GVAR(Snow_Band_Own) {
        cloudlet = QGVAR(Snow_Band_Own_2);
        cloudletNight = QGVAR(Snow_Band_Own_2_Night);
        height = 0.4;
    };
    class GVAR(Snow_Band_Own_3): GVAR(Snow_Band_Own) {
        cloudlet = QGVAR(Snow_Band_Own_3);
        cloudletNight = QGVAR(Snow_Band_Own_3_Night);
        height = 0.65;
    };
    class GVAR(Snow_Band_Own_4): GVAR(Snow_Band_Own) {
        cloudlet = QGVAR(Snow_Band_Own_4);
        cloudletNight = QGVAR(Snow_Band_Own_4_Night);
        height = 1.1;
    };

    // soft dust clouds: 4 presets with one row each, 125 live clouds each, 500 together, day and night
    class GVAR(Dust_Cloud_Own): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Dust_Cloud_Own);
        cloudletNight = QGVAR(Dust_Cloud_Own_Night);
        interval = 0.048;
        height = 0;
    };
    class GVAR(Dust_Cloud_Own_2): GVAR(Dust_Cloud_Own) {
        cloudlet = QGVAR(Dust_Cloud_Own_2);
        cloudletNight = QGVAR(Dust_Cloud_Own_2_Night);
    };
    class GVAR(Dust_Cloud_Own_3): GVAR(Dust_Cloud_Own) {
        cloudlet = QGVAR(Dust_Cloud_Own_3);
        cloudletNight = QGVAR(Dust_Cloud_Own_3_Night);
    };
    class GVAR(Dust_Cloud_Own_4): GVAR(Dust_Cloud_Own) {
        cloudlet = QGVAR(Dust_Cloud_Own_4);
        cloudletNight = QGVAR(Dust_Cloud_Own_4_Night);
    };
