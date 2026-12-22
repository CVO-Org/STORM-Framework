    // Particles with STORM's own textures, see CfgCloudlets_Own.hpp. Included at the end of CfgStorm_EffectPresets.
    // Not used by any storm yet.

    // sand bands: 4 sources with one picture each, 125 live bands each, 500 together
    class GVAR(Sand_Band_Own): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Sand_Band_Own);
        interval = 0.016;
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
