    // Particles with STORM's own textures, see CfgCloudlets_Own.hpp. Included at the end of CfgStorm_EffectPresets.
    // Sandstorm_Drift uses the clouds. The streaks aren't used by any storm yet.

    // sand streaks, drawn out by the wind like SandBands: 4 presets with one picture each, 2 places each.
    // About 180 live streaks each, 730 together, day and night
    class GVAR(Sand_Band_Own): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Sand_Band_Own);
        cloudletNight = QGVAR(Sand_Band_Own_Night);
        interval = 0.012;
        leadTime = 2;
        leadTimeAir = 2;
        windTime = 1;
        height = 0.7;
        sources = 2;
        holdTime = 0.75;
        placeRadius = 20;
    };
    class GVAR(Sand_Band_Own_2): GVAR(Sand_Band_Own) {
        cloudlet = QGVAR(Sand_Band_Own_2);
        cloudletNight = QGVAR(Sand_Band_Own_2_Night);
    };
    class GVAR(Sand_Band_Own_3): GVAR(Sand_Band_Own) {
        cloudlet = QGVAR(Sand_Band_Own_3);
        cloudletNight = QGVAR(Sand_Band_Own_3_Night);
    };
    class GVAR(Sand_Band_Own_4): GVAR(Sand_Band_Own) {
        cloudlet = QGVAR(Sand_Band_Own_4);
        cloudletNight = QGVAR(Sand_Band_Own_4_Night);
    };

    // soft dust clouds: 4 presets with one row each, 100 live clouds each, day and night. With the upper layer
    // 500 together
    class GVAR(Dust_Cloud_Own): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Dust_Cloud_Own);
        cloudletNight = QGVAR(Dust_Cloud_Own_Night);
        interval = 0.06;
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
    // the upper layer: 100
    class GVAR(Dust_Cloud_Own_High): GVAR(Dust_Cloud_Own) {
        cloudlet = QGVAR(Dust_Cloud_Own_High);
        cloudletNight = QGVAR(Dust_Cloud_Own_High_Night);
        interval = 0.07;
    };
