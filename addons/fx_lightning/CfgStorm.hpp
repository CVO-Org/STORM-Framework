#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // lightning strikes near the players. The server decides time and place, so everyone sees the same strike.
    // No slot: a storm can have frequent harmless strikes and a few lethal ones
    class lightning {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "lightning";
        stackable = 1;

        class entries {
            ENTRY_NUMBER(intervalMin,1,3600,1,"s");
            ENTRY_NUMBER(intervalMax,1,3600,1,"s");
            // up to 10 km: nothing is shown or played further away
            ENTRY_NUMBER(distanceMin,0,10000,10,"m");
            ENTRY_NUMBER(distanceMax,0,10000,10,"m");
            // -1: as at the highest intensity
            ENTRY_NUMBER(distanceMinStart,-1,10000,1,"m");
            ENTRY_NUMBER(distanceMaxStart,-1,10000,1,"m");
            // 0 all around, 1 with the wind, 2 from direction
            ENTRY_NUMBER(directionMode,0,2,1,"");
            ENTRY_NUMBER(direction,0,360,1,"°");
            ENTRY_NUMBER(spread,0,360,1,"°");
            ENTRY_NUMBER(spreadStart,-1,360,1,"°");
            ENTRY_NUMBER(attraction,0,500,5,"m");
            ENTRY_NUMBER(damage,0,10,0.1,"");
            ENTRY_NUMBER(damageVehicle,0,10,0.05,"");
            ENTRY_NUMBER(damageRadius,0,200,1,"m");
            ENTRY_NUMBER(fire,0,600,5,"s");
            ENTRY_NUMBER(mark,0,3600,10,"s");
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

        // metres from a player at full intensity. No strike is closer to any player than distanceMin
        distanceMin = 50;
        distanceMax = 600;
        // The same near intensity 0, so the storm comes closer as it grows. In between they move with the intensity,
        // compared with the target of its last rise. -1: as at full intensity, the strikes don't move
        distanceMinStart = -1;
        distanceMaxStart = -1;

        // Where the strikes are: 0 all around, 1 with the wind, 2 from the direction below.
        // With 1 and 2 the storm comes from that side, passes over the players at its highest intensity and moves on
        // to the other side. If it ends before that, it moves back where it came from
        directionMode = 0;
        // degrees the storm comes from with directionMode 2: 0 north, 90 east
        direction = 0;
        // degrees of the area the strikes come from, at full intensity and near 0. -1: as at full intensity
        spread = 360;
        spreadStart = -1;

        // The tallest object within this many metres draws the strike: a mast, a building or a tree. 0 for none
        attraction = 50;

        // Damage right at the strike, going down to 0 at damageRadius metres. 1 or more kills a unit or destroys a vehicle.
        // With 0 for both, a strike harms nothing at all
        damage = 0;
        damageVehicle = 0;
        damageRadius = 10;

        // Seconds a strike burns: flames in the grass, embers in the crown of a tree. Less in the rain, 0 for none. Harms nothing
        fire = 180;
        // seconds that a burnt spot stays on the ground, 0 for none
        mark = 600;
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
