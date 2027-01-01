#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // storms that disturb the compass, radios and electronic devices
    class interference {
        runOn = "client";
        onApply = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "interference";
        slot = "interference";

        class entries {
            ENTRY_NUMBER(compassAngle,0,180,1,"°");
            ENTRY_NUMBER(compassPauseMin,0.1,60,0.1,"s");
            ENTRY_NUMBER(compassPauseMax,0.1,60,0.1,"s");
            ENTRY_NUMBER(radioLoss,0,0.95,0.05,"");
            ENTRY_NUMBER(radioFading,0,1,0.05,"");
            ENTRY_BOOL(panels);
            ENTRY_NUMBER(vision,0,1,0.05,"");
            ENTRY_NUMBER(failurePauseMin,3,600,1,"s");
            ENTRY_NUMBER(failurePauseMax,3,600,1,"s");
            ENTRY_NUMBER(failureTimeMin,0.2,5,0.1,"s");
            ENTRY_NUMBER(failureTimeMax,0.2,5,0.1,"s");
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

        // How much weaker radios of ACRE2 and TFAR receive at intensity 1: 0 not at all, 0.95 hardly to be understood.
        // Never more than 0.95, whatever is set here: a distorted voice is better than silence
        radioLoss = 0;
        // How much of that comes and goes: 0 the signal is always that weak, 1 it is normal in between
        radioFading = 0;

        // What fails for a moment. 1: GPS, sensors and camera pictures in the panels, 0: they always work
        panels = 0;
        // Noise over night vision, thermal sights and the picture of a drone: 0 none, 1 nothing else can be seen
        vision = 0;
        // Seconds from one failure to the next, at intensity 1 and near 0. Every pause is up to 50 % shorter or longer.
        // Never less than 3 seconds, whatever is set here
        failurePauseMin = 40;
        failurePauseMax = 180;
        // Seconds a failure takes, from 0.2 to 5. The longest ones only come at intensity 1
        failureTimeMin = 0.3;
        failureTimeMax = 1;
    };

    // a compass that can still be used with some patience, radios with a weaker signal, a short failure now and then
    class GVAR(Light): GVAR(base) {
        scope = 2;
        compassAngle = 25;
        radioLoss = 0.5;
        radioFading = 0.7;
        panels = 1;
        vision = 0.7;
    };

    // a useless compass, heavily distorted radios, and devices that can't be relied on
    class GVAR(Heavy): GVAR(base) {
        scope = 2;
        compassAngle = 180;
        compassPauseMin = 0.5;
        compassPauseMax = 2;
        radioLoss = 0.95;
        radioFading = 0.4;
        panels = 1;
        vision = 1;
        failurePauseMin = 12;
        failurePauseMax = 90;
        failureTimeMin = 0.5;
        failureTimeMax = 3;
    };
};
