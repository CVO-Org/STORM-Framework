    // Particles with STORM's own textures, see CfgCloudlets_Own.hpp. Included at the end of CfgStorm_EffectPresets.
    // The modifier Drift of Sandstorm uses the clouds.

    // Streaks of sand and snow that short gusts blow over the ground: about 100 live ones at full intensity
    class GVAR(SandBands): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(SandBands);
        cloudletNight = QGVAR(SandBands_Night);
        interval = 0.019;       // so many that these thin streaks lie over each other
        leadTime = 2;
        leadTimeAir = 2;
        windTime = 2;
        height = 0.1;
        sources = 12;
        holdTime = 2.5;         // long enough for a long band. After a second it is only a lump
        pauseTime = 4;
        placeRadius = 20;
        placeHeight = 0.06;
    };
    class GVAR(SnowBands): GVAR(SandBands) {
        cloudlet = QGVAR(SnowBands);
        cloudletNight = QGVAR(SnowBands_Night);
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
