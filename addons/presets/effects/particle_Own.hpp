    // Particles with STORM's own textures, see CfgCloudlets_Own.hpp. Included in CfgStorm_EffectPresets.
    // The modifier Drift of Sandstorm uses the clouds.

    // soft dust clouds: 4 presets with one row each, 100 live clouds each, day and night. With the upper layer
    // 500 together
    class GVAR(Dust_Cloud_Own): EGVAR(core_particle,base) {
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
