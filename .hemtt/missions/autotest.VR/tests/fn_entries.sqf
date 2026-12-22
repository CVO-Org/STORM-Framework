/*
* Author: Zorn
* Types and limits of the entries of effect presets (CfgStorm_Effects >> <effect> >> entries): the definitions themselves, every
* preset of the mods against them, and storm_core_fnc_checkEntry.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["entries"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// entries that say what a preset is and where it belongs. They have no definition and can't be changed
#define STRUCTURE ["effect", "slot", "scope", "classname"]
#define TYPES ["number", "string", "enum", "bool", "array", "color", "class"]

[
    ["Definitions of every effect", {
        private _effects = "true" configClasses (configFile >> "CfgStorm_Effects");
        ["there are effects", count _effects > 0, count _effects] call autotest_fnc_check;
        {
            private _effect = configName _x;
            private _entries = _x >> "entries";
            ["entries: " + _effect, isClass _entries] call autotest_fnc_check;

            private _wrong = [];
            {
                private _name = configName _x;
                private _type = getText (_x >> "type");
                if !( _type in TYPES ) then { _wrong pushBack [_name, "type", _type] };
                if ( toLowerANSI _name in STRUCTURE ) then { _wrong pushBack [_name, "structure"] };

                switch ( _type ) do {
                    case "number": {
                        if ( !isNumber (_x >> "min") || { !isNumber (_x >> "max") } || { getNumber (_x >> "min") >= getNumber (_x >> "max") } ) then { _wrong pushBack [_name, "min/max"] };
                        if ( getNumber (_x >> "step") <= 0 && { getNumber (_x >> "fixed") isNotEqualTo 1 } ) then { _wrong pushBack [_name, "step"] };
                    };
                    case "enum": {
                        if ( getArray (_x >> "values") isEqualTo [] ) then { _wrong pushBack [_name, "values"] };
                    };
                    case "array": {
                        if ( getText (_x >> "elementType") in ["", "number"] && { getNumber (_x >> "min") >= getNumber (_x >> "max") } ) then { _wrong pushBack [_name, "min/max"] };
                    };
                    case "class": {
                        if ( getNumber (_x >> "fixed") isNotEqualTo 1 ) then { _wrong pushBack [_name, "a class can only be fixed"] };
                    };
                };

                // the editor and the modules show these. A missing text shows its key
                if ( getNumber (_x >> "fixed") isNotEqualTo 1 ) then {
                    { if ( getText _x isEqualTo "" || { "str_" in toLowerANSI getText _x } ) then { _wrong pushBack [_name, "text", configName _x] } } forEach [_x >> "displayName", _x >> "tooltip"];
                };
            } forEach ("true" configClasses _entries);
            [_effect + ": definitions", _wrong, []] call autotest_fnc_checkEqual;
        } forEach _effects;
    }],

    ["Every preset of the mods fits", {
        private _undefined = [];
        private _wrong = [];
        {
            private _class = configName _x;
            private _preset = ["CfgStorm_EffectPresets", _class] call storm_core_fnc_loadClass;
            private _effect = _preset getOrDefault ["effect", ""];
            private _entries = (["CfgStorm_Effects", _effect] call storm_core_fnc_loadClass) getOrDefault ["entries", createHashMap];
            // base classes keep "" for values that their presets set
            private _checkValues = getNumber (_x >> "scope") > 0;
            {
                if ( _x in STRUCTURE ) then { continue };
                if !( _x in _entries ) then { _undefined pushBack [_class, _x]; continue };
                if ( !_checkValues ) then { continue };
                private _problem = [_effect, _x, _y, true] call storm_core_fnc_checkEntry;
                if ( _problem isNotEqualTo "" ) then { _wrong pushBack [_class, _x, _y, _problem] };
            } forEach _preset;
        } forEach ("true" configClasses (configFile >> "CfgStorm_EffectPresets"));
        ["every entry has a definition", _undefined, []] call autotest_fnc_checkEqual;
        ["every value fits its definition", _wrong, []] call autotest_fnc_checkEqual;
    }],

    ["Check of single values", {
        {
            _x params ["_effect", "_entry", "_value", "_fits"];
            private _problem = [_effect, _entry, _value] call storm_core_fnc_checkEntry;
            [format ["%1 %2 = %3", _effect, _entry, _value], _problem isEqualTo "", _fits] call autotest_fnc_checkEqual;
        } forEach [
            // number, limits and "" where it means "not set"
            ["fog",          "value",          0.4,                     true ],
            ["fog",          "VALUE",          1,                       true ],
            ["fog",          "value",          1.01,                    false],
            ["fog",          "value",          -0.1,                    false],
            ["fog",          "value",          "",                      false],
            ["fog",          "value",          "0.4",                   false],
            ["fog",          "value",          1e39,                    false],
            ["weather",      "wind",           "",                      true ],
            ["weather",      "wind",           61,                      false],
            // bool
            ["fog",          "dynamic",        1,                       true ],
            ["fog",          "dynamic",        0.5,                     false],
            // enum, with a number in its limits
            ["sound",        "type",           "Corner",                true ],
            ["sound",        "type",           "autotest",              false],
            ["sound",        "direction",      "WIND",                  true ],
            ["sound",        "direction",      90,                      true ],
            ["sound",        "direction",      400,                     false],
            ["sound",        "type",           1,                       false],
            // array
            ["post",         "blending_rgba",  [0.1, 0.2, 0.3, 0.4],    true ],
            ["post",         "blending_rgba",  [0.1, 0.2, 0.3],         false],
            ["post",         "blending_rgba",  [0.1, 0.2, 0.3, "x"],    false],
            ["post",         "blending_rgba",  [0.1, 0.2, 0.3, 3],      false],
            // can't be changed, or doesn't exist
            ["particle",     "cloudlet",       "autotest",              false],
            ["fog",          "effect",         "weather",               false],
            ["fog",          "typo",           1,                       false],
            ["autotest",     "value",          1,                       false]
        ];
        ["fixed entries for the presets of the mods", ["particle", "cloudlet", "autotest", true] call storm_core_fnc_checkEntry, ""] call autotest_fnc_checkEqual;
    }]
]
