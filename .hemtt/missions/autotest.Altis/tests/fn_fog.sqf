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

// how far one can see on the ground of the players, in metres
autotest_fog_sight = { [[] call storm_fx_weather_fnc_getPlayerAltitude] call storm_core_fnc_getVisibility };

// samples the sight for some seconds: [shortest, longest, biggest change of 1 / sight per second]
autotest_fog_sample = {
    params ["_seconds"];
    private _shortest = 1e6;
    private _longest = 0;
    private _step = 0;
    private _last = 1 / call autotest_fog_sight;
    private _lastTime = CBA_missionTime;
    private _end = CBA_missionTime + _seconds;
    while { CBA_missionTime < _end } do {
        uiSleep 0.25;
        private _sight = call autotest_fog_sight;
        _shortest = _shortest min _sight;
        _longest = _longest max _sight;
        _step = _step max (abs (1 / _sight - _last) / ((CBA_missionTime - _lastTime) max 0.1));
        _last = 1 / _sight;
        _lastTime = CBA_missionTime;
    };
    [_shortest, _longest, _step]
};

[
    ["How far one can see", {
        // Altis, Stratis, VR ...: fogBeta0Max 0.05. The dynamic fog of a sandstorm lets one see about 13 m
        ["condition: a terrain with normal fog", getNumber (configFile >> "CfgWorlds" >> worldName >> "fogBeta0Max"), 0.05] call autotest_fnc_checkEqual;
        {
            _x params ["_fog", "_altitude", "_expected"];
            private _got = [_altitude, _fog] call storm_core_fnc_getVisibility;
            [format ["fog %1 at %2 m: about %3 m", _fog, _altitude, _expected], abs (_got - _expected) < 0.05 * _expected, _got] call autotest_fnc_check;
        } forEach [
            [[0, 0, 0], 0, 20000], [[1, 0, 0], 0, 16], [[0.7, 0, 0], 100, 55.5], [[0.4, 0.0157, 180], 0, 12.9], [[0.4, 0.0157, 180], 180, 217]
        ];

        if ( isClass (configFile >> "CfgWorlds" >> "Enoch") ) then {
            ["on Livonia the same fog lets one see much further", round ([0, [1, 0, 0], "Enoch"] call storm_core_fnc_getVisibility), 200] call autotest_fnc_checkEqual;
        };
    }],

    ["Fog for a sight in metres", {
        private _worlds = ["Altis", "Enoch"] select { isClass (configFile >> "CfgWorlds" >> _x) };
        {
            private _world = _x;
            {
                _x params ["_sight", "_decay"];
                private _fog = [_sight, _decay, 100, _world] call storm_core_fnc_getFogParams;
                private _got = [100, _fog, _world] call storm_core_fnc_getVisibility;
                [format ["%1: %2 m, decay %3", _world, _sight, _decay], abs (_got - _sight) < 0.01 * _sight, format ["%1 m with %2", _got, _fog]] call autotest_fnc_check;
                ["the value is possible in multiplayer", (_fog select 0) >= 0 && { (_fog select 0) <= 1 }, _fog] call autotest_fnc_check;
            } forEach [[0.5, 0], [5, 0.0157], [13, 0.0157], [55, 0], [55, 0.0393], [350, 0], [5000, 0]];
        } forEach _worlds;

        ["no fog", [20000, 0.0157, 100] call storm_core_fnc_getFogParams, [0, 0.0157, 100]] call autotest_fnc_checkEqual;
        // on Altis, the simple fog reaches 16 m
        ["a sight that needs no decay gets none", ([25, 0, 100, "Altis"] call storm_core_fnc_getFogParams) select 1, 0] call autotest_fnc_checkEqual;
        ["a shorter one gets the lowest", ([5, 0, 100, "Altis"] call storm_core_fnc_getFogParams) select 1, 0.0078] call autotest_fnc_checkEqual;
    }],

    ["Sight between two others", {
        {
            _x params ["_name", "_from", "_to", "_part", "_expected"];
            private _got = [_from, _to, _part] call storm_fx_weather_fnc_mixVisibility;
            [_name, abs (_got - _expected) < 0.01 * _expected, format ["got %1, expected %2", _got, _expected]] call autotest_fnc_check;
        } forEach [
            ["part 0",                          20000, 13,    0,   20000],
            ["part 1",                          20000, 13,    1,   13   ],
            ["halfway from clear air to 13 m",  20000, 13,    0.5, 88.4 ],
            ["halfway back",                    13,    20000, 0.5, 88.4 ],
            ["by the same share in fog",        200,   50,    0.5, 100  ],
            ["thin fog",                        20000, 1000,  0.5, 2000 ],
            ["no fog at all",                   20000, 20000, 0.5, 20000]
        ];

        // the whole way: always a shorter sight, without a jump
        private _last = 20000;
        private _wrong = [];
        for "_part" from 0.02 to 1 step 0.02 do {
            private _sight = [20000, 13, _part] call storm_fx_weather_fnc_mixVisibility;
            if ( _sight >= _last || { _part > 0.2 && { _sight < 0.8 * _last } } ) then { _wrong pushBack [_part, _last, _sight] };
            _last = _sight;
        };
        ["it gets shorter evenly", _wrong, []] call autotest_fnc_checkEqual;

        ["decays that clients can get", [ln 2 / 44, ln 2 / 18, 0, -0.0157] apply { [_x] call storm_fx_weather_fnc_getDecay }, [0.0157, 0.0393, 0, -0.0157]] call autotest_fnc_checkEqual;
    }],

    ["Presets", {
        {
            _x params ["_name", "_viewDistance", "_halfHeight"];
            private _preset = ["CfgStorm_EffectPresets", _name] call storm_core_fnc_getPreset;
            [_name, ["viewdistance", "halfheight", "altitude"] apply { _preset get _x }, [_viewDistance, _halfHeight, ""]] call autotest_fnc_checkEqual;
        } forEach [["storm_fx_weather_fog", 1000, 0], ["fogtest_fx_55", 55, 0], ["fogtest_fx_13", 13, 44]];
        private _altitude = [] call storm_fx_weather_fnc_getPlayerAltitude;
        ["altitude of the player", abs (_altitude - getTerrainHeightASL getPosASL player) < 0.1, _altitude] call autotest_fnc_check;

        // who counts is tested in the suite "placement". In one go, so nothing can stop the test while the player is hidden
        private _hidden = 0;
        isNil {
            player hideObjectGlobal true;
            _hidden = [] call storm_fx_weather_fnc_getPlayerAltitude;
            player hideObjectGlobal false;
        };
        ["the shared rule: a hidden player doesn't count", _hidden, -1] call autotest_fnc_checkEqual;
        ["and counts again afterwards", [] call storm_fx_weather_fnc_getPlayerAltitude, _altitude] call autotest_fnc_checkEqual;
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
        private _altitude = [] call storm_fx_weather_fnc_getPlayerAltitude;
        private _expectedHalf = [[_altitude, _before] call storm_core_fnc_getVisibility, 13, 0.5] call storm_fx_weather_fnc_mixVisibility;
        private _half = call autotest_fog_sight;
        ["halfway", abs (_half - _expectedHalf) < 0.25 * _expectedHalf, format ["%1 m, expected %2 m", _half, _expectedHalf]] call autotest_fnc_check;
        // the fog lands within about 9 s after the end of the transition
        uiSleep 20;
        private _expected = [13, 0.0157, _altitude] call storm_core_fnc_getFogParams;
        ["at the target", fogParams, _expected] call autotest_fog_same;

        setAccTime 4;
        ([300] call autotest_fog_sample) params ["_shortest", "_longest"];
        setAccTime 1;
        ["holds for 5 minutes", _shortest > 12.5 && { _longest < 13.5 }, format ["between %1 and %2 m", _shortest, _longest]] call autotest_fnc_check;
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
        // evenly, it is at most 0.006 per second, on the way from 13 m to 55 m. A jump counts four times as much, because the samples are 0.25 s apart
        ["no jump", (_step1 max _step2) < 0.015, format ["biggest change per second %1 and %2", _step1, _step2]] call autotest_fnc_check;
        ["the baseline stays", storm_fx_weather_fogBaseline, _baseline] call autotest_fnc_checkEqual;

        private _before = [[] call storm_fx_weather_fnc_getPlayerAltitude, _baseline] call storm_core_fnc_getVisibility;
        private _expected = [_before, 13, 0.5] call storm_fx_weather_fnc_mixVisibility;
        private _sight = call autotest_fog_sight;
        ["half intensity", abs (_sight - _expected) < 0.05 * _expected, format ["%1 m, expected %2 m", _sight, _expected]] call autotest_fnc_check;
    }, 60],

    ["After the storm the fog is as before", {
        private _forecast = overcastForecast;
        [20] call storm_core_fnc_stop;
        ([19] call autotest_fog_sample) params ["", "", "_step"];
        [6] call autotest_helper_fnc_checkClean;
        ["no jump", _step < 0.004, _step] call autotest_fnc_check;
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
        private _expected = [55, 0, [] call storm_fx_weather_fnc_getPlayerAltitude] call storm_core_fnc_getFogParams;
        ["fog at once", fogParams, _expected] call autotest_fog_same;
        uiSleep 10;
        ["it stays", fogParams, _expected] call autotest_fog_same;
        [0] call storm_core_fnc_stop;
        uiSleep 2;
        ["fog of the mission at once", fogParams, BEFORE] call autotest_fog_same;
        [] call autotest_helper_fnc_checkClean;
    }, 30],

    ["Fixed altitude: fog in a valley", {
        private _altitude = [] call storm_fx_weather_fnc_getPlayerAltitude;
        // 55 m of sight 88 m below the players: half as dense every 44 m, so they see four times as far
        ["autotest_fog_valley", "fogtest_fx_13", createHashMapFromArray [["viewDistance", 55], ["altitude", _altitude - 88]]] call storm_core_fnc_addEffectPreset;
        ["autotest_fog_valleyStorm", "fogtest_Static", createHashMapFromArray [["fog", "autotest_fog_valley"]]] call storm_core_fnc_addStorm;
        ["autotest_fog_valleyStorm", 0, 1] call storm_core_fnc_request;
        uiSleep 2;
        private _sight = call autotest_fog_sight;
        ["at the players", abs (_sight - 220) < 10, _sight] call autotest_fnc_check;
        _sight = [_altitude - 88] call storm_core_fnc_getVisibility;
        ["in the valley", abs (_sight - 55) < 3, _sight] call autotest_fnc_check;
        [0] call storm_core_fnc_stop;
        uiSleep 2;
        ["fog of the mission", fogParams, BEFORE] call autotest_fog_same;
        storm_core_addedPresets = nil;
        storm_core_addedStorms = nil;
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
