#include "script_component.hpp"

class CfgPatches {
    class ADDON {

        // Meta information for editor
        name = ADDON_NAME;
        author = ECSTRING(main,author);
        authors[] = {"OverlordZorn"};

        url = ECSTRING(main,url);

        VERSION_CONFIG;

        // Addon Specific Information
        // Minimum compatible version. When the game's version is lower, pop-up warning will appear when launching the game.
        requiredVersion = REQUIRED_VERSION;

        // Required addons, used for setting load order.
        // When any of the addons is missing, pop-up warning will appear when launching the game.
        requiredAddons[] = {QPVAR(core), QPVAR(core_placement), QPVAR(modules), "A3_Animals_F_Seagull", "A3_Modules_F_Curator", "cba_main"};

        // Optional. If this is 1, if any of requiredAddons[] entry is missing in your game the entire config will be ignored and return no error (but in rpt) so useful to make a compat Mod (Since Arma 3 2.14)
        skipWhenMissingDependencies = 1;

        // List of objects (CfgVehicles classes) contained in the addon. Important also for Zeus content (units and groups)
        units[] = {
            QGVAR(Mission),
            QGVAR(Tree), QGVAR(Tree_Group), QGVAR(Tree_Pair), QGVAR(Tree_Group_Tame), QGVAR(Tree_Pair_Tame),
            QGVAR(Scare), QGVAR(Scare_Zeus),
            QGVAR(Remove), QGVAR(Remove_Away), QGVAR(Remove_Instant), QGVAR(Remove_All_Away), QGVAR(Remove_All_Instant),
            QGVAR(Circle), QGVAR(Circle_Zeus)
        };

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = {};

    };
};

#include "CfgFunctions.hpp"
#include "XEH\CfgXEH.hpp"
#include "CfgNonAIVehicles.hpp"
#include "CfgStorm.hpp"
#include "CfgStorm_Avifauna.hpp"
#include "CfgVehicles.hpp"
