/*
* Author: Zorn
* The placement part of the scenario (dedicated server, scheduled): every client has the same list of places, one that joins late
* gets it too, and one that joins after the end gets nothing. With a type of its own (mptest_fnc_placementType), without a storm.
* Only with the word "placement" in the options of tools\mptest-local.ps1. Meant for a short round of its own, together with "only":
* it starts client 2 and client 3.
* Called by mptest_fnc_scenario and uses its helpers (_fnc_ask, _fnc_check, _fnc_waitFor, _fnc_runner, _fnc_players, _fnc_clientUp)
* and _player1.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call mptest_fnc_scenarioPlacement;
*
* Public: No
*/

#define JOIN_TIMEOUT 180
#define TYPE "mptest_places"

private _fnc_join = {
    params ["_number", "_test"];
    private _before = call _fnc_players;
    (format ["START client%1", _number]) call _fnc_runner;
    private _joined = [{ ((call _fnc_players) - _before) isNotEqualTo [] }, JOIN_TIMEOUT] call _fnc_waitFor;
    [_test, _joined, format ["client %1 joined | %2", _number, _joined]] call _fnc_check;
    if ( !_joined ) exitWith { objNull };
    private _unit = ((call _fnc_players) - _before) select 0;
    [_unit] call _fnc_clientUp;
    uiSleep 5;
    _unit
};

private _fnc_sent = { (storm_core_placement_server getOrDefault [TYPE, createHashMap]) getOrDefault ["sent", []] };

// the list of a client against the one that the server sent
private _fnc_compare = {
    params ["_unit", "_test", "_name"];
    private _sent = call _fnc_sent;
    ([_unit, "placement"] call _fnc_ask) params [["_runs", false], ["_list", []], ["_shown", -1]];
    private _isSame = count _list isEqualTo count _sent && {
        _sent findIf {
            (_list select (_sent find _x)) params ["_position", "_data"];
            _position vectorDistance (_x select 0) > 0.1 || { _data isNotEqualTo (_x select 1) }
        } isEqualTo -1
    };
    [_test, _isSame && { _sent isNotEqualTo [] }, format ["%1 has the list of the server | %2 of %3 places", _name, count _list, count _sent]] call _fnc_check;
    [_test, _runs && { _shown isEqualTo count _sent }, format ["%1 shows all of them | %2, loop %3", _name, _shown, _runs]] call _fnc_check;
};

private _fnc_checkNothing = {
    params ["_unit", "_test", "_name", ["_neverShown", false]];
    ([_unit, "placement"] call _fnc_ask) params [["_runs", true], ["_list", [0]], ["_shown", -1], ["_shows", -1], ["_isStored", true]];
    [_test, !_runs && { _list isEqualTo [] } && { _shown isEqualTo 0 }, format ["%1 has no places | loop %2, list %3, shown %4", _name, _runs, _list, _shown]] call _fnc_check;
    if ( _neverShown ) then {
        [_test, _shows isEqualTo 0 && { !_isStored }, format ["%1 never got any | shown so far %2, stored %3", _name, _shows, _isStored]] call _fnc_check;
    };
};

// ---------------------------------------------------------------- client 1 is there from the start
mptest_placementCount = 6;
[TYPE] call storm_core_placement_fnc_startLoop;
uiSleep 4;
["N01", count (call _fnc_sent) isEqualTo 6, format ["the server finds places around the player | %1 of 6", count (call _fnc_sent)]] call _fnc_check;
[_player1, "N01", "client 1"] call _fnc_compare;

// ---------------------------------------------------------------- client 2 joins late
private _player2 = [2, "N02"] call _fnc_join;
if ( isNull _player2 ) exitWith { mptest_placementCount = 0 };
[_player2, "N02", "client 2, a late joiner"] call _fnc_compare;

// ---------------------------------------------------------------- the list changes while both are there
private _before = +(call _fnc_sent);
mptest_placementCount = 10;
private _changed = [{ (call _fnc_sent) isNotEqualTo _before }, 10] call _fnc_waitFor;
["N01", _changed, format ["the list changes | %1 places before, %2 now", count _before, count (call _fnc_sent)]] call _fnc_check;
uiSleep 3;
[_player1, "N01", "client 1 after a change"] call _fnc_compare;
[_player2, "N01", "client 2 after a change"] call _fnc_compare;

// ---------------------------------------------------------------- the end
mptest_placementCount = 0;
private _ended = [{ !(TYPE in storm_core_placement_server) }, 10] call _fnc_waitFor;
["N03", _ended, format ["the loop of the server ends | %1", _ended]] call _fnc_check;
uiSleep 3;
(call mptest_fnc_placementClient) params ["_runs", "", "", "_shows", "_isStored"];
["N03", !_runs && { _shows isEqualTo 0 }, format ["a dedicated server never shows places | loop %1, shown so far %2", _runs, _shows]] call _fnc_check;
["N03", !_isStored, format ["nothing stored for late joiners | %1", _isStored]] call _fnc_check;
[_player1, "N03", "client 1"] call _fnc_checkNothing;
[_player2, "N03", "client 2"] call _fnc_checkNothing;

// ---------------------------------------------------------------- client 3 joins after the end, client 2 makes room for it
private _count = count (call _fnc_players);
"STOP client2" call _fnc_runner;
[{ count (call _fnc_players) < _count }, 60] call _fnc_waitFor;
private _player3 = [3, "N03"] call _fnc_join;
if ( isNull _player3 ) exitWith {};
[_player3, "N03", "client 3, joined after the end", true] call _fnc_checkNothing;
