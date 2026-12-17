/*
* Author: Zorn
* The particle part of the scenario (dedicated server, scheduled): the moving sand of Sandstorm_Drift on a client, the change
* between day and night during a storm, and a client that joins at night. Only with the word "particle" in the options of
* tools\mptest-local.ps1.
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
* call mptest_fnc_scenarioParticle;
*
* Public: No
*/

#define JOIN_TIMEOUT 180
// presets of the storm, and all of their sources: 8 bands, 2 veils, 2 high groups and 4 presets with a single one
#define PRESETS 7
#define SOURCES 16
// haze, bands, veils and three groups. The grains are the same at night
#define WITH_NIGHT 6

// the sources of a client, after it had time to get the date of the server
private _fnc_particles = {
    params ["_unit", "_test", "_name", "_night"];
    private _answer = [_unit, "particles", [_night], 60] call _fnc_ask;
    _answer params [["_presets", -1], ["_sources", -1], ["_changed", -1], ["_isNight", !_night], ["_far", -1]];
    [_test, _isNight isEqualTo _night, format ["%1 time of day | night %2, expected %3", _name, _isNight, _night]] call _fnc_check;
    [_test, _presets == PRESETS && { _sources == SOURCES }, format ["%1 sources | %2 presets, %3 sources", _name, _presets, _sources]] call _fnc_check;
    [_test, _changed == ([0, WITH_NIGHT] select _night), format ["%1 particles of the night | %2 presets", _name, _changed]] call _fnc_check;
    [_test, _far == 0, format ["%1 places around the player | %2 too far away", _name, _far]] call _fnc_check;
};

setDate [2035, 6, 21, 12, 0];
["storm_presets_Sandstorm_Drift", 10, 1] call storm_core_fnc_request;
uiSleep 15;
["P01", isNil "storm_fx_particle_sources", "no sources on the server |"] call _fnc_check;
[_player1, "P01", "client 1 by day", false] call _fnc_particles;

// ---------------------------------------------------------------- night during the storm
setDate [2035, 6, 21, 0, 0];
[_player1, "P02", "client 1 at night", true] call _fnc_particles;

// ---------------------------------------------------------------- client 2 joins at night
private _before = call _fnc_players;
"START client2" call _fnc_runner;
private _joined = [{ ((call _fnc_players) - _before) isNotEqualTo [] }, JOIN_TIMEOUT] call _fnc_waitFor;
["P03", _joined, format ["client 2 joined | %1", _joined]] call _fnc_check;
if ( !_joined ) exitWith {};
private _player2 = ((call _fnc_players) - _before) select 0;
[_player2] call _fnc_clientUp;
uiSleep 10;
[_player2, "P03", "late joiner at night", true] call _fnc_particles;

// ---------------------------------------------------------------- day again, then the end
setDate [2035, 6, 21, 12, 0];
[_player1, "P04", "client 1 by day again", false] call _fnc_particles;
[_player2, "P04", "client 2 by day", false] call _fnc_particles;

[10] call storm_core_fnc_stop;
["P05", [{ isNil "storm_core_state" }, 30] call _fnc_waitFor, "storm has ended | on the server"] call _fnc_check;
uiSleep 5;
{
    private _left = ([_x, "particles", [false], 60] call _fnc_ask) param [1, -1];
    ["P05", _left == 0, format ["client %1 cleanup | %2 sources left", _forEachIndex + 1, _left]] call _fnc_check;
} forEach [_player1, _player2];
