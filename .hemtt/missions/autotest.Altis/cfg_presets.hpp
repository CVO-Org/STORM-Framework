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

    // everyStorm suite (tests\fn_everyStorm.sqf): presets of effects that every storm uses. The effects only exist in the suite
    class everytest_fx_Default {
        scope = 2;
        effect = "everytest";
        value = 1;
    };
    class everytest_fx_Other: everytest_fx_Default {};
    class everytest_fx_ListDefault: everytest_fx_Default { effect = "everylist"; };
    class everytest_fx_ListOther: everytest_fx_ListDefault {};
    class everytest_fx_TypeDefault: everytest_fx_Default { effect = "everytypes"; };
};

class CfgStorms {
    #include "cfg_weather_storms.hpp"
    #include "cfg_example_storms.hpp"

    // the properties of two effects that only exist in the suite
    class autotest_storm_base {
        scope = 0;
        displayName = "";
        // no birds, which every storm would have: the suite knows every slot of these storms
        avifauna = "";
        autotest_stack[] = {};
        autotest_exclusive[] = {};
        autotest_missing[] = {};
        autotest_missing_coef = 1;
    };

    class autotest_storm_A: autotest_storm_base {
        scope = 2;
        displayName = "Storm A";
        autotest_stack[] = {"autotest_fx_One", "AUTOTEST_FX_TWO"};
        autotest_stack_coef = 0.5;
        autotest_exclusive[] = {"autotest_fx_ExclusiveA", "autotest_fx_ExclusiveB", "autotest_fx_ownSlot"};
        autotest_missing[] = {"autotest_fx_NotLoaded"};
    };

    // a single changed value, everything else is inherited
    class autotest_storm_B: autotest_storm_A {
        autotest_stack_coef = 0.25;
    };

    // unknown, base class, belongs to another effect - only the last one can be used
    class autotest_storm_Mixed: autotest_storm_base {
        scope = 2;
        autotest_stack[] = {"autotest_fx_doesNotExist", "autotest_fx_base", "autotest_fx_ExclusiveA", "autotest_fx_One"};
    };

    // modifiers suite (tests\fn_modifiers.sqf)
    class autotest_storm_Modifiers {
        scope = 2;
        // no birds, which every storm would have: the suite knows every slot of this storm
        avifauna = "";
        fog_viewDistance = 55;
        particles[] = {"storm_presets_Dust_50"};
        ai_skill = "storm_fx_skill_reducedVisibility";
        ai_skill_coef = 0.5;
        class postProcessing {
            colorCorrections = "storm_presets_CC_Mars_Storm";
            filmGrain = "storm_presets_FG_Storm";
            blur = "storm_presets_DB_20";
            blur_coef = 0.8;
        };

        class modifiers {
            class LessFog {
                displayName = "Less fog";
                description = "One sees further.";
                fog_viewDistance = 200;
            };
            class Red {
                class postProcessing { colorCorrections = "storm_presets_CC_Sand_Red"; };
            };
            class Yellow {
                class postProcessing { colorCorrections = "storm_presets_CC_Sand_Yellow"; };
            };
            class Skill {
                ai_skill = "storm_fx_skill_reducedVisibility";
            };
            class Clean {
                particles[] = {};
                class postProcessing { blur = ""; };
            };
            class Wrong {
                autotest_unknown = 1;
                fog_viewDistance = -5;
                particles[] = {"autotest_fx_doesNotExist"};
            };
        };
    };
    // inherit in the config: a new effect preset drops the changed entries of the old one
    class autotest_storm_OtherFog: autotest_storm_Modifiers { fog = "fogtest_fx_13"; };
    class autotest_storm_NoFog: autotest_storm_Modifiers { fog = ""; };
    class autotest_storm_SameFog: autotest_storm_Modifiers { ai_skill = ""; };

    // everyStorm suite (tests\fn_everyStorm.sqf). The storm itself says nothing about the effects that every storm uses
    class everytest_Plain {
        scope = 2;

        class modifiers {
            class Without { everytest = ""; };
            class Other { everytest = "everytest_fx_Other"; };
            class Half { everytest_coef = 0.5; };
        };
    };
    class everytest_Out: everytest_Plain { everytest = ""; };
    class everytest_OutInherited: everytest_Out {};
    class everytest_Back: everytest_Out { everytest = "everytest_fx_Default"; };
    class everytest_Other: everytest_Plain { everytest = "everytest_fx_Other"; };
    class everytest_Half: everytest_Plain { everytest_coef = 0.5; };
    class everytest_Entry: everytest_Plain { everytest_value = 3; };
    class everytest_Wrong: everytest_Plain { everytest = "everytest_fx_doesNotExist"; };
    class everytest_NoList: everytest_Plain { everylist[] = {}; };
    class everytest_OwnList: everytest_Plain {
        everylist[] = {"everytest_fx_ListOther"};
        everylist_coef = 0.5;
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
