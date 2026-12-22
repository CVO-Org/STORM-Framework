#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // storms that disturb devices. Only the compass so far, see #137
    class interference {
        runOn = "client";
        onApply = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        slot = "interference";

        class entries {
            ENTRY_NUMBER(compassAngle,0,180,1,"°");
            ENTRY_NUMBER(compassPauseMin,0.1,60,0.1,"s");
            ENTRY_NUMBER(compassPauseMax,0.1,60,0.1,"s");
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "interference";

        // How far the needle of the compass swings to both sides at intensity 1, in degrees. 180 is every direction, 0 leaves it alone
        compassAngle = 0;
        // seconds until the needle swings to another direction, at least and at most
        compassPauseMin = 2;
        compassPauseMax = 6;
    };

    // a compass that can still be used with some patience
    class GVAR(Light): GVAR(base) {
        scope = 2;
        compassAngle = 25;
    };

    // a useless compass
    class GVAR(Heavy): GVAR(base) {
        scope = 2;
        compassAngle = 180;
        compassPauseMin = 0.5;
        compassPauseMax = 2;
    };
};
