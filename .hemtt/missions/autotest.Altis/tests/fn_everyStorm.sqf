/*
* Author: Zorn
* Effects that every storm uses (inEveryStorm = 1 in CfgStorm_Effects): a storm that doesn't name the property has the default preset
* of the effect, "" takes it out and the coefficient scales it. The same on every way to a storm: the config of the mod and of the
* mission, modifiers, a storm without config and a request.
* The presets and storms are in cfg_presets.hpp. Effects can't come from a mission, so they are put into the cache of the loader.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["everyStorm"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define SLOT "everytest"
#define DEFAULT "everytest_fx_Default"
#define OTHER "everytest_fx_Other"
#define LIST_DEFAULT "everytest_fx_ListDefault"
#define SLOT_LIST "everylist_everytest_fx_ListDefault"

// [effect preset, coefficient] of the effect in a storm, empty if the storm doesn't have it
autotest_every_slot = {
    params ["_storm", ["_modifiers", []]];
    private _slot = ([_storm, _modifiers] call storm_core_fnc_getStormSlots) getOrDefault [SLOT, []];
    if ( _slot isEqualTo [] ) exitWith { [] };
    _slot select [1, 2]
};

[
    ["A storm that doesn't name the effect", {
        storm_core_classCache = nil;
        storm_core_addedPresets = nil;
        storm_core_addedStorms = nil;

        // the first one is like the effect of a mod. The others: a list, and two that can't be in every storm. No name starts like
        // another one: <property>_<entry> would be taken for an entry of the shorter one
        private _properties = [] call storm_core_fnc_getProperties;
        private _entries = createHashMapFromArray [["value", createHashMapFromArray [["type", "number"], ["min", 0], ["max", 10], ["step", 1]]]];
        {
            _x params ["_effect", "_values"];
            private _class = createHashMapFromArray ([["classname", _effect], ["property", _effect], ["runon", "server"], ["ineverystorm", 1]] + _values);
            storm_core_classCache set ["cfgstorm_effects/" + _effect, _class];
            _properties set [_effect, _effect];
        } forEach [
            ["everytest",   [["slot", SLOT], ["defaultpreset", DEFAULT], ["entries", _entries]]],
            ["everylist",   [["stackable", 1], ["defaultpreset", LIST_DEFAULT]]],
            ["everytypes",  [["types", ["everytest_a"]], ["defaultpreset", "everytest_fx_TypeDefault"]]],
            ["everynone",   []]
        ];

        {
            _x params ["_name", "_storm"];
            [_name, [_storm] call autotest_every_slot, [DEFAULT, 1]] call autotest_fnc_checkEqual;
        } forEach [
            ["a storm of the mission has the default preset",           "everytest_Plain"   ],
            ["a storm of the mod",                                      "Heatwave"          ],
            ["a storm of the mod with a class of the mission over it",  "Sandstorm"         ],
            ["a storm of the mission that inherits from the mod",       "myMission_WhiteOut"]
        ];

        // without the birds, a real effect that every storm uses
        private _names = (keys (["everytest_Plain"] call storm_core_fnc_getStormSlots)) - ["avifauna"];
        _names sort true;
        ["nothing of an effect with types or without a default preset", _names, [SLOT, SLOT_LIST]] call autotest_fnc_checkEqual;
    }],

    ["The storm decides", {
        {
            _x params ["_name", "_storm", "_expected"];
            [_name, [_storm] call autotest_every_slot, _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["an empty text takes it out",                          "everytest_Out",          []            ],
            ["also inherited",                                      "everytest_OutInherited", []            ],
            ["a class that inherits can bring it back",             "everytest_Back",         [DEFAULT, 1]  ],
            ["another effect preset",                               "everytest_Other",        [OTHER, 1]    ],
            ["the coefficient scales the default preset",           "everytest_Half",         [DEFAULT, 0.5]],
            ["a preset that can't be used counts as not named",     "everytest_Wrong",        [DEFAULT, 1]  ]
        ];

        (["everytest_Entry"] call autotest_every_slot) params [["_derived", ""], ["_coef", 0]];
        private _preset = ["CfgStorm_EffectPresets", _derived] call storm_core_fnc_loadClass;
        ["a changed entry: it is one of the default preset", [_preset getOrDefault ["addedfrom", ""], _preset getOrDefault ["value", -1], _coef], [DEFAULT, 3, 1]] call autotest_fnc_checkEqual;
        ["the default preset stays as it is", (["CfgStorm_EffectPresets", DEFAULT] call storm_core_fnc_loadClass) get "value", 1] call autotest_fnc_checkEqual;
    }],

    ["Modifiers", {
        {
            _x params ["_name", "_modifiers", "_expected", ["_storm", "everytest_Plain"]];
            [_name, [_storm, _modifiers] call autotest_every_slot, _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["a modifier takes it out",                         ["Without"],                                                    []                            ],
            ["another effect preset",                           ["Other"],                                                      [OTHER, 1]                    ],
            ["with the coefficient of the modifier",            [["Other", 0.5]],                                               [OTHER, 0.5]                  ],
            ["the coefficient of the effect",                   ["Half"],                                                       [DEFAULT, 0.5]                ],
            ["the last one wins",                               ["Without", "Other"],                                           [OTHER, 1]                    ],
            ["also the other way round",                        ["Other", "Without"],                                           []                            ],
            ["unnamed: an empty text",                          [createHashMapFromArray [["everytest", ""]]],                   []                            ],
            ["unnamed: the coefficient",                        [createHashMapFromArray [["everytest_coef", 0.25]]],            [DEFAULT, 0.25]               ],
            ["the storm takes it out, a modifier brings it back", ["Other"],                                                    [OTHER, 1],    "everytest_Out"],
            ["a modifier that can't be used changes nothing",   ["autotest_unknown"],                                           [DEFAULT, 1]                  ]
        ];
    }],

    ["A list of effect presets", {
        private _fnc_list = {
            private _list = values ([_this] call storm_core_fnc_getStormSlots) select { (_x select 0) isEqualTo "everylist" } apply { _x select [1, 2] };
            _list sort true;
            _list
        };
        ["a storm without the list has the default preset", "everytest_Plain" call _fnc_list, [[LIST_DEFAULT, 1]]] call autotest_fnc_checkEqual;
        ["an empty list takes it out", "everytest_NoList" call _fnc_list, []] call autotest_fnc_checkEqual;
        ["an own list replaces it", "everytest_OwnList" call _fnc_list, [["everytest_fx_ListOther", 0.5]]] call autotest_fnc_checkEqual;
        ["the other effect stays", ["everytest_NoList"] call autotest_every_slot, [DEFAULT, 1]] call autotest_fnc_checkEqual;
    }],

    ["A storm without config", {
        {
            _x params ["_name", "_base", "_changes", "_expected"];
            private _storm = format ["everytest_added_%1", _forEachIndex];
            [_name + ": added", [_storm, _base, createHashMapFromArray _changes] call storm_core_fnc_addStorm] call autotest_fnc_check;
            [_name, [_storm] call autotest_every_slot, _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["no change: the default preset",           "everytest_Plain", [],                          [DEFAULT, 1]   ],
            ["an empty text takes it out",              "everytest_Plain", [["everytest", ""]],         []             ],
            ["the coefficient",                         "everytest_Plain", [["everytest_coef", 0.5]],   [DEFAULT, 0.5] ],
            ["it starts from a storm without it",       "everytest_Out",   [],                          []             ],
            ["and brings it back",                      "everytest_Out",   [["everytest", OTHER]],      [OTHER, 1]     ]
        ];
    }],

    ["Request", {
        // the request gives no answer, the state shows what the server has made of it
        private _fnc_target = {
            private _slots = (missionNamespace getVariable ["storm_core_state", createHashMap]) getOrDefault ["slots", createHashMap];
            (_slots getOrDefault [SLOT, ["", "", 0, 0]]) select [1, 3]
        };

        ["everytest_Half", 0, 1] call storm_core_fnc_request;
        ["the default preset is in the state, with the coefficient of the storm", call _fnc_target, [DEFAULT, 0, 0.5]] call autotest_fnc_checkEqual;

        ["everytest_Plain", 0, 1, [["Other", 0.8]]] call storm_core_fnc_request;
        (call _fnc_target) params ["_preset", "", "_to"];
        ["a modifier of the request", [_preset, _to], [OTHER, 0.8]] call autotest_fnc_checkEqual;

        ["everytest_Plain", 0, 1, ["Without"]] call storm_core_fnc_request;
        ["a modifier takes it out: it fades out", (call _fnc_target) select 2, 0] call autotest_fnc_checkEqual;

        ["everytest_Out", 0, 1] call storm_core_fnc_request;
        ["a storm without it", (call _fnc_target) select 2, 0] call autotest_fnc_checkEqual;
    }],

    ["Everything is as before", {
        [0] call storm_core_fnc_stop;
        ["effects have ended", [{ isNil "storm_core_state" }, 20] call autotest_fnc_waitFor] call autotest_fnc_check;
        storm_core_addedStorms = nil;
        [5] call autotest_helper_fnc_checkClean;
        // the effects of the suite are gone with the cache
        storm_core_addedPresets = nil;
        storm_core_classCache = nil;
        autotest_every_slot = nil;
    }]
]
