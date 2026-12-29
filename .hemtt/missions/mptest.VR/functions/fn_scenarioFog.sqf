/*
* Author: Zorn
* The fog part of the scenario (dedicated server, scheduled): dynamic fog on all clients, holding it, a client that joins during it,
* and back. Only with the word "fog" in the options of tools\mptest-local.ps1.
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
* call mptest_fnc_scenarioFog;
*
* Public: No
*/

#define JOIN_TIMEOUT 180
// clients only get multiples of 1/127 for the decay, see WEATHER-ENGINE.md
#define BEFORE [0.05, 0.0157, 20]

// fogParams of a client against what they should be. Clients get rounded values
private _fnc_fog = {
    params ["_unit", "_test", "_name", "_expected"];
    private _got = ([_unit, "fog"] call _fnc_ask) param [0, [-1, -1, -1]];
    private _ok = abs ((_got select 0) - (_expected select 0)) < 0.02 && { abs ((_got select 1) - (_expected select 1)) < 0.002 } && { abs ((_got select 2) - (_expected select 2)) < 10 };
    [_test, _ok, format ["%1 | %2, expected %3, server %4", _name, _got, _expected, fogParams]] call _fnc_check;
};

// the client that the weather part leaves behind: more than three at once don't fit into memory
if ( "weather" in mptest_options ) then {
    private _count = count (call _fnc_players);
    "STOP client7" call _fnc_runner;
    [{ count (call _fnc_players) < _count }, 60] call _fnc_waitFor;
};

// ---------------------------------------------------------------- dynamic fog, above the ground of the players
0 setFog BEFORE;
uiSleep 25;
[_player1, "F01", "client 1 before", BEFORE] call _fnc_fog;

["mptest_storm_Fog", 40, 1] call storm_core_fnc_request;
uiSleep 20;
["F01", "INFO", format ["2P halfway | client %1, server %2", [_player1, "fog"] call _fnc_ask, fogParams]] call mptest_fnc_log;
uiSleep 40;
private _altitude = [] call storm_fx_weather_fnc_getPlayerAltitude;
["F01", abs (_altitude - (getTerrainHeightASL getPosASL _player1)) < 1, format ["the server knows the altitude of the players | %1", _altitude]] call _fnc_check;
private _expected = [13, 0.0157, _altitude] call storm_core_fnc_getFogParams;
[_player1, "F01", "client 1 fog of the storm", _expected] call _fnc_fog;
uiSleep 60;
[_player1, "F01", "client 1 a minute later", _expected] call _fnc_fog;

// ---------------------------------------------------------------- client 8 joins during it
private _before = call _fnc_players;
"START client8" call _fnc_runner;
private _joined = [{ ((call _fnc_players) - _before) isNotEqualTo [] }, JOIN_TIMEOUT] call _fnc_waitFor;
["F02", _joined, format ["client 8 joined | %1", _joined]] call _fnc_check;
if ( !_joined ) exitWith {};
private _player8 = ((call _fnc_players) - _before) select 0;
[_player8] call _fnc_clientUp;
uiSleep 20;
[_player8, "F02", "late joiner fog of the storm", _expected] call _fnc_fog;

// ---------------------------------------------------------------- back
[30] call storm_core_fnc_stop;
["F03", [{ isNil "storm_core_state" }, 45] call _fnc_waitFor, "storm has ended | on the server"] call _fnc_check;
uiSleep 25;
[_player1, "F03", "client 1 after", BEFORE] call _fnc_fog;
[_player8, "F03", "client 8 after", BEFORE] call _fnc_fog;
["F03", isNil "storm_fx_weather_fog" && { isNil "storm_fx_weather_fogBaseline" }, "nothing left |"] call _fnc_check;
