/*
* Author: Zorn
* The temperature of the weather effect, with ACE's weather simulation. ACE 3.21.3 and 3.21.4 lose the temperature once a change has
* finished (WEATHER-ENGINE.md), so every test also checks that it never gets lost.
* ACE updates the temperature once per interval. The suite does that itself every second, because this PC may have another interval.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["temperature"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

autotest_temp_samples = [];

// the shift in ACE right now. 999 if it is lost
autotest_temp_shift = { missionNamespace getVariable ["ace_weather_temperatureShiftAPI", 999] };

// checks all samples since the last call: nothing lost and no jump
autotest_temp_check = {
    params ["_maxStep"];
    private _samples = +autotest_temp_samples;
    autotest_temp_samples = [];

    private _lost = { 999 in _x } count _samples;
    ["temperature and humidity are never lost", _lost isEqualTo 0 && { count _samples > 2 }, format ["%1 of %2 updates", _lost, count _samples]] call autotest_fnc_check;

    private _step = 0;
    for "_i" from 1 to (count _samples - 1) do { _step = _step max abs ((_samples select _i select 0) - (_samples select (_i - 1) select 0)) };
    ["no jump", _step <= _maxStep, format ["biggest step %1, allowed %2", _step, _maxStep]] call autotest_fnc_check;
    [format ["shift: %1", _samples apply { round ((_x select 0) * 10) / 10 }]] call autotest_fnc_log;
};

[
    ["Limits", {
        {
            _x params ["_what", "_values", "_intensity", "_natural", "_expected"];
            private _got = [createHashMapFromArray _values, _intensity, _natural] call storm_fx_weather_fnc_getTemperatureShift;
            [_what, abs (_got - _expected) < 0.001, [_got, _expected]] call autotest_fnc_check;
        } forEach [
            ["only a change",                       [["temperature", -15]],                                           1,   [26], -15],
            ["half of it at half the intensity",    [["temperature", -15]],                                           0.5, [26], -7.5],
            ["at most -2: colder than the change",  [["temperature", -15], ["temperaturemax", -2]],                   1,   [26], -28],
            ["the limit counts fully in weak snow", [["temperature", -15], ["temperaturemax", -2]],                   0.2, [26], -28],
            ["in winter only the change counts",    [["temperature", -15], ["temperaturemax", -2]],                   1,   [-5], -15],
            ["at least 32",                         [["temperature", 12], ["temperaturemin", 32]],                    1,   [10], 22],
            ["a fixed temperature",                 [["temperaturemax", 5], ["temperaturemin", 5]],                   1,   [26], -21],
            ["nothing without a storm",             [["temperature", -15], ["temperaturemax", -2]],                   0,   [26], 0],
            ["without ACE only the change",         [["temperature", -15], ["temperaturemax", -2]],                   1,   [],   -15]
        ];

        ["condition: no change is left of an earlier storm", [{ isNil "storm_fx_weather_temperature" }, 15] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _natural = [] call storm_fx_weather_fnc_getNaturalTemperature;
        ["the temperature without a storm is that of ACE", _natural, [ace_weather_currentTemperature]] call autotest_fnc_checkEqual;

        // snow falls on Altis in summer
        ["weathertest_Limit", 5, 0.5] call storm_core_fnc_request;
        uiSleep 8;
        [] call ace_weather_fnc_updateTemperature;
        ["at most -2 degrees", abs (ace_weather_currentTemperature + 2) < 1, ace_weather_currentTemperature] call autotest_fnc_check;
        private _now = [] call storm_fx_weather_fnc_getNaturalTemperature;
        ["without the storm it would be as warm as before", abs ((_now select 0) - (_natural select 0)) < 4.5, [_now, _natural]] call autotest_fnc_check;

        // it gets warmer on its own: the next check finds it
        private _shift = (storm_fx_weather_transition get "target") get "temperature";
        isNil {
            (storm_fx_weather_transition get "target") set ["temperature", _shift + 5];
            storm_fx_weather_transition set ["temperatureCheck", 0];
        };
        uiSleep 2;
        ["a long storm keeps to the limit", abs (((storm_fx_weather_transition get "target") get "temperature") - _shift) < 1.5, [(storm_fx_weather_transition get "target") get "temperature", _shift]] call autotest_fnc_check;
        [0] call storm_core_fnc_stop;
        uiSleep 8;
        [] call autotest_helper_fnc_checkClean;
    }, 60],

    ["Change and hold", {
        ["ACE's weather simulation is on", ace_weather_enabled] call autotest_fnc_check;
        autotest_temp_handle = [{
            [] call ace_weather_fnc_updateTemperature;
            [] call ace_weather_fnc_updateHumidity;
            autotest_temp_samples pushBack (["ace_weather_temperatureShiftAPI", "ace_weather_currentTemperature", "ace_weather_currentHumidity"] apply { missionNamespace getVariable [_x, 999] });
        }, 1] call CBA_fnc_addPerFrameHandler;
        uiSleep 2;
        private _before = ace_weather_currentTemperature;

        ["weathertest_Cold", 10, 1] call storm_core_fnc_request;
        uiSleep 5.5;
        private _half = call autotest_temp_shift;
        ["halfway", _half < -4 && { _half > -11 }, _half] call autotest_fnc_check;
        uiSleep 7;
        ["at the target", abs ((call autotest_temp_shift) + 15) < 0.1, call autotest_temp_shift] call autotest_fnc_check;
        ["temperature of ACE", abs (ace_weather_currentTemperature - _before + 15) < 1, format ["%1, before %2", ace_weather_currentTemperature, _before]] call autotest_fnc_check;

        // much longer than the change, over many updates
        uiSleep 30;
        ["holds", abs ((call autotest_temp_shift) + 15) < 0.1, call autotest_temp_shift] call autotest_fnc_check;
        [3] call autotest_temp_check;
    }, 70],

    ["Other preset and other intensity in the middle of a change", {
        ["weathertest_Warm", 10, 1] call storm_core_fnc_request;
        uiSleep 5;
        ["weathertest_Cold", 10, 0.5] call storm_core_fnc_request;
        uiSleep 13;
        ["half of the preset", abs ((call autotest_temp_shift) + 7.5) < 0.1, call autotest_temp_shift] call autotest_fnc_check;
        [5] call autotest_temp_check;
    }, 40],

    ["Back to normal after the storm", {
        [10] call storm_core_fnc_stop;
        [14] call autotest_helper_fnc_checkClean;
        // the next update
        uiSleep 2;
        ["no shift", abs (call autotest_temp_shift) < 0.1, call autotest_temp_shift] call autotest_fnc_check;
        ["nothing left", isNil "storm_fx_weather_temperature"] call autotest_fnc_check;
        uiSleep 10;
        ["still no shift", abs (call autotest_temp_shift) < 0.1, call autotest_temp_shift] call autotest_fnc_check;
        [2] call autotest_temp_check;
    }, 50],

    ["Duration 0", {
        ["weathertest_Cold", 0, 1] call storm_core_fnc_request;
        uiSleep 8;
        ["cold after some seconds", abs ((call autotest_temp_shift) + 15) < 0.1, call autotest_temp_shift] call autotest_fnc_check;
        [0] call storm_core_fnc_stop;
        uiSleep 8;
        ["normal after some seconds", abs (call autotest_temp_shift) < 0.1, call autotest_temp_shift] call autotest_fnc_check;
        // 15 degrees in 5 seconds
        [5] call autotest_temp_check;
    }, 40],

    ["Several storms in a row", {
        for "_i" from 1 to 3 do {
            ["weathertest_Cold", 2, 1] call storm_core_fnc_request;
            uiSleep 4;
            [2] call storm_core_fnc_stop;
            [{ isNil "storm_core_state" }, 6] call autotest_fnc_waitFor;
        };
        uiSleep 8;
        ["no shift", abs (call autotest_temp_shift) < 0.1, call autotest_temp_shift] call autotest_fnc_check;
        [5] call autotest_temp_check;
    }, 60],

    ["A preset without temperature takes it back", {
        ["weathertest_Cold", 3, 1] call storm_core_fnc_request;
        uiSleep 8;
        ["weathertest_OnlyWaves", 5, 1] call storm_core_fnc_request;
        uiSleep 9;
        ["no shift", abs (call autotest_temp_shift) < 0.1, call autotest_temp_shift] call autotest_fnc_check;
        [0] call storm_core_fnc_stop;
        uiSleep 2;
        [5] call autotest_temp_check;
    }, 40],

    ["A running change of another mod is added", {
        [-5, 60, "autotest_other"] call ace_weather_fnc_setTemperatureShift;
        ["weathertest_Cold", 2, 1] call storm_core_fnc_request;
        uiSleep 10;
        (ace_weather_temperatureShiftAPIinProgress get "autotest_other") params ["_start", "_end"];
        private _other = linearConversion [_start, _end, CBA_missionTime, 0, -5, true];
        ["both together", abs ((call autotest_temp_shift) + 15 - _other) < 0.3, format ["%1, the other one %2", call autotest_temp_shift, _other]] call autotest_fnc_check;

        // it must not finish, see above
        ace_weather_temperatureShiftAPIinProgress deleteAt "autotest_other";
        [5] call storm_core_fnc_stop;
        uiSleep 9;
        ["no shift", abs (call autotest_temp_shift) < 0.1, call autotest_temp_shift] call autotest_fnc_check;
        [5] call autotest_temp_check;

        [autotest_temp_handle] call CBA_fnc_removePerFrameHandler;
        [] call autotest_helper_fnc_checkClean;
    }, 50]
]
