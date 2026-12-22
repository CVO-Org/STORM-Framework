/*
* Author: Zorn
* The fog effect: the mix of two fogs, holding a value, following the players, preset changes, the way back, and together with the weather effect.
* How it looks on other terrains can't be tested here, see tools\pictures.ps1 fog.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["fog"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define BEFORE [0.05, 0.02, 20]

// same density, decay and base altitude
autotest_fog_same = {
    params ["_name", "_got", "_expected", ["_tolerance", 0.01]];
    private _ok = abs ((_got select 0) - (_expected select 0)) < _tolerance
        && { abs ((_got select 1) - (_expected select 1)) < 0.001 }
        && { abs ((_got select 2) - (_expected select 2)) < 5 };
    [_name, _ok, format ["got %1, expected %2", _got, _expected]] call autotest_fnc_check;
};

// samples the density for some seconds: [lowest, highest, biggest change per second]
autotest_fog_sample = {
    params ["_seconds"];
    private _lowest = 10;
    private _highest = -10;
    private _step = 0;
    private _last = fogParams select 0;
    private _lastTime = CBA_missionTime;
    private _end = CBA_missionTime + _seconds;
    while { CBA_missionTime < _end } do {
        uiSleep 0.25;
        private _value = fogParams select 0;
        _lowest = _lowest min _value;
        _highest = _highest max _value;
        _step = _step max (abs (_value - _last) / ((CBA_missionTime - _lastTime) max 0.1));
        _last = _value;
        _lastTime = CBA_missionTime;
    };
    [_lowest, _highest, _step]
};

[
    ["Mix of two fogs", {
        {
            _x params ["_name", "_from", "_to", "_part", "_expected"];
            private _got = [_from, _to, _part] call storm_fx_weather_fnc_mixFog;
            private _ok = abs ((_got select 0) - (_expected select 0)) < 0.001 && { abs ((_got select 1) - (_expected select 1)) < 0.0001 } && { abs ((_got select 2) - (_expected select 2)) < 0.1 };
            [_name, _ok, format ["got %1, expected %2", _got, _expected]] call autotest_fnc_check;
        } forEach [
            ["part 0",                                        [0.1, 0.02, 10], [0.4, 0.013, 900], 0,   [0.1,  0.02,   10 ]],
            ["part 1",                                        [0.1, 0.02, 10], [0.4, 0.013, 900], 1,   [0.4,  0.013,  900]],
            ["no fog before: decay and base at once",         [0,   0.02, 10], [0.4, 0.013, 900], 0.1, [0.04, 0.013,  900]],
            ["no fog at the end: decay and base stay",        [0.4, 0.013, 900], [0, 0.02, 10],   0.9, [0.04, 0.013,  900]],
            ["fog on both sides: the denser one counts more", [0.1, 0.02, 100], [0.3, 0, 500],    0.5, [0.2,  0.005,  400]],
            ["no fog at all",                                 [0,   0.02, 100], [0, 0, 200],      0.5, [0,    0.01,   150]]
        ];
    }],

    ["Presets", {
        private _static = ["CfgStorm_EffectPresets", "storm_fx_weather_fog_Static_70"] call storm_core_fnc_getPreset;
        ["static", [_static get "value", _static get "decay", _static get "dynamic"], [0.7, 0, 0]] call autotest_fnc_checkEqual;
        private _dynamic = ["CfgStorm_EffectPresets", "storm_fx_weather_fog_Dynamic_40"] call storm_core_fnc_getPreset;
        ["dynamic, inherited", [_dynamic get "value", _dynamic get "decay", _dynamic get "base", _dynamic get "dynamic"], [0.4, 0.0157, 180, 1]] call autotest_fnc_checkEqual;
        private _altitude = [] call storm_fx_weather_fnc_getPlayerAltitude;
        ["altitude of the player", abs (_altitude - getTerrainHeightASL getPosASL player) < 0.1, _altitude] call autotest_fnc_check;
    }],

    ["Dynamic fog starts and holds (5 minutes)", {
        params ["_ctx"];
        0 setFog BEFORE;
        uiSleep 2;
        private _before = fogParams;
        ["fog of the mission", _before, BEFORE] call autotest_fog_same;

        ["fogtest_Dynamic", 20, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        ["baseline", storm_fx_weather_fogBaseline, _before] call autotest_fog_same;
        uiSleep 9.5;
        private _half = fogParams;
        ["halfway", abs ((_half select 0) - 0.225) < 0.04, _half] call autotest_fnc_check;
        // the fog lands within about 9 s after the end of the transition
        uiSleep 20;
        private _expected = [0.4, 0.0157, 180 + ([] call storm_fx_weather_fnc_getPlayerAltitude)];
        ["at the target", fogParams, _expected] call autotest_fog_same;

        setAccTime 4;
        ([300] call autotest_fog_sample) params ["_lowest", "_highest"];
        setAccTime 1;
        ["holds for 5 minutes", _lowest > 0.39 && { _highest < 0.41 }, format ["between %1 and %2", _lowest, _highest]] call autotest_fnc_check;
        ["still at the target", fogParams, _expected] call autotest_fog_same;
    }, 150],

    ["Base altitude follows the players slowly", {
        private _ground = [] call storm_fx_weather_fnc_getPlayerAltitude;
        // as if they had come down from a hill
        storm_fx_weather_fog set ["altitude", _ground + 100];
        private _start = CBA_missionTime;
        uiSleep 9;
        private _altitude = storm_fx_weather_fog get "altitude";
        private _moved = _ground + 100 - _altitude;
        ["on the way", _moved > 10 && { _moved < 6 * (CBA_missionTime - _start) + 40 }, format ["%1 m in %2 s", _moved, CBA_missionTime - _start]] call autotest_fnc_check;
        uiSleep 25;
        ["back at the players", abs ((storm_fx_weather_fog get "altitude") - _ground) < 1, storm_fx_weather_fog get "altitude"] call autotest_fnc_check;
    }, 50],

    ["Other preset and other intensity in the middle of a transition", {
        private _baseline = +storm_fx_weather_fogBaseline;
        ["fogtest_Static", 20, 1] call storm_core_fnc_request;
        ([10] call autotest_fog_sample) params ["", "", "_step1"];
        ["fogtest_Dynamic", 20, 0.5] call storm_core_fnc_request;
        ([32] call autotest_fog_sample) params ["", "", "_step2"];
        // evenly, it is 0.015 and 0.016 per second. A jump counts four times as much, because the samples are 0.25 s apart
        ["no jump", (_step1 max _step2) < 0.03, format ["biggest change per second %1 and %2", _step1, _step2]] call autotest_fnc_check;
        ["the baseline stays", storm_fx_weather_fogBaseline, _baseline] call autotest_fnc_checkEqual;

        private _preset = [0.4, 0.0157, 180 + ([] call storm_fx_weather_fnc_getPlayerAltitude)];
        ["half intensity", fogParams, [_baseline, _preset, 0.5] call storm_fx_weather_fnc_mixFog] call autotest_fog_same;
    }, 60],

    ["After the storm the fog is as before", {
        private _forecast = overcastForecast;
        [20] call storm_core_fnc_stop;
        ([19] call autotest_fog_sample) params ["", "", "_step"];
        [6] call autotest_helper_fnc_checkClean;
        ["no jump", _step < 0.06, _step] call autotest_fnc_check;
        uiSleep 1;
        ["fog of the mission", fogParams, BEFORE] call autotest_fog_same;

        setAccTime 4;
        uiSleep 30;
        setAccTime 1;
        ["it stays for the next 2 minutes", fogParams, BEFORE] call autotest_fog_same;
        ["no new forecast for the clouds", abs (overcastForecast - _forecast) < 0.02, format ["%1, before %2", overcastForecast, _forecast]] call autotest_fnc_check;

        private _left = ["fog", "fogBaseline"] select { !isNil { missionNamespace getVariable ("storm_fx_weather_" + _x) } };
        ["nothing left", _left, []] call autotest_fnc_checkEqual;
    }, 80],

    ["Duration 0", {
        ["fogtest_Static", 0, 1] call storm_core_fnc_request;
        uiSleep 2;
        ["fog at once", fogParams, [0.7, 0, 0]] call autotest_fog_same;
        uiSleep 10;
        ["it stays", fogParams, [0.7, 0, 0]] call autotest_fog_same;
        [0] call storm_core_fnc_stop;
        uiSleep 2;
        ["fog of the mission at once", fogParams, BEFORE] call autotest_fog_same;
        [] call autotest_helper_fnc_checkClean;
    }, 30],

    ["Together with the weather effect (4 minutes)", {
        // both use the same timer in the engine
        ["fogtest_Both", 10, 1] call storm_core_fnc_request;
        uiSleep 20;
        private _overcast = overcast;
        private _time = CBA_missionTime;
        private _target = (storm_fx_weather_transition get "target") get "overcast";
        private _baseline = storm_fx_weather_baseline get "overcast";
        private _course = [];
        private _lowest = 1;
        private _highest = 0;

        setAccTime 4;
        for "_i" from 1 to 60 do {
            uiSleep 1;
            _lowest = _lowest min (fogParams select 0);
            _highest = _highest max (fogParams select 0);
            if ( _i mod 10 isEqualTo 0 ) then { _course pushBack format ["%1 s: overcast %2, forecast %3, next %4, fog %5", round (CBA_missionTime - _time), overcast, overcastForecast, nextWeatherChange, fogParams] };
        };
        setAccTime 1;
        { [_x] call autotest_fnc_log } forEach _course;

        ["fog holds", _lowest > 0.69 && { _highest < 0.71 }, format ["between %1 and %2", _lowest, _highest]] call autotest_fnc_check;
        ["clouds still move to the target", abs (overcastForecast - _target) < 0.01, overcastForecast] call autotest_fnc_check;

        // the whole change takes at most an hour without fog, see the weather suite
        private _rate = (overcast - _overcast) / (CBA_missionTime - _time) * 60;
        ["fog doesn't slow down the clouds", overcast > _target - 0.01 || { _rate > 0.9 * (_target - _overcast) / 60 }, format ["%1 per minute, from %2 to %3", _rate, _overcast, overcast]] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        setAccTime 4;
        uiSleep 15;
        setAccTime 1;
        ["clouds are on the way back", abs (overcastForecast - _baseline) < 0.02, format ["%1, before %2", overcastForecast, _baseline]] call autotest_fnc_check;
        ["fog of the mission", fogParams, BEFORE] call autotest_fog_same;
        0 setFog 0;
    }, 130]
]
