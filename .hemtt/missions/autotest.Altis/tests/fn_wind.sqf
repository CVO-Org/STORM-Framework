/*
* Author: Zorn
* The wind effect: formula, baseline, the storm's own gusts, the gusts of the engine, ACE's wind, and the sound of the wind that is there
* all the time. The storms are in cfg_weather_storms.hpp. Wind together with the weather is in fn_weather.sqf, and the sound presets of the
* wind are in fn_sound.sqf.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["wind"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Formula", {
        {
            _x params ["_name", "_arguments", "_expected"];
            private _got = _arguments call storm_fx_wind_fnc_getTarget;
            [_name, _got vectorDistance _expected < 0.001, format ["got %1, expected %2", _got, _expected]] call autotest_fnc_check;
        } forEach [
            ["keeps the direction",                 [10, 1,   [3, 4, 0]], [6, 8, 0]  ],
            ["halfway",                             [10, 0.5, [3, 4, 0]], [4.5, 6, 0]],
            ["intensity 0 is the baseline",         [10, 0,   [3, 4, 0]], [3, 4, 0]  ],
            ["no speed in the preset: baseline",    ["", 1,   [3, 4, 0]], [3, 4, 0]  ],
            ["a storm without wind",                [0,  1,   [3, 4, 0]], [0, 0, 0]  ]
        ];
        // the direction of the game, any one
        private _got = vectorMagnitude ([10, 1, [0, 0, 0]] call storm_fx_wind_fnc_getTarget);
        ["no wind before the storm", abs (_got - 10) < 0.001, _got] call autotest_fnc_check;
    }],

    ["The wind from before the storm", {
        private _gusts = gusts;
        private _wind = +wind;
        {
            _x params ["_name", "_ago", "_expected"];
            storm_fx_wind_baseline = createHashMapFromArray [["wind", [1, 2, 0]], ["gusts", 0.123]];
            storm_fx_wind_lastEnd = CBA_missionTime - _ago;
            ["windtest_OnlyWind", 0, 1] call storm_core_fnc_request;
            uiSleep 2;
            [_name, (storm_fx_wind_baseline get "gusts") isEqualTo 0.123, _expected] call autotest_fnc_checkEqual;
            [0] call storm_core_fnc_stop;
            [{ isNil "storm_core_state" }, 6] call autotest_fnc_waitFor;
            // the invented baseline has set the engine's gusts
            0 setGusts _gusts;
        } forEach [
            ["right after the storm: kept",  10, true ],
            ["after more than a minute: new", 70, false]
        ];
        storm_fx_wind_baseline = nil;
        storm_fx_wind_lastEnd = nil;
        setWind [_wind select 0, _wind select 1, false];
        [] call autotest_helper_fnc_checkClean;
    }, 30],

    ["ACE's wind and a storm without wind after one with wind", {
        private _aceBefore = missionNamespace getVariable ["ace_weather_disableWindSimulation", false];
        private _gusts = gusts;
        ["windtest_OnlyWind", 0, 1] call storm_core_fnc_request;
        uiSleep 2;
        ["ACE's wind is paused", ace_weather_disableWindSimulation, true] call autotest_fnc_checkEqual;

        // only changes the waves: the wind goes back and the effect ends, but the storm goes on
        ["weathertest_OnlyWaves", 3, 1] call storm_core_fnc_request;
        uiSleep 1;
        ["still paused on the way back", ace_weather_disableWindSimulation, true] call autotest_fnc_checkEqual;
        ["the wind effect has ended", [{ isNil "storm_fx_wind_transition" }, 6] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the storm goes on", isNil "storm_core_state", false] call autotest_fnc_checkEqual;
        ["ACE's wind is as before", ace_weather_disableWindSimulation, _aceBefore] call autotest_fnc_checkEqual;
        ["the engine's gusts are as before", [{ abs (gusts - _this) < 0.01 }, 2, _gusts] call autotest_fnc_waitFor, [gusts, _gusts]] call autotest_fnc_check;
        private _left = ["windHandle", "gust", "aceWindDisabled", "engineGusts", "engineGustsHandle"] select { !isNil { missionNamespace getVariable ("storm_fx_wind_" + _x) } };
        ["nothing left", _left, []] call autotest_fnc_checkEqual;
        ["no JIP event left", isNil { cba_events_eventNamespaceJIP getVariable "storm_fx_wind_engineGusts" }] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        [4] call autotest_helper_fnc_checkClean;
    }, 30],

    ["Only wind: the rest isn't touched", {
        private _forecast = overcastForecast;
        ["windtest_OnlyWind", 2, 1] call storm_core_fnc_request;
        uiSleep 4;
        ["the wind is set", abs (vectorMagnitude (storm_fx_wind_transition get "target") - 12) < 0.01, storm_fx_wind_transition] call autotest_fnc_check;
        ["the engine's gusts are off", storm_fx_wind_transition get "engineGusts", 0] call autotest_fnc_checkEqual;
        ["the weather effect doesn't run", isNil "storm_fx_weather_transition"] call autotest_fnc_check;
        ["12 seconds between gusts without a value in the preset", storm_fx_wind_transition get "gustPause", 12] call autotest_fnc_checkEqual;
        ["no own gusts without a value in the preset", storm_fx_wind_transition get "gustTarget", 0] call autotest_fnc_checkEqual;
        ["overcast", overcastForecast, _forecast] call autotest_fnc_checkEqual;
        [2] call storm_core_fnc_stop;
        [4] call autotest_helper_fnc_checkClean;
    }, 30],

    ["Own gusts: within the range of the preset, nothing left after the end", {
        // ACE stays paused after the storm as well, so only the engine and STORM set the wind
        private _aceBefore = missionNamespace getVariable ["ace_weather_disableWindSimulation", false];
        ace_weather_disableWindSimulation = true;
        setWind [3, 4, true];

        // test condition: no gust of the engine before the storm, otherwise the result says nothing
        private _clean = [{ (wind vectorDistance [3, 4, 0]) < 1 }, 15] call autotest_fnc_waitFor;
        ["no gust of the engine before the storm", _clean, format ["wind %1, gusts %2", wind, gusts]] call autotest_fnc_check;
        if !( _clean ) exitWith { ace_weather_disableWindSimulation = _aceBefore };
        // the storm of the test before has ended just now, its wind doesn't count here
        storm_fx_wind_baseline = nil;

        ["windtest_Gusts", 3, 1] call storm_core_fnc_request;
        uiSleep 8;
        private _baseline = +storm_fx_wind_baseline;
        ["the engine's gusts are off", gusts < 0.01, gusts] call autotest_fnc_check;
        ["the wind loop runs for the gusts", !isNil "storm_fx_wind_windHandle"] call autotest_fnc_check;
        ["the pause between two gusts comes from the preset", storm_fx_wind_transition get "gustPause", 3] call autotest_fnc_checkEqual;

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
        ["no gust variable left", isNil "storm_fx_wind_gust"] call autotest_fnc_check;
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
        // the storm of the test before has ended just now, its wind doesn't count here
        storm_fx_wind_baseline = nil;

        ["windtest_Hurricane", 5, 1] call storm_core_fnc_request;
        uiSleep 2;
        private _wind = +(storm_fx_wind_baseline get "wind");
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

    ["The wind sound follows the wind", {
        private _volumes = [0, 5, 10, 15, 20, 30] apply { [_x] call storm_fx_wind_fnc_getVolumes };
        ["no sound without wind", _volumes select 0, [0, 0]] call autotest_fnc_checkEqual;
        private _wrong = [];
        { if ( _forEachIndex > 0 && { _forEachIndex < 5 } && { (_x select 0) <= ((_volumes select (_forEachIndex - 1)) select 0) } ) then { _wrong pushBack _x } } forEach _volumes;
        ["louder with more wind", _wrong, []] call autotest_fnc_checkEqual;
        ["the roar only in a strong storm", [(_volumes select 3) select 1, ((_volumes select 5) select 1) > 1], [0, true]] call autotest_fnc_checkEqual;

        {
            private _name = _x;
            ["the sound exists: " + _name, fileExists ((getArray (configFile >> "CfgSounds" >> _name >> "sound") select 0) trim ["\", 1])] call autotest_fnc_check;
        } forEach ["storm_fx_wind_AmbienceWind1", "storm_fx_wind_AmbienceHurricane3", "storm_fx_wind_WindGust1", "storm_fx_wind_WindGust8"];

        private _fnc_playing = { (storm_fx_wind_sound get "playing") findIf { soundParams _x isNotEqualTo [] } > -1 };
        // the weather suite starts ACE's wind simulation, which would replace this wind every second
        private _aceBefore = missionNamespace getVariable ["ace_weather_disableWindSimulation", false];
        ace_weather_disableWindSimulation = true;
        private _gustsBefore = gusts;
        0 setGusts 0;
        setWind [0, 10, true];
        storm_fx_wind_sound set ["average", 10];
        storm_fx_wind_sound set ["next", 0];
        ["steady wind", [_fnc_playing, 3] call autotest_fnc_waitFor, storm_fx_wind_sound] call autotest_fnc_check;

        // the wind needs many seconds to get to what setWind has set, see WEATHER-ENGINE.md. So the average is compared with the wind that is there
        setWind [0, 14, true];
        ["condition: wind", [{ vectorMagnitude wind > 5 }, 40] call autotest_fnc_waitFor, wind] call autotest_fnc_check;
        isNil {
            storm_fx_wind_sound set ["average", vectorMagnitude wind / 2];
            storm_fx_wind_sound set ["nextGust", 0];
        };
        ["a gust on top", [{ (storm_fx_wind_sound get "nextGust") > 0 }, 3] call autotest_fnc_waitFor, [wind, storm_fx_wind_sound]] call autotest_fnc_check;

        // below 2 m/s there is nothing to hear
        setWind [0, 0, true];
        ["condition: no wind", [{ vectorMagnitude wind < 1.8 }, 60] call autotest_fnc_waitFor, wind] call autotest_fnc_check;
        storm_fx_wind_sound set ["average", vectorMagnitude wind];
        storm_fx_wind_sound set ["next", 0];
        private _playing = +(storm_fx_wind_sound get "playing");
        uiSleep 3;
        ["nothing new without wind", (storm_fx_wind_sound get "playing") - _playing, []] call autotest_fnc_checkEqual;
        { stopSound _x } forEach _playing;
        setWind [0, 0, false];
        0 setGusts _gustsBefore;
        ace_weather_disableWindSimulation = _aceBefore;
    }, 130],

    // last: the engine's gusts may leave a gust that stays for minutes
    ["Setting Normal: the engine's gusts, as before", {
        ["the default is Advanced", storm_fx_wind_set_gusts, "advanced"] call autotest_fnc_checkEqual;
        ["storm_fx_wind_set_gusts", "normal", 0, "server"] call CBA_settings_fnc_set;
        ["windtest_Gusts", 2, 1] call storm_core_fnc_request;
        uiSleep 4;
        ["the engine gets the gusts of the preset", storm_fx_wind_transition get "engineGusts", 1] call autotest_fnc_checkEqual;
        ["no own gusts", storm_fx_wind_transition get "gustTarget", 0] call autotest_fnc_checkEqual;
        ["the engine's gusts are on", gusts > 0.99, gusts] call autotest_fnc_check;

        // a change counts from the next request
        ["storm_fx_wind_set_gusts", "advanced", 0, "server"] call CBA_settings_fnc_set;
        ["windtest_Gusts", 2, 0.8] call storm_core_fnc_request;
        uiSleep 3;
        ["Advanced again: the engine's gusts are off", storm_fx_wind_transition get "engineGusts", 0] call autotest_fnc_checkEqual;
        ["Advanced again: own gusts", storm_fx_wind_transition get "gustTarget", 0.8] call autotest_fnc_checkEqual;

        [2] call storm_core_fnc_stop;
        [4] call autotest_helper_fnc_checkClean;
    }, 30]
]
