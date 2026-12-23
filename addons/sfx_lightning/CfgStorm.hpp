#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // lightning strikes near the players. The server decides time and place, so everyone sees the same strike.
    // No slot: a storm can have frequent harmless strikes and a few lethal ones
    class lightning {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);

        class entries {
            ENTRY_NUMBER(intervalMin,1,3600,1,"s");
            ENTRY_NUMBER(intervalMax,1,3600,1,"s");
            ENTRY_NUMBER(distanceMin,0,5000,10,"m");
            ENTRY_NUMBER(distanceMax,0,5000,10,"m");
            ENTRY_NUMBER(attraction,0,500,5,"m");
            ENTRY_NUMBER(damage,0,10,0.1,"");
            ENTRY_NUMBER(damageVehicle,0,10,0.05,"");
            ENTRY_NUMBER(damageRadius,0,200,1,"m");
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "lightning";

        // average seconds between two strikes at intensity 1 and near 0, for every group of players. At least 1.
        // The number of strikes is proportional to the intensity in between
        intervalMin = 20;
        intervalMax = 180;

        // metres from a player. No strike is closer to any player than distanceMin
        distanceMin = 50;
        distanceMax = 600;

        // The tallest object within this many metres draws the strike: a mast, a building or a tree. 0 for none
        attraction = 50;

        // Damage right at the strike, going down to 0 at damageRadius metres. 1 or more kills a unit or destroys a vehicle.
        // With 0 for both, a strike harms nothing at all
        damage = 0;
        damageVehicle = 0;
        damageRadius = 10;
    };

    class GVAR(NonLethal): GVAR(base) {
        scope = 2;
    };

    class GVAR(Lethal): GVAR(base) {
        scope = 2;
        distanceMin = 0;
        distanceMax = 400;
        damage = 2;                 // deadly within 5 m
        damageVehicle = 0.6;        // breaks parts, but never destroys a vehicle that was intact
    };

    #include "CfgStorm_More.hpp"
};
