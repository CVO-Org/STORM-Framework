    // Particles with STORM's own textures, see CfgCloudlets_Own.hpp. Included at the end of CfgStorm_EffectPresets.
    // Not used by any storm yet.

    // sand bands: 4 sources with one picture each, 25 live bands each, 100 together. 500 made one layer over the ground
    class GVAR(Sand_Band_Own): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Sand_Band_Own);
        interval = 0.08;
        leadTime = 2;
        leadTimeAir = 3;
        windTime = 1;
        height = 0;
    };
    class GVAR(Sand_Band_Own_2): GVAR(Sand_Band_Own) {
        cloudlet = QGVAR(Sand_Band_Own_2);
    };
    class GVAR(Sand_Band_Own_3): GVAR(Sand_Band_Own) {
        cloudlet = QGVAR(Sand_Band_Own_3);
    };
    class GVAR(Sand_Band_Own_4): GVAR(Sand_Band_Own) {
        cloudlet = QGVAR(Sand_Band_Own_4);
    };

    // soft dust clouds: 4 sources with one row each, 125 live clouds each, 500 together
    class GVAR(Dust_Cloud_Own): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Dust_Cloud_Own);
        interval = 0.048;
        height = 0;
    };
    class GVAR(Dust_Cloud_Own_2): GVAR(Dust_Cloud_Own) {
        cloudlet = QGVAR(Dust_Cloud_Own_2);
    };
    class GVAR(Dust_Cloud_Own_3): GVAR(Dust_Cloud_Own) {
        cloudlet = QGVAR(Dust_Cloud_Own_3);
    };
    class GVAR(Dust_Cloud_Own_4): GVAR(Dust_Cloud_Own) {
        cloudlet = QGVAR(Dust_Cloud_Own_4);
    };
