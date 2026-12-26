/*
* Author: Zorn
* The weather effect: baseline, formula, rain and snow, wind with ACE, preset changes, the way back and the warnings.
* The mission starts with overcast 0.7, so it can rain at once. What the clouds look like isn't tested here.
* The storms are in cfg_weather_storms.hpp and cfg_weather_effects.hpp. The tests build on each other: some leave the storm running for the next one.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["weather"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// snow of the mission, not the same as that of the storm
#define MISSION_SNOW ["a3\data_f\snowflake4_ca.paa", 4, 0.01, 25, 0.05, 2.5, 0.5, 0.5, 0.07, 0.07, [1, 1, 1, 0.5], 0, 0.2, 0.5, 0.5, true, false]
#define DROP_SPEED (rainParams select 5)

[
    ["Presets and rain parameters", {
        private _snow = ["CfgStorm_EffectPresets", "storm_fx_weather_SnowStorm"] call storm_core_fnc_getPreset;
        private _rainParams = [_snow] call storm_fx_weather_fnc_getRainParams;
        ["17 values", count _rainParams, 17] call autotest_fnc_checkEqual;
        ["texture first", _rainParams select 0, "a3\data_f\snowflake16_ca.paa"] call autotest_fnc_checkEqual;
        ["snow and strong colour are booleans", _rainParams select [15, 2], [true, false]] call autotest_fnc_checkEqual;

        private _calm = [["CfgStorm_EffectPresets", "storm_fx_weather_SnowStorm_Calm"] call storm_core_fnc_getPreset] call storm_fx_weather_fnc_getRainParams;
        ["inherited, one value changed", [_calm select 4, _calm select 5], [_rainParams select 4, 4]] call autotest_fnc_checkEqual;

        private _flakes = [["CfgStorm_EffectPresets", "weathertest_fx_Flakes"] call storm_core_fnc_getPreset] call storm_fx_weather_fnc_getRainParams;
        ["imported in the mission, one value changed", [_flakes select 4, _flakes select 5], [_rainParams select 4, 3]] call autotest_fnc_checkEqual;

        private _rain = [["CfgStorm_EffectPresets", "weathertest_fx_Rain"] call storm_core_fnc_getPreset] call storm_fx_weather_fnc_getRainParams;
        ["empty class: normal rain", [_rain select 1, _rain select 5, _rain select 15], [4, 25, false]] call autotest_fnc_checkEqual;

        private _sand = ["CfgStorm_EffectPresets", "storm_fx_weather_Sandstorm"] call storm_core_fnc_getPreset;
        ["no class: not changed", [_sand] call storm_fx_weather_fnc_getRainParams, ""] call autotest_fnc_checkEqual;
    }],

    ["Formula", {
        private _baseline = createHashMapFromArray [
            ["overcast", 0.5], ["rain", 0.25], ["gusts", 0.5], ["waves", 0], ["lightnings", 1], ["wind", [3, 4, 0]], ["humidity", 0.8]
        ];
        private _preset = createHashMapFromArray [ ["overcast", 1], ["rain", 0.75], ["lightnings", 0], ["wind", 10], ["gusts", ""], ["humidity", 0.25] ];

        {
            _x params ["_name", "_intensity", "_key", "_expected"];
            private _got = ([_preset, _intensity, _baseline] call storm_fx_weather_fnc_getTargets) get _key;
            private _ok = if ( _got isEqualType [] ) then { _got vectorDistance _expected < 0.001 } else { abs (_got - _expected) < 0.001 };
            [_name, _ok, format ["got %1, expected %2", _got, _expected]] call autotest_fnc_check;
        } forEach [
            ["intensity 0 is the baseline",         0,   "overcast",   0.5      ],
            ["intensity 1 is the preset",           1,   "overcast",   1        ],
            ["halfway up",                          0.5, "rain",       0.5      ],
            ["halfway down",                        0.5, "lightnings", 0.5      ],
            ["wind keeps the direction",            1,   "wind",       [6, 8, 0]],
            ["wind halfway",                        0.5, "wind",       [4.5, 6, 0]],
            ["wind at intensity 0",                 0,   "wind",       [3, 4, 0]],
            ["humidity: a weak storm covers the ground too", 0.1, "humidity", 0.25],
            ["humidity at intensity 0",             0,   "humidity",   0.8      ]
        ];

        private _keys = keys ([_preset, 1, _baseline] call storm_fx_weather_fnc_getTargets);
        ["values the preset doesn't set are left out", "waves" in _keys || { "gusts" in _keys }, false] call autotest_fnc_checkEqual;
        private _always = [_preset, 1, _baseline, ["waves"]] call storm_fx_weather_fnc_getTargets;
        ["unless the storm has changed them before: baseline", _always get "waves", 0] call autotest_fnc_checkEqual;
    }],

    ["Snowy mission, snowstorm starts", {
        params ["_ctx"];
        [format ["overcast %1, forecast %2, next change %3 s, wind %4, gusts %5, waves %6, humidity %7", overcast, overcastForecast, nextWeatherChange, wind, gusts, waves, humidity]] call autotest_fnc_log;
        ["enough clouds for this suite", overcast > 0.6, overcast] call autotest_fnc_check;

        // a setting of this PC can win over cba_settings.sqf: start the simulation like ACE does it (XEH_postServerInit.sqf)
        if ( ace_weather_enabled && { !ace_weather_windSimulation } ) then {
            ace_weather_windSimulation = true;
            [] call ace_weather_fnc_initWind;
            [ace_weather_fnc_updateWind, 1] call CBA_fnc_addPerFrameHandler;
            ["ACE's wind simulation is off on this PC, started by the test"] call autotest_fnc_log;
        };
        uiSleep 10;
        ["ACE simulates the wind", ace_weather_enabled && { vectorMagnitude wind > 0 } && { !isNil "ace_weather_next_wind_speed" }, wind] call autotest_fnc_check;

        autotest_weather_mission = [rainParams, rain];
        setRain MISSION_SNOW;
        0 setRain 0.4;
        setHumidity 0.8;
        uiSleep 2;
        _ctx set ["before", [overcast, +wind, rainParams]];

        ["weathertest_Snow", 12, 0.5] call storm_core_fnc_request;
        uiSleep 0.5;
        private _baseline = storm_fx_weather_baseline;
        ["baseline: overcast", abs ((_baseline get "overcast") - overcast) < 0.01, _baseline get "overcast"] call autotest_fnc_check;
        ["baseline: rain", abs ((_baseline get "rain") - 0.4) < 0.1, _baseline get "rain"] call autotest_fnc_check;
        ["baseline: rain parameters", (_baseline get "rainParams") isEqualTo rainParams] call autotest_fnc_check;
        ["ACE's wind is paused", missionNamespace getVariable ["ace_weather_disableWindSimulation", false]] call autotest_fnc_check;

        private _expected = (_baseline get "overcast") + (1 - (_baseline get "overcast")) * 0.5;
        ["clouds move to the target", abs (overcastForecast - _expected) < 0.01, format ["%1, expected %2", overcastForecast, _expected]] call autotest_fnc_check;

        // course of the rain and the moment of the switch
        private _course = [];
        private _switched = -1;
        private _timeStart = storm_fx_weather_transition get "timeStart";
        while { CBA_missionTime < _timeStart + 14 } do {
            private _time = CBA_missionTime - _timeStart;
            if ( _switched < 0 && { DROP_SPEED isEqualTo 6 } ) then { _switched = _time; _ctx set ["rainAtSwitch", rain] };
            _course pushBack [round (_time * 10) / 10, round (rain * 100) / 100];
            uiSleep 0.5;
        };
        [format ["rain: %1", _course]] call autotest_fnc_log;
        ["snow of the storm since halfway", _switched > 5.5 && { _switched < 8 }, _switched] call autotest_fnc_check;
        ["no rain at the switch", (_ctx getOrDefault ["rainAtSwitch", 1]) < 0.05, _ctx get "rainAtSwitch"] call autotest_fnc_check;
        ["rain at its target", abs (rain - 0.7) < 0.1, rain] call autotest_fnc_check;
        ["dry footsteps", abs (humidity - 0.25) < 0.05, humidity] call autotest_fnc_check;
        ["wind loop runs on for the gusts", !isNil "storm_fx_weather_windHandle"] call autotest_fnc_check;
        ["the engine's gusts are off", gusts < 0.01, gusts] call autotest_fnc_check;
        ["wind target", vectorMagnitude ((storm_fx_weather_transition get "target") get "wind") > 3] call autotest_fnc_check;
        ["JIP event for the rain parameters", !isNil { cba_events_eventNamespaceJIP getVariable "storm_fx_weather_rainParams" }] call autotest_fnc_check;
    }, 90],

    ["Other preset and other intensity in the middle of a transition", {
        private _baseline = +storm_fx_weather_baseline;
        ["weathertest_Sand", 9, 1] call storm_core_fnc_request;

        // biggest step between two frames
        autotest_steps = createHashMapFromArray [ ["rain", 0], ["wind", 0], ["waves", 0] ];
        autotest_last = createHashMap;
        private _handle = [{
            {
                private _value = [_x] call storm_fx_weather_fnc_getValue;
                private _old = autotest_last getOrDefault [_x, _value];
                private _step = if ( _value isEqualType [] ) then { _value vectorDistance _old } else { abs (_value - _old) };
                // per second, so a long frame doesn't count as a jump
                autotest_steps set [_x, (autotest_steps get _x) max (_step / (diag_deltaTime max 0.001))];
                autotest_last set [_x, _value];
            } forEach keys autotest_steps;
        }] call CBA_fnc_addPerFrameHandler;

        uiSleep 4;
        private _rain = rain;
        ["weathertest_Rain", 9, 0.8] call storm_core_fnc_request;
        uiSleep 4;
        ["weathertest_Snow", 6, 1] call storm_core_fnc_request;
        uiSleep 8;
        [_handle] call CBA_fnc_removePerFrameHandler;

        [format ["biggest change per second: %1 - rain was %2", autotest_steps, _rain]] call autotest_fnc_log;
        ["rain doesn't jump", (autotest_steps get "rain") < 1.2, autotest_steps get "rain"] call autotest_fnc_check;
        ["wind doesn't jump", (autotest_steps get "wind") < 5, autotest_steps get "wind"] call autotest_fnc_check;
        ["waves don't jump", (autotest_steps get "waves") < 0.5, autotest_steps get "waves"] call autotest_fnc_check;
        ["the baseline stays", storm_fx_weather_baseline, _baseline] call autotest_fnc_checkEqual;
        ["snow of the storm", DROP_SPEED, 6] call autotest_fnc_checkEqual;
        ["full snow", rain > 0.9, rain] call autotest_fnc_check;
        autotest_steps = nil;
        autotest_last = nil;
    }, 60],

    ["Stop: it snows as before", {
        params ["_ctx"];
        (_ctx get "before") params ["_overcast", "", "_rainParams"];

        [9] call storm_core_fnc_stop;
        uiSleep 3;
        ["ACE's wind is still paused", ace_weather_disableWindSimulation, true] call autotest_fnc_checkEqual;
        private _wind = storm_fx_weather_baseline get "wind";
        ["storm has ended", [{ isNil "storm_core_state" }, 12] call autotest_fnc_waitFor] call autotest_fnc_check;

        ["rain parameters of the mission", rainParams, _rainParams] call autotest_fnc_checkEqual;
        ["amount of snow", abs (rain - 0.4) < 0.1, rain] call autotest_fnc_check;
        ["humidity", abs (humidity - 0.8) < 0.05, humidity] call autotest_fnc_check;
        ["clouds move back", abs (overcastForecast - _overcast) < 0.02, format ["%1, before %2", overcastForecast, _overcast]] call autotest_fnc_check;
        ["ACE's wind runs again", missionNamespace getVariable ["ace_weather_disableWindSimulation", false], false] call autotest_fnc_checkEqual;
        [format ["wind %1, baseline %2, ACE's plan: %3 m/s to %4 m/s", wind, _wind, ace_weather_current_wind_speed, ace_weather_next_wind_speed]] call autotest_fnc_log;
        uiSleep 10;
        [format ["wind 10 s later: %1", wind]] call autotest_fnc_log;

        // the baseline stays on purpose until the clouds are back
        private _left = ["transition", "windHandle", "gust", "aceWindDisabled", "localHandle", "localTransition", "baselineOvercast"] select { !isNil { missionNamespace getVariable ("storm_fx_weather_" + _x) } };
        ["nothing left", _left, []] call autotest_fnc_checkEqual;
        ["no JIP event left", isNil { cba_events_eventNamespaceJIP getVariable "storm_fx_weather_rainParams" } && { isNil { cba_events_eventNamespaceJIP getVariable "storm_fx_weather_localValues" } }] call autotest_fnc_check;
        ["no wind loop left", cba_common_perFrameHandlerArray findIf { (_x select 0) isEqualTo storm_fx_weather_fnc_windLoop }, -1] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_checkClean;
    }, 40],

    ["From snow to rain: the ground may get wet", {
        ["weathertest_Snow", 0, 1] call storm_core_fnc_request;
        uiSleep 2;
        private _snow = (storm_fx_weather_transition get "target") getOrDefault ["humidity", -1];
        ["the snow holds the humidity", _snow, 0.25] call autotest_fnc_checkEqual;
        ["weathertest_Rain", 0, 1] call storm_core_fnc_request;
        uiSleep 2;
        ["the rain leaves it to the engine", "humidity" in (storm_fx_weather_transition get "target"), false] call autotest_fnc_checkEqual;
        [0] call storm_core_fnc_stop;
        uiSleep 3;
        [] call autotest_helper_fnc_checkClean;
    }, 20],

    ["Several storms in a row", {
        private _baseline = +storm_fx_weather_baseline;
        {
            [_x, 2, 1] call storm_core_fnc_request;
            uiSleep 4;
            [2] call storm_core_fnc_stop;
            [{ isNil "storm_core_state" }, 6] call autotest_fnc_waitFor;
        } forEach ["weathertest_Snow", "weathertest_Rain", "weathertest_Sand"];
        ["the baseline hasn't moved", storm_fx_weather_baseline, _baseline] call autotest_fnc_checkEqual;
        ["rain parameters", rainParams, _baseline get "rainParams"] call autotest_fnc_checkEqual;

        // clouds on the way back, some minutes after a storm
        private _now = overcast;
        private _fnc_kept = {
            params ["_base", "_end", "_ago"];
            storm_fx_weather_baseline = +_baseline;
            storm_fx_weather_baseline set ["overcast", _base];
            storm_fx_weather_baseline set ["rain", 0.123];
            storm_fx_weather_lastEnd = [CBA_missionTime - _ago, _end];
            (([] call storm_fx_weather_fnc_takeBaseline) get "rain") isEqualTo 0.123
        };
        {
            _x params ["_name", "_arguments", "_expected"];
            [_name, _arguments call _fnc_kept, _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["on the way back: kept",                   [_now - 0.3, _now + 0.1, 1200], true ],
            ["on the way back, upwards: kept",          [_now + 0.2, _now - 0.1, 1200], true ],
            ["back again: new",                         [_now,       _now + 0.1, 1200], false],
            ["somebody else has changed it: new",       [_now - 0.3, _now - 0.1, 1200], false],
            ["right after the storm: kept",             [_now,       _now,       10  ], true ],
            ["after more than an hour: new",            [_now - 0.3, _now + 0.1, 4000], false]
        ];
        storm_fx_weather_baseline = nil;
        storm_fx_weather_lastEnd = nil;
    }, 60],

    ["Duration 0", {
        ["weathertest_Rain", 0, 1] call storm_core_fnc_request;
        uiSleep 3;
        ["rain at once", abs (rain - 0.8) < 0.1, rain] call autotest_fnc_check;
        ["drops instead of flakes", DROP_SPEED, 25] call autotest_fnc_checkEqual;

        private _baseline = storm_fx_weather_baseline;
        [0] call storm_core_fnc_stop;
        uiSleep 2;
        ["flakes again", DROP_SPEED, 2.5] call autotest_fnc_checkEqual;
        ["amount of snow", abs (rain - (_baseline get "rain")) < 0.1, format ["%1, before %2", rain, _baseline get "rain"]] call autotest_fnc_check;
        ["clouds move back", abs (overcastForecast - (_baseline get "overcast")) < 0.02, overcastForecast] call autotest_fnc_check;
        [] call autotest_helper_fnc_checkClean;
    }, 30],

    ["Only wind: the rest isn't touched", {
        private _forecast = overcastForecast;
        ["weathertest_OnlyWind", 2, 1] call storm_core_fnc_request;
        uiSleep 4;
        private _keys = keys (storm_fx_weather_transition get "target");
        _keys sort true;
        ["only wind is changed, and the engine's gusts are off", _keys, ["gusts", "wind"]] call autotest_fnc_checkEqual;
        ["12 seconds between gusts without a value in the preset", storm_fx_weather_transition get "gustPause", 12] call autotest_fnc_checkEqual;
        ["no own gusts without a value in the preset", storm_fx_weather_transition get "gustTarget", 0] call autotest_fnc_checkEqual;
        ["overcast", overcastForecast, _forecast] call autotest_fnc_checkEqual;
        [2] call storm_core_fnc_stop;
        [4] call autotest_helper_fnc_checkClean;
    }, 30],

    ["A dry storm stays dry and keeps its wind (4 minutes)", {
        // the engine starts its own rain above 0.5
        ["weathertest_Sand", 3, 1] call storm_core_fnc_request;
        uiSleep 5;
        private _overcast = overcast;
        private _time = CBA_missionTime;
        private _target = (storm_fx_weather_transition get "target") get "overcast";
        private _maxRain = 0;
        private _course = [];

        setAccTime 4;
        for "_i" from 1 to 60 do {
            uiSleep 1;
            _maxRain = _maxRain max rain;
            if ( _i mod 10 isEqualTo 0 ) then {
                _course pushBack format ["%1 s: overcast %2, forecast %3, next %4, wind %5, gusts %6, waves %7", round (CBA_missionTime - _time), overcast, overcastForecast, nextWeatherChange, vectorMagnitude wind, gusts, waves];
            };
        };
        setAccTime 1;
        { [_x] call autotest_fnc_log } forEach _course;

        ["no rain", _maxRain < 0.02, _maxRain] call autotest_fnc_check;
        ["wind stays", vectorMagnitude wind > 8, wind] call autotest_fnc_check;

        // At most 60 minutes for the whole change, see WEATHER-ENGINE.md. The first run was faster, about 50 minutes.
        // A much lower rate means that something starts the change again and again
        private _rate = (overcast - _overcast) / (CBA_missionTime - _time) * 60;
        private _expected = (_target - _overcast) / 60;
        ["setting the other values doesn't slow down the clouds", _rate > 0.9 * _expected, format ["%1 per minute, expected %2", _rate, _expected]] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
    }, 120],

    ["Warnings", {
        private _fnc_minutes = {
            private _texts = _this call storm_fx_weather_fnc_weatherGetWarnings;
            if ( _texts isEqualTo [] ) exitWith { -1 };
            private _numbers = ((_texts select 0) splitString " ") apply { parseNumber _x };
            _numbers = _numbers select { _x > 0 && { _x isNotEqualTo 50 } };
            [_numbers param [0, 0], count _texts]
        };

        // the examples of DESIGN.md, with a storm that reaches 0.9 and 0.6
        private _snow = "storm_fx_weather_SnowStorm";
        {
            _x params ["_name", "_arguments", "_expected"];
            [_name, _arguments call _fnc_minutes, _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["clear sky to 0.9: 23 min late",        [_snow, 0.9, 600, 0],        [23, 1]],
            ["clear sky to 0.6: 40 min late",        [_snow, 0.6, 600, 0],        [40, 1]],
            ["not enough clouds at this intensity",  [_snow, 0.3, 600, 0],        [30, 1]],
            ["enough clouds from the start",         [_snow, 0.5, 600, 0.6],      -1     ],
            ["enough time",                          [_snow, 1, 5400, 0.4],       -1     ],
            ["no rain in the preset",                ["storm_fx_weather_Sandstorm", 1, 600, 0], -1]
        ];

        private _late = ["weathertest_Snow", 600, 0.9, 0] call storm_core_fnc_getWarnings;
        private _coef = ["weathertest_HalfSnow", 600, 0.9, 0] call storm_core_fnc_getWarnings;
        _late append _coef;
        { [_x] call autotest_fnc_log } forEach _late;
        ["core collects them, with the coef of the storm", count _late isEqualTo 2 && { (_late select 0) isNotEqualTo (_late select 1) }] call autotest_fnc_check;
        ["overcast of this machine is the default", ["weathertest_Snow", 600, 0.9] call storm_core_fnc_getWarnings, []] call autotest_fnc_checkEqual;
        ["unknown storm", ["autotest_doesNotExist", 600, 1, 0] call storm_core_fnc_getWarnings, []] call autotest_fnc_checkEqual;
    }],

    ["Own gusts: within the range of the preset, nothing left after the end", {
        // ACE stays paused after the storm as well, so only the engine and STORM set the wind
        private _aceBefore = missionNamespace getVariable ["ace_weather_disableWindSimulation", false];
        ace_weather_disableWindSimulation = true;
        setWind [3, 4, true];

        // test condition: no gust of the engine before the storm, otherwise the result says nothing
        private _clean = [{ (wind vectorDistance [3, 4, 0]) < 1 }, 15] call autotest_fnc_waitFor;
        ["no gust of the engine before the storm", _clean, format ["wind %1, gusts %2", wind, gusts]] call autotest_fnc_check;
        if !( _clean ) exitWith { ace_weather_disableWindSimulation = _aceBefore };

        ["weathertest_Gusts", 3, 1] call storm_core_fnc_request;
        uiSleep 8;
        private _baseline = +storm_fx_weather_baseline;
        ["the engine's gusts are off", gusts < 0.01, gusts] call autotest_fnc_check;
        ["the wind loop runs for the gusts", !isNil "storm_fx_weather_windHandle"] call autotest_fnc_check;
        ["the pause between two gusts comes from the preset", storm_fx_weather_transition get "gustPause", 3] call autotest_fnc_checkEqual;

        // 10 m/s, at gusts 1 up to 40 % more. 1.5 m/s for the engine, which follows setWind with a delay
        private _min = 1e9;
        private _max = 0;
        private _course = [];
        private _time = CBA_missionTime;
        while { CBA_missionTime < _time + 30 } do {
            private _speed = vectorMagnitude wind;
            _min = _min min _speed;
            _max = _max max _speed;
            _course pushBack (round (_speed * 10) / 10);
            uiSleep 0.5;
        };
        [format ["wind during the storm: %1", _course]] call autotest_fnc_log;
        ["no gust takes away wind", _min > 8.5, _min] call autotest_fnc_check;
        ["gusts within the range of the preset", _max < 15.5, _max] call autotest_fnc_check;
        ["there are gusts", _max > 11.2, _max] call autotest_fnc_check;

        // our gusts fade out with the transition. A gust of the engine would stay for minutes
        private _wind = _baseline get "wind";
        [3] call storm_core_fnc_stop;
        _time = CBA_missionTime;
        private _back = [{ (wind vectorDistance _this) < 1 }, 3, _wind] call autotest_fnc_waitFor;
        ["wind back at the baseline within the end time", _back, format ["%1 after %2 s, baseline %3", wind, CBA_missionTime - _time, _wind]] call autotest_fnc_check;
        [{ isNil "storm_core_state" }, 3] call autotest_fnc_waitFor;

        // after the storm the wind is unlocked, so the engine moves it on its own. A gust of the engine
        // shows as a fixed amount on top of a locked wind, see WEATHER-ENGINE.md
        setWind [_wind select 0, _wind select 1, true];
        uiSleep 2;
        private _far = 0;
        _course = [];
        _time = CBA_missionTime;
        while { CBA_missionTime < _time + 20 } do {
            _far = _far max (wind vectorDistance _wind);
            _course pushBack (round ((wind vectorDistance _wind) * 10) / 10);
            uiSleep 0.5;
        };
        [format ["m/s from the baseline after the storm, wind locked: %1", _course]] call autotest_fnc_log;
        ["no gust left after the storm", _far < 1, _far] call autotest_fnc_check;
        ["the engine's gusts are back", abs (gusts - (_baseline get "gusts")) < 0.01, format ["%1, before %2", gusts, _baseline get "gusts"]] call autotest_fnc_check;
        ["no gust variable left", isNil "storm_fx_weather_gust"] call autotest_fnc_check;
        [] call autotest_helper_fnc_checkClean;

        ace_weather_disableWindSimulation = _aceBefore;
    }, 90],

    ["A hurricane in Advanced leaves no gust: the wind stays at the baseline for 60 s", {
        // a gust of the engine stays for minutes, see WEATHER-ENGINE.md. In Advanced the engine's gusts are 0 for the whole storm
        private _aceBefore = missionNamespace getVariable ["ace_weather_disableWindSimulation", false];
        ace_weather_disableWindSimulation = true;
        setWind [3, 4, true];

        // test condition: no gust of the engine before the storm, otherwise the result says nothing
        private _clean = [{ (wind vectorDistance [3, 4, 0]) < 1 }, 15] call autotest_fnc_waitFor;
        ["no gust of the engine before the storm", _clean, format ["wind %1, gusts %2", wind, gusts]] call autotest_fnc_check;
        if !( _clean ) exitWith { ace_weather_disableWindSimulation = _aceBefore };

        ["weathertest_Hurricane", 5, 1] call storm_core_fnc_request;
        uiSleep 2;
        private _wind = +(storm_fx_weather_baseline get "wind");
        private _maxGusts = 0;
        private _max = 0;
        private _time = CBA_missionTime;
        while { CBA_missionTime < _time + 30 } do {
            _maxGusts = _maxGusts max gusts;
            _max = _max max (vectorMagnitude wind);
            uiSleep 0.5;
        };
        [format ["hurricane: strongest wind %1 m/s, baseline %2", _max, _wind]] call autotest_fnc_log;
        ["a hurricane blew", _max > 25, _max] call autotest_fnc_check;
        ["the engine's gusts stayed off", _maxGusts < 0.01, _maxGusts] call autotest_fnc_check;

        [5] call storm_core_fnc_stop;
        _time = CBA_missionTime;
        private _back = [{ (wind vectorDistance _this) < 1 }, 7, _wind] call autotest_fnc_waitFor;
        ["wind back at the baseline within the end time", _back, format ["%1 after %2 s, baseline %3", wind, CBA_missionTime - _time, _wind]] call autotest_fnc_check;
        [{ isNil "storm_core_state" }, 3] call autotest_fnc_waitFor;

        // the wind is unlocked now, as before the storm: the engine moves it on its own. Only logged
        private _course = [];
        _time = CBA_missionTime;
        while { CBA_missionTime < _time + 20 } do {
            _course pushBack (round ((wind vectorDistance _wind) * 100) / 100);
            uiSleep 2;
        };
        [format ["m/s from the baseline after the storm, unlocked, every 2 s: %1", _course]] call autotest_fnc_log;

        // a gust of the engine shows as a fixed amount on top of a locked wind, see WEATHER-ENGINE.md
        setWind [_wind select 0, _wind select 1, true];
        uiSleep 2;
        private _far = 0;
        _course = [];
        _time = CBA_missionTime;
        private _i = 0;
        while { CBA_missionTime < _time + 60 } do {
            private _distance = wind vectorDistance _wind;
            _far = _far max _distance;
            if ( _i mod 4 isEqualTo 0 ) then { _course pushBack (round (_distance * 100) / 100) };
            _i = _i + 1;
            uiSleep 0.5;
        };
        [format ["m/s from the baseline, wind locked at it, every 2 s: %1", _course]] call autotest_fnc_log;
        ["the wind stays at the baseline for 60 s", _far < 1, _far] call autotest_fnc_check;
        [] call autotest_helper_fnc_checkClean;

        ace_weather_disableWindSimulation = _aceBefore;
    }, 180],

    // last: the engine's gusts may leave a gust that stays for minutes
    ["Setting Normal: the engine's gusts, as before", {
        ["the default is Advanced", storm_fx_weather_set_gusts, "advanced"] call autotest_fnc_checkEqual;
        ["storm_fx_weather_set_gusts", "normal", 0, "server"] call CBA_settings_fnc_set;
        ["weathertest_Gusts", 2, 1] call storm_core_fnc_request;
        uiSleep 4;
        ["the engine gets the gusts of the preset", (storm_fx_weather_transition get "target") get "gusts", 1] call autotest_fnc_checkEqual;
        ["no own gusts", storm_fx_weather_transition get "gustTarget", 0] call autotest_fnc_checkEqual;
        ["the engine's gusts are on", gusts > 0.99, gusts] call autotest_fnc_check;

        // a change counts from the next request
        ["storm_fx_weather_set_gusts", "advanced", 0, "server"] call CBA_settings_fnc_set;
        ["weathertest_Gusts", 2, 0.8] call storm_core_fnc_request;
        uiSleep 3;
        ["Advanced again: the engine's gusts are off", (storm_fx_weather_transition get "target") get "gusts", 0] call autotest_fnc_checkEqual;
        ["Advanced again: own gusts", storm_fx_weather_transition get "gustTarget", 0.8] call autotest_fnc_checkEqual;

        [2] call storm_core_fnc_stop;
        [4] call autotest_helper_fnc_checkClean;

        // the snow of "Snowy mission" ends here, the other suites need the weather of the mission
        autotest_weather_mission params ["_rainParams", "_rain"];
        setRain _rainParams;
        0 setRain _rain;
        // the effect keeps the weather from before the first storm until the clouds are back, so it would bring the snow back
        if ( !isNil "storm_fx_weather_baseline" ) then { storm_fx_weather_baseline set ["rainParams", _rainParams] };
        ["no snow left for the other suites", [{ rainParams isEqualTo _this }, 5, _rainParams] call autotest_fnc_waitFor, rainParams] call autotest_fnc_check;

        ["weathertest_Snow", 2, 0.5] call storm_core_fnc_request;
        ["it snows in the next snowstorm", [{ rainParams isNotEqualTo _this }, 8, _rainParams] call autotest_fnc_waitFor, rainParams] call autotest_fnc_check;
        uiSleep 2;
        [2] call storm_core_fnc_stop;
        [4] call autotest_helper_fnc_checkClean;
        ["and the rain of the mission is back after it", [{ rainParams isEqualTo _this }, 5, _rainParams] call autotest_fnc_waitFor, rainParams] call autotest_fnc_check;
        autotest_weather_mission = nil;
    }, 80]
]
