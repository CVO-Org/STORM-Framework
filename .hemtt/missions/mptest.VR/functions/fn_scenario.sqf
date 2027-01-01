/*
* Author: Zorn
* The unattended scenario with two clients (dedicated server, scheduled). Runs only with a file scenario.txt in the
* mission (tools\mptest-local.ps1). The server leads:
* - "START client1" / "START client2" and "DONE" in its RPT tell the runner what to do; "STOP client2" lets a client leave
*   on purpose,
* - _fnc_ask lets a client do one step (mptest_fnc_scenarioClient) and waits for the answer, always with a time limit,
* - results go to the log under the ids of the player tests, starting with "2P".
* Keep the order: empty server, client 1, change something, client 2 joins late. The third step finds the JIP bugs.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] spawn mptest_fnc_scenario;
*
* Public: No
*/

// seconds without players before the first client starts
#define EMPTY_TIME 20
#define JOIN_TIMEOUT 180

if ( !isServer || { !canSuspend } ) exitWith {};

// words from tools\mptest-local.ps1 -Options: switches for extra parts of the scenario
mptest_options = (loadFile "scenario.txt") splitString toString [10, 13];

private _fnc_runner = { diag_log text ("[MPTEST_RUNNER] " + _this) };

private _fnc_check = {
    params ["_test", "_ok", "_details"];
    [_test, ["FAIL", "PASS"] select _ok, "2P " + _details] call mptest_fnc_log;
};

private _fnc_waitFor = {
    params ["_condition", "_timeout"];
    private _end = diag_tickTime + _timeout;
    waitUntil { uiSleep 0.25; (call _condition) || { diag_tickTime > _end } };
    call _condition
};

private _fnc_players = { allPlayers - entities "HeadlessClient_F" };

// the state of a task as a client shows it, "?" when it has none
private _fnc_taskState = {
    params ["_unit", "_test"];
    private _tasks = createHashMapFromArray (([_unit, "tasks"] call _fnc_ask) param [0, []]);
    _tasks getOrDefault [_test, "?"]
};

// one step on a client, returns its answer ([] when none came)
mptest_askCount = 0;
private _fnc_ask = {
    params ["_unit", "_action", ["_arguments", []], ["_timeout", 30]];
    mptest_askCount = mptest_askCount + 1;
    private _key = format ["mptest_answer_%1", mptest_askCount];
    [_key, _action, _arguments] remoteExec ["mptest_fnc_scenarioClient", _unit];
    [{ !isNil { missionNamespace getVariable _key } }, _timeout] call _fnc_waitFor;
    private _answer = missionNamespace getVariable [_key, []];
    if ( _answer isEqualTo [] ) then { ["E01", false, format ["client answer | nothing for '%1' within %2 s", _action, _timeout]] call _fnc_check };
    _answer
};

// wait for the client's own signal (initPlayerLocal.sqf), never for a fixed time after the join
private _fnc_clientUp = {
    params ["_unit"];
    [{ _unit getVariable ["mptest_clientUp", false] }, 180] call _fnc_waitFor
};

// ---------------------------------------------------------------- empty server
uiSleep EMPTY_TIME;
["E01", (call _fnc_players) isEqualTo [], format ["empty server | %1 players after %2 s", count (call _fnc_players), EMPTY_TIME]] call _fnc_check;
// a server effect runs without players, a client effect doesn't
["mptest_storm_A", 0, 1] call storm_core_fnc_request;
uiSleep 3;
(call mptest_fnc_stormSnapshot) params ["", "", "_preset0", "_active0"];
["S01", _preset0 isEqualTo "mptest_storm_A" && { _active0 isEqualTo ["mptest_all_mptest_fx_All", "mptest_server_mptest_fx_Server"] }, format ["effects on the server | %1", _active0]] call _fnc_check;
[0] call storm_core_fnc_stop;
uiSleep 3;
(call mptest_fnc_stormSnapshot) params ["", "", "", "", "", "", "_left0"];
["S01", _left0 isEqualTo [], format ["cleanup | left: %1", _left0]] call _fnc_check;
"EMPTY checked" call _fnc_runner;

// ---------------------------------------------------------------- client 1
// no player may die in this part, so they are protected from the moment they join (initPlayerLocal.sqf)
if ( "placement" in mptest_options ) then {
    private _start = getMarkerPos "respawn_west";
    // on another terrain than VR the start can be in the sea
    mptest_safeStart = if ( surfaceIsWater _start ) then { [_start, 1500] call mptest_fnc_findSpot } else { _start };
    mptest_protectPlayers = true;
    publicVariable "mptest_safeStart";
    publicVariable "mptest_protectPlayers";
    ["N05", mptest_safeStart isNotEqualTo [], format ["a start on land | %1, over water at first %2", mptest_safeStart, surfaceIsWater _start]] call _fnc_check;
};
"START client1" call _fnc_runner;
if !( [{ count (call _fnc_players) >= 1 }, JOIN_TIMEOUT] call _fnc_waitFor ) exitWith {
    ["E01", false, format ["first client joined | not within %1 s", JOIN_TIMEOUT]] call _fnc_check;
    "DONE" call _fnc_runner;
};
private _player1 = (call _fnc_players) select 0;
[_player1] call _fnc_clientUp;
([_player1, "ready", [], 90] call _fnc_ask) params [["_checks1", false], ["_jip1", false], ["_fps1", 0]];
["E01", _checks1, format ["client 1 ready | start checks done %1, %2 fps", _checks1, _fps1]] call _fnc_check;

// only client 1 is there, so only it can detect the step of E01
[{ ((mptest_taskState get "E01") select 2) isEqualTo "SUCCEEDED" }, 15] call _fnc_waitFor;
uiSleep 3;
private _state1 = [_player1, "E01"] call _fnc_taskState;
["E01", _state1 isEqualTo "SUCCEEDED", format ["client 1 detects a step | E01 %1", _state1]] call _fnc_check;

// the rest of the round: storms, with four clients that join at different times
// "only" leaves it out, for a short round with one of the parts below
if !( "only" in mptest_options ) then { call mptest_fnc_scenarioStorm };

// more parts, each with its own word in the options
if ( "weather" in mptest_options ) then { call mptest_fnc_scenarioWeather };
if ( "fog" in mptest_options ) then { call mptest_fnc_scenarioFog };
if ( "particle" in mptest_options ) then { call mptest_fnc_scenarioParticle };
if ( "skill" in mptest_options ) then { call mptest_fnc_scenarioSkill };
if ( "modules" in mptest_options ) then { call mptest_fnc_scenarioModules };
// measures only, see the file
if ( "windnet" in mptest_options ) then { call mptest_fnc_scenarioWindNet };
if ( "placement" in mptest_options ) then {
    call mptest_fnc_scenarioPlacement;
    mptest_protectPlayers = false;
    publicVariable "mptest_protectPlayers";
    { [_x, "protect", [false]] call _fnc_ask } forEach (call _fnc_players);
};
// the last ones, they injure the players
if ( "lightning" in mptest_options ) then { call mptest_fnc_scenarioLightning };
if ( "debris" in mptest_options ) then { call mptest_fnc_scenarioDebris };

"DONE" call _fnc_runner;
