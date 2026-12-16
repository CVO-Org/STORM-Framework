/*
* Author: Zorn
* Preset loader of core: lookup, inheritance, import, slots and the list of usable presets.
* The test classes are in cfg_presets.hpp. Effects can't come from a mission, so two are put into the cache of the loader.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["presets"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Root classes of the mod", {
        {
            [_x + " exists", isClass (configFile >> _x)] call autotest_fnc_check;
        } forEach ["CfgStorm_Effects", "CfgStorm_EffectPresets", "CfgStorm_Presets"];
    }],

    ["Effect preset from the mission", {
        private _preset = ["CfgStorm_EffectPresets", "autotest_fx_One"] call storm_core_fnc_getPreset;

        ["own value",                         _preset get "scope",     2                    ] call autotest_fnc_checkEqual;
        ["inherited number",                  _preset get "valuea",    1                    ] call autotest_fnc_checkEqual;
        ["inherited text",                    _preset get "effect",    "autotest_stack"     ] call autotest_fnc_checkEqual;
        ["inherited array",                   _preset get "list",      [1, [2, "three"]]    ] call autotest_fnc_checkEqual;
        ["overwritten in another spelling",   _preset get "valueb",    5                    ] call autotest_fnc_checkEqual;
        ["class name",                        _preset get "classname", "autotest_fx_One"    ] call autotest_fnc_checkEqual;

        private _upper = ["CfgStorm_EffectPresets", "AUTOTEST_FX_ONE"] call storm_core_fnc_getPreset;
        ["name is not case-sensitive", _upper getOrDefault ["classname", ""], "autotest_fx_One"] call autotest_fnc_checkEqual;
    }],

    ["Storm preset from the mission", {
        private _preset = ["CfgStorm_Presets", "autotest_storm_B"] call storm_core_fnc_getPreset;
        private _stack = _preset get "autotest_stack";
        private _missing = _preset get "autotest_missing";

        ["inherited display name",            _preset get "displayname", "Storm A"                                ] call autotest_fnc_checkEqual;
        ["changed value in a sub class",      _stack get "coef",         0.25                                     ] call autotest_fnc_checkEqual;
        ["other value of that sub class",     _stack get "presets",      ["autotest_fx_One", "AUTOTEST_FX_TWO"]   ] call autotest_fnc_checkEqual;
        ["sub class inherited as a whole",    _missing get "presets",    ["autotest_fx_NotLoaded"]                ] call autotest_fnc_checkEqual;
        ["value from two levels up",          _missing get "coef",       1                                        ] call autotest_fnc_checkEqual;

        private _original = ["CfgStorm_Presets", "autotest_storm_A"] call storm_core_fnc_getPreset;
        ["the parent keeps its value", (_original get "autotest_stack") get "coef", 0.5] call autotest_fnc_checkEqual;
    }],

    ["Unusable presets are rejected", {
        {
            _x params ["_name", "_root", "_class"];
            [_name, count ([_root, _class] call storm_core_fnc_getPreset), 0] call autotest_fnc_checkEqual;
        } forEach [
            ["unknown storm preset",    "CfgStorm_Presets",       "autotest_doesNotExist"],
            ["unknown effect preset",   "CfgStorm_EffectPresets", "autotest_doesNotExist"],
            ["empty name",              "CfgStorm_Presets",       ""                     ],
            ["base class of a storm",   "CfgStorm_Presets",       "autotest_storm_base"  ],
            ["base class of an effect", "CfgStorm_EffectPresets", "autotest_fx_base"     ]
        ];

        ["unknown storm has no slots", count (["autotest_doesNotExist"] call storm_core_fnc_getStormSlots), 0] call autotest_fnc_checkEqual;
    }],

    ["List of usable presets", {
        private _storms = (["CfgStorm_Presets"] call storm_core_fnc_listPresets) select { "autotest_" in (_x select 0) };
        [
            "storms with their display names",
            _storms,
            [
                ["autotest_storm_A", "Storm A"],
                ["autotest_storm_B", "Storm A"],
                ["autotest_storm_Mixed", "autotest_storm_Mixed"]
            ]
        ] call autotest_fnc_checkEqual;

        private _names = (["CfgStorm_EffectPresets"] call storm_core_fnc_listPresets) apply { toLowerANSI (_x select 0) };
        ["base class is left out", "autotest_fx_base" in _names, false] call autotest_fnc_checkEqual;
        ["every name once", count _names, count (_names arrayIntersect _names)] call autotest_fnc_checkEqual;
    }],

    ["Effect and slot of a preset", {
        // effects only come from mods: put two into the cache of the loader
        storm_core_classCache set ["cfgstorm_effects/autotest_stack",     createHashMapFromArray [["classname", "autotest_stack"],     ["slot", ""]                  ]];
        storm_core_classCache set ["cfgstorm_effects/autotest_exclusive", createHashMapFromArray [["classname", "autotest_exclusive"], ["slot", "autotest_exclusive"]]];

        {
            _x params ["_name", "_preset", "_expected"];
            [_name, [_preset] call storm_core_fnc_resolveEffectPreset, _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["no slot: stackable",      "autotest_fx_One",        ["autotest_stack",     "autotest_stack_autotest_fx_One", "autotest_fx_One"       ]],
            ["names as in the config",  "AUTOTEST_FX_ONE",        ["autotest_stack",     "autotest_stack_autotest_fx_One", "autotest_fx_One"       ]],
            ["slot of the effect",      "autotest_fx_ExclusiveA", ["autotest_exclusive", "autotest_exclusive",             "autotest_fx_ExclusiveA"]],
            ["slot of the preset",      "autotest_fx_ownSlot",    ["autotest_exclusive", "autotest_ownSlot",               "autotest_fx_ownSlot"   ]],
            ["effect not loaded",       "autotest_fx_NotLoaded",  []                                                                                 ],
            ["unknown preset",          "autotest_doesNotExist",  []                                                                                 ]
        ];
    }],

    ["Slots of a storm", {
        private _slots = ["autotest_storm_A"] call storm_core_fnc_getStormSlots;
        private _names = keys _slots;
        _names sort true;

        [
            "effect that is not loaded is skipped, the rest works",
            _names,
            ["autotest_exclusive", "autotest_ownSlot", "autotest_stack_autotest_fx_One", "autotest_stack_autotest_fx_Two"]
        ] call autotest_fnc_checkEqual;
        ["exclusive slot: first preset wins", _slots get "autotest_exclusive", ["autotest_exclusive", "autotest_fx_ExclusiveA", 1]] call autotest_fnc_checkEqual;
        ["coef of the effect", _slots get "autotest_stack_autotest_fx_Two", ["autotest_stack", "autotest_fx_Two", 0.5]] call autotest_fnc_checkEqual;

        private _mixed = ["autotest_storm_Mixed"] call storm_core_fnc_getStormSlots;
        ["presets that can't be used are skipped", keys _mixed, ["autotest_stack_autotest_fx_One"]] call autotest_fnc_checkEqual;

        // later suites load everything from config again
        storm_core_classCache = nil;
    }],

    ["Imported class has all values of the original", {
        params ["_ctx"];

        // paths of all entries that are missing or different
        private _compare = {
            params ["_expected", "_got", "_compare", ["_path", ""]];
            private _differences = [];
            {
                private _other = _got get _x;
                if ( isNil "_other" ) then { _differences pushBack (_path + _x + " (missing)"); continue };
                if ( _y isEqualType createHashMap && { _other isEqualType createHashMap } ) then {
                    _differences append ([_y, _other, _compare, _path + _x + "/"] call _compare);
                } else {
                    if ( _y isNotEqualTo _other ) then { _differences pushBack (_path + _x) };
                };
            } forEach _expected;
            _differences
        };
        _ctx set ["compare", _compare];

        private _original = configFile >> "CfgWeapons" >> "arifle_MX_F";
        private _import = missionConfigFile >> "CfgWeapons" >> "arifle_MX_F";
        private _slots = _import >> "WeaponSlotsInfo";

        // not a check: what the engine itself does with inherited values
        [format ["import: parent %1", inheritsFrom _import]] call autotest_fnc_log;
        [format ["import: parent of a sub class %1", inheritsFrom _slots]] call autotest_fnc_log;
        [format ["import: %1 own entries, %2 in the original", count configProperties [_import, "true", false], count configProperties [_original, "true", false]]] call autotest_fnc_log;
        [format ["import: %1 entries with inherited ones, %2 in the original", count configProperties [_import, "true", true], count configProperties [_original, "true", true]]] call autotest_fnc_log;

        private _expected = [_original] call storm_core_fnc_readClass;
        private _got = [_import] call storm_core_fnc_readClass;
        ["original was read", count _expected > 50, count _expected] call autotest_fnc_check;
        ["no value is missing or different", [_expected, _got, _compare] call _compare, []] call autotest_fnc_checkEqual;
    }],

    ["Class that inherits from an import", {
        params ["_ctx"];
        private _compare = _ctx get "compare";

        private _expected = [configFile >> "CfgWeapons" >> "arifle_MX_F"] call storm_core_fnc_readClass;
        private _got = [missionConfigFile >> "CfgWeapons" >> "autotest_weapon"] call storm_core_fnc_readClass;

        ["changed value", _got get "displayname", "Autotest"] call autotest_fnc_checkEqual;
        ["changed value in a sub class", (_got get "weaponslotsinfo") get "mass", 999] call autotest_fnc_checkEqual;

        private _differences = [_expected, _got, _compare] call _compare;
        _differences sort true;
        ["everything else is inherited", _differences, ["displayname", "weaponslotsinfo/mass"]] call autotest_fnc_checkEqual;
    }],

    ["Mission class with the name of a mod class replaces it", {
        private _got = [missionConfigFile >> "CfgWeapons" >> "arifle_Katiba_F"] call storm_core_fnc_readClass;
        ["only its own values", keys _got, ["displayname"]] call autotest_fnc_checkEqual;
    }]
]
