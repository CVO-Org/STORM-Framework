#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // Leaves fall from trees near the players. The server picks the trees, so all players see the same tree.
    // The particles themselves are local on every client
    class leafabscission {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "leafabscission";
        slot = "leafabscission";

        class entries {
            ENTRY_NUMBER(maxTrees,0,50,1,"");
            ENTRY_NUMBER(radiusMin,10,500,5,"m");
            ENTRY_NUMBER(radiusMax,10,500,5,"m");
            ENTRY_NUMBER(distanceMin,0,100,1,"m");
            ENTRY_NUMBER(lifeMin,1,600,1,"s");
            ENTRY_NUMBER(lifeMax,1,600,1,"s");
            ENTRY_NUMBER(intervalMin,0.01,60,0.01,"s");
            ENTRY_NUMBER(intervalMax,0.01,60,0.01,"s");
            ENTRY_SIGNAL;

            // CfgCloudlets can't change while the game runs, and a mission can't add classes there. "" drops nothing
            class leaves {
                type = "string";
                allowEmpty = 1;
                fixed = 1;
            };
            class needles: leaves {};
            class bush: leaves {};
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "leafabscission";

        // Trees with falling leaves around a group of players at intensity 1. A lone player gets half of them,
        // a group of 4 or more all of them. 0 at intensity 0
        maxTrees = 12;
        // metres around a player in which trees are chosen, near intensity 0 and at 1, and no tree closer than distanceMin
        radiusMin = 80;
        radiusMax = 120;
        distanceMin = 5;
        // seconds a tree drops leaves before another one takes over. Every tree gets a random time in between
        lifeMin = 15;
        lifeMax = 50;

        // seconds between two leaves of a tree, at intensity 1 and near 0. A large crown drops more
        intervalMin = 0.4;
        intervalMax = 6;

        // value of the world that the leaves follow, and where the intensity is 0 and 1. "": only the storm counts
        signal = "";
        signalMin = 4;
        signalMax = 15;

        // CfgCloudlets class for each kind of plant, see CfgStorm_Trees.hpp. "" drops nothing from this kind
        leaves  = QGVAR(Leaf);
        needles = QGVAR(Needle);
        bush    = QGVAR(Leaf_Small);
    };

    // From a few leaves in a breeze to many in a storm
    class GVAR(Wind): GVAR(base) {
        scope = 2;
        signal = "wind";
    };
};
