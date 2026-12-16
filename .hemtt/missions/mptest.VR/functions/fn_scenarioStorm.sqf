/*
* Author: Zorn
* The storm part of the scenario (dedicated server, scheduled): a request from a client, and clients that join during the
* start, during the storm, while it fades out and after it has ended. Client 1 stays the whole time.
* Called by mptest_fnc_scenario and uses its helpers (_fnc_ask, _fnc_check, _fnc_waitFor, _fnc_runner, _fnc_players,
* _fnc_clientUp, _fnc_taskState) and _player1, _state1.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call mptest_fnc_scenarioStorm;
*
* Public: No
*/

#define JOIN_TIMEOUT 180
// a client needs about 30 s to join, so it arrives in the middle of the transition
#define LONG 300

#define SLOT_A "mptest_client_mptest_fx_OnlyA"
#define SLOT_B "mptest_client_mptest_fx_OnlyB"
#define SLOT_BOTH "mptest_client_mptest_fx_Both"
#define SLOT_ALL "mptest_all_mptest_fx_All"
#define SLOT_SERVER "mptest_server_mptest_fx_Server"

// starts a client and returns its unit, objNull if it didn't join
private _fnc_join = {
    params ["_number", "_test"];
    private _before = call _fnc_players;
    (format ["START client%1", _number]) call _fnc_runner;
    private _joined = [{ ((call _fnc_players) - _before) isNotEqualTo [] }, JOIN_TIMEOUT] call _fnc_waitFor;
    if ( !_joined ) exitWith {
        [_test, false, format ["client %1 joined | not within %2 s", _number, JOIN_TIMEOUT]] call _fnc_check;
        objNull
    };
    private _unit = ((call _fnc_players) - _before) select 0;
    [_unit] call _fnc_clientUp;
    ([_unit, "ready", [], 90] call _fnc_ask) params [["_ready", false], ["_jip", false]];
    [_test, _ready && _jip, format ["client %1 joined | start checks done %2, joined in progress %3", _number, _ready, _jip]] call _fnc_check;
    _unit
};

private _fnc_leave = {
    params ["_number"];
    private _count = count (call _fnc_players);
    (format ["STOP client%1", _number]) call _fnc_runner;
    [{ count (call _fnc_players) < _count }, 60] call _fnc_waitFor;
};

// compares a client with the server: same state, the right slots, the intensity of its last update
private _fnc_compare = {
    params ["_unit", "_test", "_name", "_expectedSlots"];
    ([_unit, "storm"] call _fnc_ask) params [["_time", -1], ["_revision", -1], ["_preset", "?"], ["_active", []], ["_calls", []], ["_updates", []]];
    private _serverTime = CBA_missionTime;

    [_test, _revision isEqualTo storm_core_revision && { _preset isEqualTo (storm_core_state get "preset") }, format ["%1 same state | revision %2, server %3, preset '%4'", _name, _revision, storm_core_revision, _preset]] call _fnc_check;
    [_test, _active isEqualTo _expectedSlots, format ["%1 slots | %2", _name, _active]] call _fnc_check;
    [_test, abs (_time - _serverTime) < 2, format ["%1 same time | %2, server %3", _name, _time, _serverTime]] call _fnc_check;

    // what the server calculates for the moment of the update, on the clock of the client
    {
        private _slot = _x;
        (_updates param [_updates findIf { (_x select 0) isEqualTo _slot }, ["", -1, -1]]) params ["", "_intensity", "_updateTime"];
        private _expected = [storm_core_state, _slot, _updateTime] call storm_core_fnc_getIntensity;
        private _ok = abs (_intensity - _expected) < 0.001 && { _time - _updateTime < 2.5 };
        [_test, _ok, format ["%1 intensity %2 | %3 at %4, server %5", _name, _slot, _intensity, _updateTime, _expected]] call _fnc_check;
    } forEach _expectedSlots;

    _calls
};

// the first onApply of a late joiner has the current intensity and the remaining duration
private _fnc_checkJoin = {
    params ["_calls", "_test", "_slots"];
    private _state = storm_core_state;
    private _applied = _calls select { (_x select 0) isEqualTo "onapply" };
    private _names = _applied apply { _x select 1 select 0 };
    _names sort true;
    [_test, _names isEqualTo _slots && { count _calls isEqualTo count _applied }, format ["every slot applied once, nothing else | %1", _names]] call _fnc_check;

    {
        _x params ["", "_arguments", "_time", "_hasUnit"];
        _arguments params ["_slot", "", "_from", "_to", "_remaining"];
        private _expected = [_state, _slot, _time] call storm_core_fnc_getIntensity;
        private _left = ((_state get "timeEnd") - _time) max 0;
        // only effects with runOn = client wait for the unit
        private _ok = (_hasUnit || { _slot isEqualTo SLOT_ALL }) && { abs (_from - _expected) < 0.001 } && { abs (_remaining - _left) < 0.1 };
        [_test, _ok, format ["first onApply %1 | from %2 to %3 in %4 s, expected from %5 in %6 s, player unit %7", _slot, _from, _to, _remaining, _expected, _left, _hasUnit]] call _fnc_check;
    } forEach _applied;
};

private _fnc_clean = {
    params ["_unit", "_test", "_name"];
    private _left = ([_unit, "storm"] call _fnc_ask) param [6, ["no answer"]];
    [_test, _left isEqualTo [], format ["%1 cleanup | left: %2", _name, _left]] call _fnc_check;
};

// sorted by name, like the lists they are compared with
private _slotsA = [SLOT_ALL, SLOT_BOTH, SLOT_A];
private _slotsB = [SLOT_ALL, SLOT_BOTH, SLOT_B];

// ---------------------------------------------------------------- a client starts a storm
// the empty server already had one
private _revision = storm_core_revision;
[_player1, "request", ["mptest_storm_A", LONG, 0.9]] call _fnc_ask;
[{ storm_core_revision > _revision }, 10] call _fnc_waitFor;
["S02", !isNil "storm_core_state" && { (storm_core_state get "preset") isEqualTo "mptest_storm_A" }, format ["request arrives | revision %1 -> %2", _revision, storm_core_revision]] call _fnc_check;
if ( isNil "storm_core_state" ) exitWith {};

uiSleep 15;
[_player1, "S02", "client 1", _slotsA] call _fnc_compare;
private _activeServer = (call mptest_fnc_stormSnapshot) select 3;
["S02", _activeServer isEqualTo [SLOT_ALL, SLOT_SERVER], format ["server slots | %1", _activeServer]] call _fnc_check;

// ---------------------------------------------------------------- client 2 joins during the start
private _player2 = [2, "S03"] call _fnc_join;
if ( isNull _player2 ) exitWith {};

// the step of E01 was detected before client 2 joined: its state has to reach the late joiner
uiSleep 3;
private _state2 = [_player2, "E01"] call _fnc_taskState;
["E01", _state1 isEqualTo "SUCCEEDED" && { _state2 isEqualTo "SUCCEEDED" }, format ["late joiner gets the state | E01 %1", _state2]] call _fnc_check;

["S03", CBA_missionTime < (storm_core_state get "timeEnd"), format ["still starting | %1 s left", (storm_core_state get "timeEnd") - CBA_missionTime]] call _fnc_check;
private _calls = [_player2, "S03", "client 2", _slotsA] call _fnc_compare;
[_calls, "S03", _slotsA] call _fnc_checkJoin;
[_player1, "S03", "client 1", _slotsA] call _fnc_compare;

// ---------------------------------------------------------------- other preset, client 3 joins during the storm
private _old = storm_core_state;
["mptest_storm_B", 10, 0.6] call storm_core_fnc_request;
private _from = ((storm_core_state get "slots") get SLOT_BOTH) select 2;
private _expectedFrom = [_old, SLOT_BOTH, storm_core_state get "timeStart"] call storm_core_fnc_getIntensity;
["S04", _from > 0.05 && { _from < 0.9 } && { _from isEqualTo _expectedFrom }, format ["no jump | from %1, was %2", _from, _expectedFrom]] call _fnc_check;

uiSleep 15;
{
    _x params ["_unit", "_name"];
    _calls = [_unit, "S04", _name, _slotsB] call _fnc_compare;
    private _removed = (_calls select { (_x select 0) isEqualTo "onremove" }) apply { _x select 1 select 0 };
    ["S04", _removed isEqualTo [SLOT_A], format ["%1 old effect removed | %2", _name, _removed]] call _fnc_check;
} forEach [ [_player1, "client 1"], [_player2, "client 2"] ];

[2] call _fnc_leave;
private _player3 = [3, "S04"] call _fnc_join;
if ( isNull _player3 ) exitWith {};
uiSleep 3;
_calls = [_player3, "S04", "client 3", _slotsB] call _fnc_compare;
[_calls, "S04", _slotsB] call _fnc_checkJoin;
[3] call _fnc_leave;

// ---------------------------------------------------------------- client 1 ends the storm, client 4 joins while it fades out
_revision = storm_core_revision;
[_player1, "stop", [LONG]] call _fnc_ask;
[{ storm_core_revision > _revision }, 10] call _fnc_waitFor;
private _player4 = [4, "S05"] call _fnc_join;
if ( isNull _player4 ) exitWith {};
uiSleep 3;
private _now = [storm_core_state, SLOT_BOTH] call storm_core_fnc_getIntensity;
["S05", _now > 0.05 && { _now < 0.59 }, format ["still fading | intensity %1", _now]] call _fnc_check;
_calls = [_player4, "S05", "client 4", _slotsB] call _fnc_compare;
[_calls, "S05", _slotsB] call _fnc_checkJoin;
[_player1, "S05", "client 1", _slotsB] call _fnc_compare;

// ---------------------------------------------------------------- end, client 5 joins afterwards
[_player4, "stop", [5]] call _fnc_ask;
["S06", [{ isNil "storm_core_state" }, 15] call _fnc_waitFor, "storm has ended | on the server"] call _fnc_check;
uiSleep 3;
private _leftServer = (call mptest_fnc_stormSnapshot) select 6;
["S06", _leftServer isEqualTo [], format ["server cleanup | left: %1", _leftServer]] call _fnc_check;
[_player1, "S06", "client 1"] call _fnc_clean;
[_player4, "S06", "client 4"] call _fnc_clean;
[4] call _fnc_leave;

private _player5 = [5, "S06"] call _fnc_join;
if ( isNull _player5 ) exitWith {};
uiSleep 3;
([_player5, "storm"] call _fnc_ask) params ["", ["_revision5", -1], "", "", ["_calls5", ["no answer"]]];
["S06", _revision5 isEqualTo 0 && { _calls5 isEqualTo [] }, format ["client 5 gets no storm | revision %1, calls %2", _revision5, _calls5]] call _fnc_check;
[_player5, "S06", "client 5"] call _fnc_clean;
