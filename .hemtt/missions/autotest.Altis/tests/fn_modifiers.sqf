/*
* Author: Zorn
* Modifiers of a storm: what they change, which one wins, coefficients, wrong ones, and changed entries of an effect preset.
* The storm autotest_storm_Modifiers is in cfg_presets.hpp, the modifiers that the mission adds to the sandstorm of the mod are in cfg_example_storms.hpp.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["modifiers"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define STORM "autotest_storm_Modifiers"
#define SKILL "storm_sfx_skill_reducedVisibility"
#define SLOT_CC "post_colorcorrections_0"
#define SLOT_FG "post_filmgrain_0"
#define SLOT_DB "post_dynamicblur_0"

// slot -> [effect preset, coefficient]
autotest_modifiers_slots = {
    params ["_modifiers", ["_storm", STORM]];
    private _slots = createHashMap;
    { _slots set [_x, _y select [1, 2]] } forEach ([_storm, _modifiers] call storm_core_fnc_getStormSlots);
    _slots
};

// view distance of the fog in a storm
autotest_modifiers_sight = {
    params ["_slots"];
    private _preset = ["CfgStorm_EffectPresets", (_slots getOrDefault ["fog", [""]]) select 0] call storm_core_fnc_loadClass;
    _preset getOrDefault ["viewdistance", -1]
};

// only the slots in the list are different
autotest_modifiers_changed = {
    params ["_slots"];
    private _before = [[]] call autotest_modifiers_slots;
    private _changed = (keys _before + (keys _slots - keys _before)) select { (_before getOrDefault [_x, []]) isNotEqualTo (_slots getOrDefault [_x, []]) };
    _changed sort true;
    _changed
};

[
    ["Storm without modifiers", {
        storm_core_classCache = nil;
        storm_core_addedPresets = nil;
        private _slots = [[]] call autotest_modifiers_slots;
        private _names = keys _slots;
        _names sort true;
        ["slots", _names, ["ai_skill", "fog", "particle_storm_fx_particle_Dust_50", SLOT_CC, SLOT_DB, SLOT_FG]] call autotest_fnc_checkEqual;
        ["AI skill with its coefficient", _slots get "ai_skill", [SKILL, 0.5]] call autotest_fnc_checkEqual;
        ["type with its coefficient", _slots get SLOT_DB, ["storm_fx_post_DB_20", 0.8]] call autotest_fnc_checkEqual;
        ["no modifiers and no argument are the same", keys ([STORM] call storm_core_fnc_getStormSlots) isEqualTo keys ([STORM, []] call storm_core_fnc_getStormSlots)] call autotest_fnc_check;
    }],

    ["fog_viewDistance", {
        private _slots = [[]] call autotest_modifiers_slots;
        ["the storm changes one entry of the default preset", [_slots] call autotest_modifiers_sight, 55] call autotest_fnc_checkEqual;
        private _name = (_slots get "fog") select 0;
        private _preset = ["CfgStorm_EffectPresets", _name] call storm_core_fnc_getPreset;
        ["the others stay", ["effect", "halfheight", "altitude"] apply { _preset get _x }, ["fog", 0, ""]] call autotest_fnc_checkEqual;
        ["the default preset stays as it is", (["CfgStorm_EffectPresets", "storm_fx_weather_fog"] call storm_core_fnc_getPreset) get "viewdistance", 1000] call autotest_fnc_checkEqual;
        ["it isn't in the list of effect presets", (["CfgStorm_EffectPresets"] call storm_core_fnc_listPresets) findIf { (_x select 0) == _name }, -1] call autotest_fnc_checkEqual;
        ["the same value gives the same preset", (([[]] call autotest_modifiers_slots) get "fog") select 0, _name] call autotest_fnc_checkEqual;
    }],

    ["Inherited in the config", {
        ["another fog preset keeps its own value", [[[], "autotest_storm_OtherFog"] call autotest_modifiers_slots] call autotest_modifiers_sight, 13] call autotest_fnc_checkEqual;
        ["no fog", "fog" in ([[], "autotest_storm_NoFog"] call autotest_modifiers_slots), false] call autotest_fnc_checkEqual;
        private _slots = [[], "autotest_storm_SameFog"] call autotest_modifiers_slots;
        ["without a new preset the value is inherited", [_slots] call autotest_modifiers_sight, 55] call autotest_fnc_checkEqual;
        ["no AI skill", "ai_skill" in _slots, false] call autotest_fnc_checkEqual;
    }],

    ["One modifier", {
        private _slots = [["LessFog"]] call autotest_modifiers_slots;
        ["the fog is changed", [_slots] call autotest_modifiers_sight, 200] call autotest_fnc_checkEqual;
        ["nothing else", [_slots] call autotest_modifiers_changed, ["fog"]] call autotest_fnc_checkEqual;
        ["the name isn't case-sensitive", [["LESSFOG"]] call autotest_modifiers_slots, _slots] call autotest_fnc_checkEqual;

        _slots = [["Red"]] call autotest_modifiers_slots;
        ["colour", _slots get SLOT_CC, ["storm_fx_post_CC_Sand_Red", 1]] call autotest_fnc_checkEqual;
        ["film grain and blur stay", [_slots] call autotest_modifiers_changed, [SLOT_CC]] call autotest_fnc_checkEqual;

        _slots = [["Clean"]] call autotest_modifiers_slots;
        ["an empty list and an empty text take it out", keys _slots select { _x isEqualTo SLOT_DB || { "particle" in _x } }, []] call autotest_fnc_checkEqual;
        ["the rest stays", [_slots] call autotest_modifiers_changed, ["particle_storm_fx_particle_Dust_50", SLOT_DB]] call autotest_fnc_checkEqual;
    }],

    ["Several modifiers", {
        private _slots = [["LessFog", "Red"]] call autotest_modifiers_slots;
        ["both count", [_slots] call autotest_modifiers_changed, ["fog", SLOT_CC]] call autotest_fnc_checkEqual;
        ["the last one wins", (([["Red", "Yellow"]] call autotest_modifiers_slots) get SLOT_CC) select 0, "storm_fx_post_CC_Sand_Yellow"] call autotest_fnc_checkEqual;
        ["also the other way round", (([["Yellow", "Red"]] call autotest_modifiers_slots) get SLOT_CC) select 0, "storm_fx_post_CC_Sand_Red"] call autotest_fnc_checkEqual;
    }],

    ["Coefficient of a modifier", {
        private _slots = [[["Red", 0.5]]] call autotest_modifiers_slots;
        ["the colour is half as strong", _slots get SLOT_CC, ["storm_fx_post_CC_Sand_Red", 0.5]] call autotest_fnc_checkEqual;
        ["film grain and blur stay", [_slots] call autotest_modifiers_changed, [SLOT_CC]] call autotest_fnc_checkEqual;
        ["times the one of the storm", ([[["Skill", 0.5]]] call autotest_modifiers_slots) get "ai_skill", [SKILL, 0.25]] call autotest_fnc_checkEqual;
        ["the last one counts", ([[["Red", 0.5], ["Yellow", 0.7]]] call autotest_modifiers_slots) get SLOT_CC, ["storm_fx_post_CC_Sand_Yellow", 0.7]] call autotest_fnc_checkEqual;
        ["at most 1.5", ([[["Red", 3]]] call autotest_modifiers_slots) get SLOT_CC, ["storm_fx_post_CC_Sand_Red", 1.5]] call autotest_fnc_checkEqual;
        ["at least 0", ([[["Red", -1]]] call autotest_modifiers_slots) get SLOT_CC, ["storm_fx_post_CC_Sand_Red", 0]] call autotest_fnc_checkEqual;
    }],

    ["Wrong modifiers are skipped", {
        {
            _x params ["_name", "_modifiers"];
            [_name, [[_modifiers] call autotest_modifiers_slots] call autotest_modifiers_changed, []] call autotest_fnc_checkEqual;
        } forEach [
            ["unknown",                   ["autotest_unknown"]],
            ["of another storm",          ["Drift"]           ],
            ["not a name",                [5, objNull]        ],
            ["empty",                     ["", []]            ],
            ["coefficient isn't a number", [["Red", "0.5"]]   ],
            ["only values that can't be used", ["Wrong"]      ],
            ["empty HashMap",             [createHashMap]     ]
        ];
        ["the others still work", [[["autotest_unknown", "Red", 5]] call autotest_modifiers_slots] call autotest_modifiers_changed, [SLOT_CC]] call autotest_fnc_checkEqual;
        ["a storm that doesn't exist has no slots", count ([["Red"], "autotest_doesNotExist"] call autotest_modifiers_slots), 0] call autotest_fnc_checkEqual;
    }],

    ["Unnamed modifier", {
        private _changes = createHashMapFromArray [
            ["FOG_viewDistance", 80],
            ["sounds", ["storm_fx_sound_WindBursts"]],
            ["ai_skill_coef", 1],
            ["postProcessing", createHashMapFromArray [["filmGrain", "storm_fx_post_FG_Basic"]]],
            ["typo", 1],
            ["fog_typo", 1]
        ];
        private _slots = [["Red", _changes]] call autotest_modifiers_slots;
        ["view distance", [_slots] call autotest_modifiers_sight, 80] call autotest_fnc_checkEqual;
        ["sound added", _slots get "sound_storm_fx_sound_WindBursts", ["storm_fx_sound_WindBursts", 1]] call autotest_fnc_checkEqual;
        ["coefficient of the effect", _slots get "ai_skill", [SKILL, 1]] call autotest_fnc_checkEqual;
        ["one type, next to the named modifier", [SLOT_CC, SLOT_FG] apply { (_slots get _x) select 0 }, ["storm_fx_post_CC_Sand_Red", "storm_fx_post_FG_Basic"]] call autotest_fnc_checkEqual;
        ["nothing else", [_slots] call autotest_modifiers_changed, ["ai_skill", "fog", SLOT_CC, SLOT_FG, "sound_storm_fx_sound_WindBursts"]] call autotest_fnc_checkEqual;

        // an effect preset of its own doesn't keep the entries that the storm changed in the old one
        _slots = [[createHashMapFromArray [["fog", "fogtest_fx_13"]]]] call autotest_modifiers_slots;
        ["another effect preset", _slots get "fog", ["fogtest_fx_13", 1]] call autotest_fnc_checkEqual;
    }],

    ["Modifier of the mission for a storm of the mod", {
        private _names = (["Sandstorm"] call storm_core_fnc_listModifiers) apply { _x select 0 };
        private _ofMod = "true" configClasses (configFile >> "CfgStorms" >> "Sandstorm" >> "modifiers") apply { configName _x };
        ["the mod has some", count _ofMod > 0] call autotest_fnc_check;
        ["after those of the mod, in the order of the config", _names, _ofMod + ["myMission_Night", "autotest_Dark"]] call autotest_fnc_checkEqual;
        ["name and description", (["Sandstorm"] call storm_core_fnc_listModifiers) select -1, ["autotest_Dark", "Autotest dark", ""]] call autotest_fnc_checkEqual;

        private _storm = ["CfgStorms", "Sandstorm"] call storm_core_fnc_getPreset;
        private _config = configFile >> "CfgStorms" >> "Sandstorm";
        ["the storm of the mod stays", [_storm get "weather", _storm get "particles"], [getText (_config >> "weather"), getArray (_config >> "particles")]] call autotest_fnc_checkEqual;

        private _slots = [["LessFog", "autotest_Dark"], "Sandstorm"] call autotest_modifiers_slots;
        ["it works", (_slots get SLOT_CC) select 0, "storm_fx_post_CC_Ash"] call autotest_fnc_checkEqual;
        ["together with one of the mod", [_slots] call autotest_modifiers_sight, getNumber (_config >> "modifiers" >> "LessFog" >> "fog_viewDistance")] call autotest_fnc_checkEqual;

        private _inherited = ["myMission_WhiteOut"] call storm_core_fnc_listModifiers apply { _x select 0 };
        ["a storm that inherits has the modifiers, in the same order", _inherited, (["Snowstorm"] call storm_core_fnc_listModifiers) apply { _x select 0 }] call autotest_fnc_checkEqual;
    }],

    ["Request with modifiers", {
        private _sight = { [[] call storm_fx_weather_fnc_getPlayerAltitude] call storm_core_fnc_getVisibility };
        [STORM, 0, 1, ["LessFog"]] call storm_core_fnc_request;
        private _state = missionNamespace getVariable ["storm_core_state", createHashMap];
        ["storm", _state getOrDefault ["storm", ""], STORM] call autotest_fnc_checkEqual;
        private _fog = ((_state getOrDefault ["slots", createHashMap]) getOrDefault ["fog", ["", ""]]) select 1;
        ["the values of the fog are in the state", ((_state getOrDefault ["presets", createHashMap]) getOrDefault [toLowerANSI _fog, createHashMap]) getOrDefault ["viewdistance", -1], 200] call autotest_fnc_checkEqual;
        ["fog in the game", [{ abs ((call (_this select 0)) - 200) < 10 }, 10, [_sight]] call autotest_fnc_waitFor, call _sight] call autotest_fnc_check;

        // like a client that has just joined
        _state = +storm_core_state;
        _state set ["revision", storm_core_revision + 1];
        storm_core_addedPresets = nil;
        [_state] call storm_core_fnc_handleUpdate;
        ["a machine that only has the state knows the fog", (["CfgStorm_EffectPresets", _fog] call storm_core_fnc_loadClass) getOrDefault ["viewdistance", -1], 200] call autotest_fnc_checkEqual;

        private _revision = storm_core_revision;
        [STORM, 0, 1, "Red"] call storm_core_fnc_request;
        [STORM, 0, 1, createHashMapFromArray [["fog_viewDistance", 20]]] call storm_core_fnc_request;
        ["modifiers that aren't an array are rejected", storm_core_revision, _revision] call autotest_fnc_checkEqual;

        // the same storm with other modifiers
        [STORM, 0, 0.5, [["Red", 0.5]]] call storm_core_fnc_request;
        private _slots = storm_core_state get "slots";
        ["new colour with its coefficient", (_slots get SLOT_CC) select [1, 3], ["storm_fx_post_CC_Sand_Red", 1, 0.25]] call autotest_fnc_checkEqual;
        ["the fog is the one of the storm again", [{ abs ((call (_this select 0)) - 200) > 20 }, 10, [_sight]] call autotest_fnc_waitFor, call _sight] call autotest_fnc_check;
    }, 40],

    ["Everything is as before", {
        [0] call storm_core_fnc_stop;
        ["effects have ended", [{ isNil "storm_core_state" }, 20] call autotest_fnc_waitFor] call autotest_fnc_check;
        storm_core_addedPresets = nil;
        storm_core_classCache = nil;
        [5] call autotest_helper_fnc_checkClean;
        autotest_modifiers_slots = nil;
        autotest_modifiers_sight = nil;
        autotest_modifiers_changed = nil;
    }]
]
