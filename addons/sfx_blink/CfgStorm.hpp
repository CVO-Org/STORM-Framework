#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    class blink {
        runOn = "client";
        onApply = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "blink";
        slot = "blink";

        class entries {
            ENTRY_NUMBER(irritation,0,100,0.1,"/s");
            ENTRY_NUMBER(darkness,0,1,0.05,"");
            ENTRY_NUMBER(blur,0,10,0.1,"");
            ENTRY_NUMBER(gogglesDust,0,100,0.1,"/s");
            ENTRY_NUMBER(windMin,0,60,0.5,"m/s");
            ENTRY_NUMBER(windMax,0,60,0.5,"m/s");
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "blink";

        // How fast the eyes get irritated while the player is exposed, in points per second at intensity 1 (scale 0..100).
        // From 70 on the player blinks until it is below 40 again, see DESIGN.md
        irritation = 2;

        // how dark a blink gets: 0 not at all, 1 black
        darkness = 0.8;
        // strength of the blur of a blink, 0 for none
        blur = 1;

        // With visible ACE goggles: points per second at intensity 1 until the next stage of dust on the lens (100 per stage).
        // 0 for none
        gogglesDust = 0;

        // Background (setting without a storm): wind in m/s at which the irritation is 0 and the full value of the preset
        windMin = 6;
        windMax = 15;
    };


    class GVAR(Sand): GVAR(base) {
        scope = 2;
        irritation = 3;
        darkness = 0.95;
        blur = 2;
        gogglesDust = 1.2;      // about one stage every 85 seconds
    };


    class GVAR(Snow): GVAR(base) {
        scope = 2;
        irritation = 1.5;
        darkness = 0.85;
    };


    // strong wind without sand or snow: storms like Gale, and the background setting on a normal day
    class GVAR(Wind): GVAR(base) {
        scope = 2;
        irritation = 0.5;
        darkness = 0.85;
    };
};
