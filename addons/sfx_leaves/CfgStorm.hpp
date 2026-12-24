#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // Leaves and branches fall from trees near the players. The server picks the trees, so all players see the same tree.
    // The particles themselves are local on every client
    class leaves {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        slot = "leaves";

        class entries {
            ENTRY_NUMBER(maxTrees,0,50,1,"");
            ENTRY_NUMBER(radius,10,500,5,"m");
            ENTRY_NUMBER(distanceMin,0,100,1,"m");
            ENTRY_NUMBER(lifeMin,1,600,1,"s");
            ENTRY_NUMBER(lifeMax,1,600,1,"s");
            ENTRY_NUMBER(windMin,0,60,0.5,"m/s");
            ENTRY_NUMBER(windMax,0,60,0.5,"m/s");
            ENTRY_NUMBER(intervalMin,0.01,60,0.01,"s");
            ENTRY_NUMBER(intervalMax,0.01,60,0.01,"s");
            ENTRY_NUMBER(branchesIntervalMin,0.1,600,0.1,"s");
            ENTRY_NUMBER(branchesIntervalMax,0.1,600,0.1,"s");

            // CfgCloudlets can't change while the game runs, and a mission can't add classes there. "" drops nothing
            class leaves {
                type = "string";
                allowEmpty = 1;
                fixed = 1;
            };
            class needles: leaves {};
            class bush: leaves {};
            class branches: leaves {};
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "leaves";

        // Trees with falling leaves around a group of players at intensity 1. A lone player gets half of them,
        // a group of 4 or more all of them. 0 at intensity 0
        maxTrees = 6;
        // metres around a player in which trees are chosen, and no tree closer than distanceMin
        radius = 80;
        distanceMin = 5;
        // seconds a tree drops leaves before another one takes over. Every tree gets a random time in between
        lifeMin = 20;
        lifeMax = 60;

        // Without a storm (background setting): wind in m/s at which the intensity is 0 and 1
        windMin = 4;
        windMax = 12;

        // seconds between two leaves of a tree, at intensity 1 and near 0. A large crown drops more
        intervalMin = 0.4;
        intervalMax = 3;

        // CfgCloudlets class for each kind of plant, see CfgStorm_Trees.hpp. "" drops nothing from this kind
        leaves  = QGVAR(Leaf);
        needles = QGVAR(Needle);
        bush    = QGVAR(Leaf_Small);
        // Twigs and branches in addition to the leaves, "" for none. Seconds between two at intensity 1 and near 0
        branches = "";
        branchesIntervalMin = 4;
        branchesIntervalMax = 20;
    };

    // Autumn: a few trees drop leaves gently
    class GVAR(Breeze): GVAR(base) {
        scope = 2;
    };

    // Storm: many trees, leaves and twigs, branches ripped off
    class GVAR(Storm): GVAR(base) {
        scope = 2;
        maxTrees = 12;
        radius = 120;
        lifeMin = 10;
        lifeMax = 40;
        windMin = 8;
        windMax = 20;
        intervalMin = 0.1;
        intervalMax = 1.5;
        branches = QGVAR(Branch);
    };
};
