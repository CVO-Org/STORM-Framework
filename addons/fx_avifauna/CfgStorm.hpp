#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // A storm drives the birds away. Every storm does, unless it says otherwise: avifauna = ""; leaves the birds alone, and
    // avifauna_coef makes the storm count less for them. The flocks themselves come from the setting "Birds", not from the storm
    class avifauna {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "avifauna";
        slot = "avifauna";
        defaultPreset = QGVAR(Scare);
        inEveryStorm = 1;

        class entries {
            ENTRY_NUMBER(quietFrom,0,1,0.01,"");
            ENTRY_NUMBER(quietRate,0,1,0.05,"");
            ENTRY_NUMBER(retreatMin,0,1,0.01,"");
            ENTRY_NUMBER(retreatMax,0,1,0.01,"");
            ENTRY_NUMBER(leaveMin,0,1,0.01,"");
            ENTRY_NUMBER(leaveMax,0,1,0.01,"");
            ENTRY_NUMBER(returnShare,0.1,1,0.05,"");
        };
    };
};

class CfgStorm_EffectPresets {
    // All values are intensities of the storm for the birds: its intensity times avifauna_coef
    class GVAR(base) {
        scope = 0;
        effect = "avifauna";

        // From here on the flocks call less, down to quietRate of their calls at retreatMax
        quietFrom = 0.1;
        quietRate = 0.25;
        // Every flock has its own limit between Min and Max, from its seed. Above the first one it flies to its retreat,
        // above the second one it leaves the area. So a storm that builds up empties the trees one by one
        retreatMin = 0.35;
        retreatMax = 0.7;
        leaveMin = 0.7;
        leaveMax = 0.9;
        // A flock comes back when the storm is below this share of its limit, so it doesn't fly back and forth at the limit
        returnShare = 0.8;
    };

    // What every storm does that doesn't say otherwise
    class GVAR(Scare): GVAR(base) {
        scope = 2;
    };

    // A premonition: the birds feel what comes and leave the area at the very beginning of the storm, when nothing of it
    // shows yet, one flock after the other while the storm is between 1 and 6 % of its way. With a build-up of 10 minutes to
    // full intensity that is between its 6th and its 36th second. A storm that builds up within seconds sends them all off
    // at once. They come back when the storm is over. For a warning of several minutes before a storm there is the module
    // "Ominous flight of birds"
    class GVAR(Premonition): GVAR(base) {
        scope = 2;
        quietFrom = 0;
        retreatMin = 0.06;
        retreatMax = 0.06;
        leaveMin = 0.01;
        leaveMax = 0.06;
    };
};
