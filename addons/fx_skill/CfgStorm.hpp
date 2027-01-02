#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    class ai_skill {
        runOn = "all";      // every machine for the AI that is local to it
        onApply = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "ai_skill";
        slot = "ai_skill";

        // factors for the skill of a unit, 1 changes nothing
        class entries {
            ENTRY_NUMBER(general,0,1,0.01,"");
            ENTRY_NUMBER(courage,0,1,0.01,"");
            ENTRY_NUMBER(aimingAccuracy,0,1,0.01,"");
            ENTRY_NUMBER(aimingShake,0,1,0.01,"");
            ENTRY_NUMBER(aimingSpeed,0,1,0.01,"");
            ENTRY_NUMBER(commanding,0,1,0.01,"");
            ENTRY_NUMBER(spotDistance,0,1,0.01,"");
            ENTRY_NUMBER(spotTime,0,1,0.01,"");
            ENTRY_NUMBER(reloadSpeed,0,1,0.01,"");
        };
    };
};

class CfgStorm_EffectPresets {
    // Factors for the original skill of a unit at intensity 1. 1 changes nothing, 0.4 leaves 40 %
    class GVAR(base) {
        scope = 0;
        effect = "ai_skill";

        general = 1;
        courage = 1;
        aimingAccuracy = 1;
        aimingShake = 1;
        aimingSpeed = 1;
        commanding = 1;
        spotDistance = 1;
        spotTime = 1;
        reloadSpeed = 1;
    };

    class GVAR(reducedVisibility): GVAR(base) {
        scope = 2;

        general = 0.4;
        courage = 0.3;
        aimingAccuracy = 0.15;
        aimingShake = 0.5;
        aimingSpeed = 0.4;
        commanding = 0.4;
        spotDistance = 0.1;
        spotTime = 0.1;
        reloadSpeed = 0.5;
    };
};
