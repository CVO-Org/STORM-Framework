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
        requiredAddons[] = {
            QPVAR(core), QPVAR(core_particle), QPVAR(core_sound), QPVAR(core_post),
            QPVAR(fx_weather), QPVAR(fx_fog), QPVAR(fx_wind), QPVAR(fx_skill), QPVAR(fx_blink), QPVAR(fx_leafabscission),
            QPVAR(fx_lightning), QPVAR(fx_debris), QPVAR(fx_fires), QPVAR(fx_blowing), QPVAR(fx_interference), QPVAR(fx_avifauna),
            "cba_main"
        };

        // Optional. If this is 1, if any of requiredAddons[] entry is missing in your game the entire config will be ignored and return no error (but in rpt) so useful to make a compat Mod (Since Arma 3 2.14)
        skipWhenMissingDependencies = 1;

        // List of objects (CfgVehicles classes) contained in the addon. Important also for Zeus content (units and groups)
        units[] = {};

        // List of weapons (CfgWeapons classes) contained in the addon.
        weapons[] = {};

    };
};

#include "CfgCloudlets.hpp"
#include "CfgSounds.hpp"
#include "CfgStorm_EffectPresets.hpp"
#include "CfgStorm.hpp"
