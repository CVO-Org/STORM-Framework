/*
* Author: Zorn
* The effect "interference": the compass is disturbed as strongly as the storm, and normal afterwards.
* The game can't return what the needle does. So this checks the values that were set, the look has to be seen.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["interference"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// [angle, shortest pause, longest pause], or [] for a normal compass
autotest_helper_fnc_compass = { missionNamespace getVariable ["storm_sfx_interference_compass", []] };

autotest_helper_fnc_checkCompass = {
    params ["_name", "_expected"];
    private _got = call autotest_helper_fnc_compass;
    private _same = count _got isEqualTo count _expected;
    if ( _same ) then { { if ( abs (_x - (_expected select _forEachIndex)) > 0.01 ) then { _same = false } } forEach _got };
    [_name, _same, format ["got %1, expected %2", _got, _expected]] call autotest_fnc_check;
};

[
    ["Set up", {
        storm_core_classCache = createHashMap;
        {
            storm_core_classCache set ["cfgstorm_presets/interference_" + toLowerANSI _x, createHashMapFromArray [
                ["classname", "interference_" + _x], ["scope", 2], ["displayname", ""],
                ["interference", createHashMapFromArray [ ["presets", ["storm_sfx_interference_" + _x]], ["coef", 1] ]]
            ]];
        } forEach ["Light", "Heavy", "Bare"];
        // like a class in a mission that doesn't inherit from the base class
        storm_core_classCache set ["cfgstorm_effectpresets/storm_sfx_interference_bare", createHashMapFromArray [
            ["classname", "storm_sfx_interference_Bare"], ["scope", 2], ["effect", "interference"]
        ]];

        ["the setting is on by default", storm_sfx_interference_set_compass, true] call autotest_fnc_checkEqual;
        ["normal compass", []] call autotest_helper_fnc_checkCompass;
    }],

    ["The compass follows the intensity", {
        ["interference_Heavy", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        ["half", [90, 0.5, 2]] call autotest_helper_fnc_checkCompass;

        ["interference_Heavy", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["not changed again right away, so that the needle can move", [90, 0.5, 2]] call autotest_helper_fnc_checkCompass;
        // two of the longest pauses after the last command
        uiSleep 4.5;
        ["full", [180, 0.5, 2]] call autotest_helper_fnc_checkCompass;

        ["interference_Light", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["another preset", [25, 2, 6]] call autotest_helper_fnc_checkCompass;
    }],

    ["The setting turns it off during a storm", {
        storm_sfx_interference_set_compass = false;
        uiSleep 1.5;
        ["off", []] call autotest_helper_fnc_checkCompass;
        storm_sfx_interference_set_compass = true;
        uiSleep 1.5;
        ["on again", [25, 2, 6]] call autotest_helper_fnc_checkCompass;
    }],

    ["A preset without values changes nothing", {
        ["interference_Bare", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["normal compass", []] call autotest_helper_fnc_checkCompass;
    }],

    ["Normal after the storm", {
        ["interference_Heavy", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["condition: disturbed", [180, 0.5, 2]] call autotest_helper_fnc_checkCompass;

        [2] call storm_core_fnc_stop;
        [5] call autotest_helper_fnc_checkClean;
        ["normal compass", []] call autotest_helper_fnc_checkCompass;
        ["no preset left", isNil "storm_sfx_interference_preset" && { isNil "storm_sfx_interference_compassTime" }] call autotest_fnc_check;
        storm_core_classCache = nil;
    }]
]
