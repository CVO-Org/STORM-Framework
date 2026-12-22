// Test classes for the presets suite (tests\fn_presets.sqf), included in description.ext

class CfgStorm_EffectPresets {
    #include "cfg_weather_effects.hpp"
    #include "cfg_example_effects.hpp"

    class autotest_fx_base {
        scope = 0;
        effect = "autotest_stack";
        valueA = 1;
        valueB = 2;
        list[] = {1, {2, "three"}};
    };

    // the key is written differently than in the base class on purpose
    class autotest_fx_One: autotest_fx_base {
        scope = 2;
        VALUEB = 5;
    };
    class autotest_fx_Two: autotest_fx_base {
        scope = 2;
    };

    // the slot of the preset comes before the one of the effect
    class autotest_fx_ownSlot: autotest_fx_base {
        scope = 2;
        effect = "autotest_exclusive";
        slot = "autotest_ownSlot";
    };

    // both use the default slot of the effect
    class autotest_fx_ExclusiveA: autotest_fx_base {
        scope = 2;
        effect = "autotest_exclusive";
    };
    class autotest_fx_ExclusiveB: autotest_fx_ExclusiveA {
        valueA = 10;
    };

    class autotest_fx_NotLoaded: autotest_fx_base {
        scope = 2;
        effect = "autotest_missing";
    };
};

class CfgStorm_Presets {
    #include "cfg_weather_storms.hpp"
    #include "cfg_example_storms.hpp"

    class autotest_storm_base {
        scope = 0;
        displayName = "";
        class autotest_stack     { presets[] = {}; coef = 1; };
        class autotest_exclusive { presets[] = {}; coef = 1; };
        class autotest_missing   { presets[] = {}; coef = 1; };
    };

    class autotest_storm_A: autotest_storm_base {
        scope = 2;
        displayName = "Storm A";
        class autotest_stack: autotest_stack         { presets[] = {"autotest_fx_One", "AUTOTEST_FX_TWO"}; coef = 0.5; };
        class autotest_exclusive: autotest_exclusive { presets[] = {"autotest_fx_ExclusiveA", "autotest_fx_ExclusiveB", "autotest_fx_ownSlot"}; };
        class autotest_missing: autotest_missing     { presets[] = {"autotest_fx_NotLoaded"}; };
    };

    // a single changed value, everything else is inherited
    class autotest_storm_B: autotest_storm_A {
        class autotest_stack: autotest_stack { coef = 0.25; };
    };

    // unknown, base class, belongs to another effect - only the last one can be used
    class autotest_storm_Mixed: autotest_storm_base {
        scope = 2;
        class autotest_stack: autotest_stack {
            presets[] = {"autotest_fx_doesNotExist", "autotest_fx_base", "autotest_fx_ExclusiveA", "autotest_fx_One"};
        };
    };
};

// The root classes of the mod have no real presets yet, so import is tested with a weapon of the base game:
// it inherits over several levels and has sub classes that inherit as well.
// The engine puts the imported class into the root of the mission config, not into autotest_import
class autotest_import {
    import arifle_MX_F from CfgWeapons;

    class autotest_weapon: arifle_MX_F {
        displayName = "Autotest";
        class WeaponSlotsInfo: WeaponSlotsInfo { mass = 999; };
    };
};

// same name as a weapon of the base game: the mission comes first in the lookup
class CfgWeapons {
    class arifle_Katiba_F {
        scope = 2;
        displayName = "Replaced";
    };
};
