class CfgStorm_Effects {
    class blink {
        runOn = "client";
        onApply = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        slot = "blink";
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "blink";

        // Seconds from one blink to the next, at intensity 1 and near 0. Every pause is up to 40 % shorter or longer.
        // Never less than 3 seconds, whatever is set here
        pauseMin = 8;
        pauseMax = 60;

        // seconds a blink takes, from 0.1 to 1
        duration = 0.35;
        // how dark it gets: 0 not at all, 1 black
        darkness = 0.8;
        // strength of the blur, 0 for none
        blur = 1;
    };


    class GVAR(Sand): GVAR(base) {
        scope = 2;
        pauseMin = 6;
        pauseMax = 45;
        darkness = 0.95;
        blur = 2;
    };


    class GVAR(Snow): GVAR(base) {
        scope = 2;
        pauseMin = 12;
        pauseMax = 75;
        duration = 0.3;
        darkness = 0.7;
    };
};
