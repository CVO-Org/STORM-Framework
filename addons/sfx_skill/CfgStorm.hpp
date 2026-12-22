class CfgStorm_Effects {
    class ai_skill {
        runOn = "all";      // every machine for the AI that is local to it
        onApply = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        slot = "ai_skill";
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
