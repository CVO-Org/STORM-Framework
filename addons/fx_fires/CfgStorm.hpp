#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // Fires burn around the players for a while and others start elsewhere. The server picks the places, so all players see the same fires.
    // Flames, smoke and light are local on every client, and none of them can harm anything
    class fires {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "fires";
        slot = "fires";

        class entries {
            ENTRY_NUMBER(maxFires,0,30,1,"");
            ENTRY_NUMBER(largeShare,0,1,0.05,"");
            ENTRY_NUMBER(plantShare,0,1,0.05,"");
            ENTRY_NUMBER(radius,50,800,10,"m");
            ENTRY_NUMBER(distanceMin,10,400,5,"m");
            ENTRY_NUMBER(lifeMin,10,1800,10,"s");
            ENTRY_NUMBER(lifeMax,10,1800,10,"s");
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "fires";

        // Fires around a group of players at intensity 1, 0 at intensity 0, the share of those in trees and bushes, and the share of large ones
        // among those on the ground. The others burn flat in the grass
        maxFires = 10;
        plantShare = 0.35;
        largeShare = 0.5;
        // metres around a player in which fires start, and none closer than distanceMin
        radius = 300;
        distanceMin = 50;
        // seconds a fire burns. Every fire gets a random time in between
        lifeMin = 60;
        lifeMax = 300;
    };

    // A burning landscape
    class GVAR(Firestorm): GVAR(base) {
        scope = 2;
    };

    // Smoke with a few flat fires and burning trees and bushes in it, close enough to be seen
    class GVAR(Wildfire): GVAR(base) {
        scope = 2;
        maxFires = 6;
        plantShare = 0.5;
        largeShare = 0;
        radius = 120;
        distanceMin = 20;
    };
};
