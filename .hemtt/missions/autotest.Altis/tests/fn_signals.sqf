/*
* Author: Zorn
* Signals of core: values of the world that effect presets follow, and the rule that the stronger one of storm and signal counts.
* What the effects do with it is in their own suites.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["signals"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["The value of a signal", {
        isNil { ["the wind is the one of the game", ["wind"] call storm_core_fnc_getSignal, vectorMagnitude wind] call autotest_fnc_checkEqual };
        isNil { ["not case-sensitive", ["WIND"] call storm_core_fnc_getSignal, vectorMagnitude wind] call autotest_fnc_checkEqual };
        ["an unknown one is 0", ["autotest"] call storm_core_fnc_getSignal, 0] call autotest_fnc_checkEqual;
        storm_core_signals deleteAt "autotest";

        [12] call autotest_helper_fnc_windSignal;
        ["the tests can set it", ["wind"] call storm_core_fnc_getSignal, 12] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_windSignal;
        isNil { ["and give it back", ["wind"] call storm_core_fnc_getSignal, vectorMagnitude wind] call autotest_fnc_checkEqual };
    }],

    ["How strong a signal makes a preset", {
        private _preset = createHashMapFromArray [["signal", "wind"], ["signalmin", 4], ["signalmax", 12]];
        {
            _x params ["_speed", "_expected"];
            [format ["%1 m/s", _speed], [_preset, _speed] call storm_core_fnc_getSignalIntensity, _expected] call autotest_fnc_checkEqual;
        } forEach [ [0, 0], [4, 0], [8, 0.5], [12, 1], [30, 1] ];

        [6] call autotest_helper_fnc_windSignal;
        ["without a value: the one right now", [_preset] call storm_core_fnc_getSignalIntensity, 0.25] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_windSignal;

        _preset set ["signalmax", 4];
        ["no range: nothing up to it", [_preset, 4] call storm_core_fnc_getSignalIntensity, 0] call autotest_fnc_checkEqual;
        ["no range: all of it above", [_preset, 4.1] call storm_core_fnc_getSignalIntensity, 1] call autotest_fnc_checkEqual;

        ["no signal: nothing holds it back", [createHashMap, 0] call storm_core_fnc_getSignalIntensity, 1] call autotest_fnc_checkEqual;
        ["an empty one is none", [createHashMapFromArray [["signal", ""]], 0] call storm_core_fnc_getSignalIntensity, 1] call autotest_fnc_checkEqual;

        private _wrong = [];
        {
            private _values = ["CfgStorm_EffectPresets", configName _x] call storm_core_fnc_loadClass;
            private _signal = _values getOrDefault ["signal", ""];
            if ( _signal isEqualTo "" ) then { continue };
            if ( !(_signal in storm_core_signals) || { (_values get "signalmin") >= (_values get "signalmax") } ) then { _wrong pushBack configName _x };
        } forEach ("getNumber (_x >> 'scope') == 2" configClasses (configFile >> "CfgStorm_EffectPresets"));
        ["every preset with a signal has one that exists, and a range", _wrong, []] call autotest_fnc_checkEqual;
    }],

    ["The wind of every storm is enough for its effects", {
        private _wrong = [];
        {
            private _storm = configName _x;
            private _slots = [_storm] call storm_core_fnc_getStormSlots;
            private _weather = ["CfgStorm_EffectPresets", (_slots getOrDefault ["weather", ["", ""]]) select 1] call storm_core_fnc_loadClass;
            private _wind = _weather getOrDefault ["wind", ""];
            // the storm leaves the wind alone
            if ( _wind isEqualTo "" ) then { continue };
            {
                private _values = ["CfgStorm_EffectPresets", _y select 1] call storm_core_fnc_loadClass;
                if ( [_values, _wind] call storm_core_fnc_getSignalIntensity <= 0 ) then { _wrong pushBack [_storm, _y select 1] };
            } forEach _slots;
        } forEach ("getNumber (_x >> 'scope') == 2" configClasses (configFile >> "CfgStorms"));
        ["no effect is in a storm for nothing", _wrong, []] call autotest_fnc_checkEqual;
        ["the leaves of the monsoon come down with the rain", [["CfgStorm_EffectPresets", (["Monsoon"] call storm_core_fnc_getStormSlots) get "leaves" select 1] call storm_core_fnc_loadClass, 0] call storm_core_fnc_getSignalIntensity, 1] call autotest_fnc_checkEqual;
    }],

    ["The stronger one counts", {
        private _weak   = ["weak",   createHashMapFromArray [["amount", 2]], 1];
        private _strong = ["strong", createHashMapFromArray [["amount", 10]], 0.5];
        private _windy  = ["windy",  createHashMapFromArray [["amount", 8], ["signal", "wind"], ["signalmin", 0], ["signalmax", 10]]];
        private _fnc_name = { (_this call storm_core_fnc_getSource) param [0, ""] };

        ["nothing wants the effect", [[], "amount"] call storm_core_fnc_getSource, []] call autotest_fnc_checkEqual;
        ["a storm alone", [[_weak], "amount"] call storm_core_fnc_getSource, _weak] call autotest_fnc_checkEqual;
        ["amount times intensity counts", [[_weak, _strong], "amount"] call _fnc_name, "strong"] call autotest_fnc_checkEqual;

        [5] call autotest_helper_fnc_windSignal;
        ["the signal alone", [[], "amount", _windy] call storm_core_fnc_getSource, _windy + [0.5]] call autotest_fnc_checkEqual;
        ["the storm is stronger", [[_strong], "amount", _windy] call _fnc_name, "strong"] call autotest_fnc_checkEqual;
        ["the signal is stronger", [[_weak], "amount", _windy] call _fnc_name, "windy"] call autotest_fnc_checkEqual;
        [0] call autotest_helper_fnc_windSignal;
        ["without wind only the storm is left", [[_weak], "amount", _windy] call _fnc_name, "weak"] call autotest_fnc_checkEqual;
        ["no storm, no wind: nothing", [[], "amount", _windy] call storm_core_fnc_getSource, []] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_windSignal;

        ["a preset without a signal never runs in the background", [[], "amount", ["still", createHashMapFromArray [["amount", 8]]]] call storm_core_fnc_getSource, []] call autotest_fnc_checkEqual;
    }],

    ["A preset with a signal in a storm", {
        // the eye irritation shows the intensity that core hands to an effect
        if ( isNil "storm_core_classCache" ) then { storm_core_classCache = createHashMap };
        {
            _x params ["_name", "_preset"];
            storm_core_classCache set ["cfgstorms/autotest_" + _name, createHashMapFromArray [
                ["classname", "autotest_" + _name], ["scope", 2], ["displayname", ""], ["blink", _preset]
            ]];
        } forEach [["wind", "storm_sfx_blink_Wind"], ["sand", "storm_sfx_blink_Sand"]];
        private _fnc_intensity = { ((missionNamespace getVariable ["storm_sfx_blink_slots", createHashMap]) getOrDefault ["blink", ["", createHashMap, -1]]) select 2 };
        private _fnc_is = { params ["_expected", "_fnc_intensity"]; abs ((call _fnc_intensity) - _expected) < 0.01 };

        // 6 to 15 m/s
        [10.5] call autotest_helper_fnc_windSignal;
        ["autotest_wind", 0, 1] call storm_core_fnc_request;
        ["half the wind, half the effect", [_fnc_is, 4, [0.5, _fnc_intensity]] call autotest_fnc_waitFor, call _fnc_intensity] call autotest_fnc_check;
        [30] call autotest_helper_fnc_windSignal;
        ["it follows the wind", [_fnc_is, 4, [1, _fnc_intensity]] call autotest_fnc_waitFor, call _fnc_intensity] call autotest_fnc_check;
        ["autotest_wind", 0, 0.3] call storm_core_fnc_request;
        ["but never stronger than the storm", [_fnc_is, 4, [0.3, _fnc_intensity]] call autotest_fnc_waitFor, call _fnc_intensity] call autotest_fnc_check;
        [0] call autotest_helper_fnc_windSignal;
        ["no wind, nothing", [_fnc_is, 4, [0, _fnc_intensity]] call autotest_fnc_waitFor, call _fnc_intensity] call autotest_fnc_check;

        ["autotest_sand", 0, 0.8] call storm_core_fnc_request;
        ["a preset without a signal only follows the storm", [_fnc_is, 4, [0.8, _fnc_intensity]] call autotest_fnc_waitFor, call _fnc_intensity] call autotest_fnc_check;

        [] call autotest_helper_fnc_windSignal;
        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        // the eyes recover within seconds
        [{ isNil "storm_sfx_blink_irritation" }, 20] call autotest_fnc_waitFor;
        storm_core_classCache = nil;
    }, 60]
]
