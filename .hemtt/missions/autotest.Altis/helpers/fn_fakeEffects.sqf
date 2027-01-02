/*
* Author: Zorn
* Puts fake effects, effect presets and storms into the class cache of the preset loader and starts a new call log.
* The effects do nothing but log their calls: autotest_calls holds [entry, arguments, CBA_missionTime] per call.
*
* Effects: autotest_server, autotest_client, autotest_all, named like their runOn, and autotest_nobody with an unknown runOn.
* Every effect is a property of a storm with the same name, with a list of effect presets.
* Effect presets: their effect is in the name. The ones with "Excl" share the slot autotest_excl.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call autotest_helper_fnc_fakeEffects;
*
* Public: No
*/

storm_core_classCache = createHashMap;
autotest_calls = [];

private _fnc_add = {
    params ["_root", "_name", "_values"];
    private _class = createHashMapFromArray _values;
    _class set ["classname", _name];
    storm_core_classCache set [toLowerANSI format ["%1/%2", _root, _name], _class];
};

{
    private _runOn = _x;
    private _effect = "autotest_" + _runOn;
    private _values = [ ["runon", _runOn], ["slot", ""], ["property", _effect], ["stackable", 1] ];

    {
        private _function = format ["%1_fnc_%2", _effect, _x];
        missionNamespace setVariable [_function, compile format ["autotest_calls pushBack ['%1', _this, CBA_missionTime];", _x]];
        _values pushBack [_x, _function];
    } forEach ["onapply", "onupdate", "onremove"];

    ["CfgStorm_Effects", _effect, _values] call _fnc_add;
    ([] call storm_core_fnc_getProperties) set [_effect, _effect];
} forEach ["server", "client", "all", "nobody"];

{
    _x params ["_name", "_effect", ["_slot", ""]];
    ["CfgStorm_EffectPresets", _name, [ ["scope", 2], ["effect", _effect], ["slot", _slot] ]] call _fnc_add;
} forEach [
    ["client_A",    "autotest_client"                 ],
    ["client_B",    "autotest_client"                 ],
    ["client_C",    "autotest_client"                 ],
    ["all_A",       "autotest_all"                    ],
    ["nobody_A",    "autotest_nobody"                 ],
    ["server_Excl1", "autotest_server", "autotest_excl"],
    ["server_Excl2", "autotest_server", "autotest_excl"],
    ["client_Excl",  "autotest_client", "autotest_excl"]
];

{
    _x params ["_name", "_groups", ["_modifiers", []]];
    private _values = [ ["scope", 2], ["displayname", ""] ];
    // the real effects that every storm uses, like the birds, stay out: a fake storm has the fake effects only
    { _values pushBack [toLowerANSI getText (_x >> "property"), ""] } forEach ("getNumber (_x >> 'inEveryStorm') isEqualTo 1" configClasses (configFile >> "CfgStorm_Effects"));
    {
        _x params ["_effect", "_presets", "_coef"];
        _values append [ [_effect, _presets], [_effect + "_coef", _coef] ];
    } forEach _groups;
    _values pushBack ["modifiers", createHashMapFromArray (_modifiers apply {
        _x params ["_modifier", "_changes"];
        [toLowerANSI _modifier, createHashMapFromArray ([ ["classname", _modifier], ["index", _modifiers find _x], ["displayname", "Fake " + _modifier] ] + _changes)]
    })];
    ["CfgStorms", _name, _values] call _fnc_add;
} forEach [
    ["fake_Sand", [
        ["autotest_client", ["client_A", "client_B"], 1  ],
        ["autotest_server", ["server_Excl1"],         0.5],
        ["autotest_all",    ["all_A"],                1  ],
        ["autotest_nobody", ["nobody_A"],             1  ]
    ], [
        ["Full",  [ ["autotest_server_coef", 1] ]],
        ["NoAll", [ ["autotest_all", []] ]]
    ]],
    ["fake_Snow", [
        ["autotest_client", ["client_B", "client_C"], 1  ],
        ["autotest_server", ["server_Excl2"],         1  ]
    ]],
    // the exclusive slot goes to another effect
    ["fake_Other", [
        ["autotest_client", ["client_Excl"],          1  ]
    ]],
    ["fake_Empty", []]
];
