/*
* Author: Zorn
* Measures what the storm's own gusts cost in network traffic (dedicated server, scheduled). Only with the word "windnet"
* in the options of tools\mptest-local.ps1. Logs only, it has no PASS or FAIL of its own.
* Four cases, the same length each, in turns and several times, so the noise shows:
*   calm     no storm
*   frame    a storm with constant wind and the gusts "Advanced", as in the mod: setWind every frame of the server
*   limited  the same, but setWind at most LIMIT_RATE times a second. Only here: the test swaps the mod's per-frame handler
*   normal   the same storm with the gusts "Normal": the engine's gusts. The mod still sets the wind every frame, but the
*            value doesn't change between frames
* For each window: the traffic of the server from "#monitords 1" (the runner reads it from the server's log), the frames of
* the server and the calls of setWind. After the window, client 1 records how its wind moves, frame by frame.
* Called by mptest_fnc_scenario and uses its helpers (_fnc_ask, _fnc_runner) and _player1.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call mptest_fnc_scenarioWindNet;
*
* Public: No
*/

// the same as serverCommandPassword in the server.cfg of tools\mptest-local.ps1
#define PASSWORD "mptest"
#define REPEATS 3
#define WINDOW 40
#define SETTLE 12
#define LIMIT_RATE 10
#define STEPS_TIME 12

private _fnc_line = { diag_log text ("[WINDNET] " + _this) };

private _monitor = PASSWORD serverCommand "#monitords 1";
(format ["monitords accepted %1", _monitor]) call _fnc_line;

// counts the calls of setWind of the mod: every call of its handler sets the wind once
mptest_windCalls = 0;

private _fnc_counted = {
    params ["_handle"];
    // the mod's handler is removed by storm_fx_weather_fnc_weatherRemove through storm_fx_weather_windHandle
    if ( !isNil "storm_fx_weather_windHandle" ) then { [storm_fx_weather_windHandle] call CBA_fnc_removePerFrameHandler };
    storm_fx_weather_windHandle = [{
        mptest_windCalls = mptest_windCalls + 1;
        call storm_fx_weather_fnc_windLoop;
    }, _handle] call CBA_fnc_addPerFrameHandler;
};

private _fnc_case = {
    params ["_case", "_repeat"];
    private _storm = _case isNotEqualTo "calm";
    if ( _storm ) then {
        ["storm_fx_weather_set_gusts", ["advanced", "normal"] select (_case isEqualTo "normal"), 0, "server"] call CBA_settings_fnc_set;
        uiSleep 1;
        ["mptest_storm_Wind", 5, 1] call storm_core_fnc_request;
        uiSleep 7;
        // 0: every frame, as the mod does it
        [[0, 1 / LIMIT_RATE] select (_case isEqualTo "limited")] call _fnc_counted;
    };
    uiSleep SETTLE;

    mptest_windCalls = 0;
    private _frames = diag_frameNo;
    private _start = diag_tickTime;
    private _fps = [];
    (format ["BEGIN %1 %2", _case, _repeat]) call _fnc_line;
    for "_i" from 1 to WINDOW do { uiSleep 1; _fps pushBack diag_fps };
    private _time = diag_tickTime - _start;
    (format ["END %1 %2 | seconds %3, frames %4, setWind calls %5, fps min %6 mean %7 max %8, wind %9, gusts %10",
        _case, _repeat, _time toFixed 1, diag_frameNo - _frames, mptest_windCalls,
        selectMin _fps, ((_fps call BIS_fnc_arithmeticMean) toFixed 1), selectMax _fps, (vectorMagnitude wind) toFixed 2, gusts
    ]) call _fnc_line;

    // how the wind arrives on client 1
    private _steps = [_player1, "windsteps", [STEPS_TIME], STEPS_TIME + 20] call _fnc_ask;
    (format ["STEPS %1 %2 | %3", _case, _repeat, _steps]) call _fnc_line;

    if ( _storm ) then {
        [5] call storm_core_fnc_stop;
        uiSleep 10;
    };
};

// the first window after the join is not counted: the client still loads
uiSleep 10;
for "_repeat" from 1 to REPEATS do {
    { [_x, _repeat] call _fnc_case } forEach ["calm", "frame", "limited", "normal"];
};

["storm_fx_weather_set_gusts", "advanced", 0, "server"] call CBA_settings_fnc_set;
PASSWORD serverCommand "#monitords 0";
"done" call _fnc_line;
