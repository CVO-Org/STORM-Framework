/*
* Author: Zorn
* The module part of the scenario (dedicated server, scheduled): two storm modules of the mission with triggers, a client that joins
* during the storm, and a client that is a Zeus and changes the storm with the dialog.
* Only with the word "modules" in the options of tools\mptest-local.ps1.
* Called by mptest_fnc_scenario and uses its helpers (_fnc_ask, _fnc_check, _fnc_waitFor, _fnc_runner, _fnc_players, _fnc_clientUp)
* and _player1.
*
* The modules are in mission.sqm. Their triggers wait for mptest_moduleStart and mptest_moduleStop:
* - start: mptest_storm_A, 300 seconds, 80 percent, with the fog and the AI skill of two modules that make effect presets
* - stop: 5 seconds
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call mptest_fnc_scenarioModules;
*
* Public: No
*/

#define JOIN_TIMEOUT 180
#define SLOT_ALL "mptest_all_mptest_fx_All"

private _fnc_compareModule = {
    params ["_unit", "_test", "_name"];
    ([_unit, "storm"] call _fnc_ask) params [["_time", -1], ["_revision", -1], ["_preset", "?"], ["_active", []], "", ["_updates", []]];
    private _state = missionNamespace getVariable ["storm_core_state", createHashMap];
    private _ok = _revision isEqualTo storm_core_revision && { _preset isEqualTo (_state get "preset") } && { SLOT_ALL in _active };
    [_test, _ok, format ["%1 has the storm | revision %2, server %3, preset '%4', slots %5", _name, _revision, storm_core_revision, _preset, _active]] call _fnc_check;

    (_updates param [_updates findIf { (_x select 0) isEqualTo SLOT_ALL }, ["", -1, -1]]) params ["", "_intensity", "_updateTime"];
    private _expected = if ( count _state isEqualTo 0 ) then { -2 } else { [_state, SLOT_ALL, _updateTime] call storm_core_fnc_getIntensity };
    [_test, abs (_intensity - _expected) < 0.001, format ["%1 intensity | %2, server %3", _name, _intensity, _expected]] call _fnc_check;
};

// what a client knows about the effect presets of the modules. The current values change slowly, so they are only close
private _fnc_comparePresets = {
    params ["_unit", "_name"];
    ([_unit, "presets"] call _fnc_ask) params [["_sent", []], ["_visibility", -2], ["_general", -2], ["_fog", -2], ["_factor", -2]];
    ["M05", _sent isEqualTo ["mptest_modulefog", "mptest_moduleskill"], format ["%1 gets them with the state | %2", _name, _sent]] call _fnc_check;
    ["M05", abs (_visibility - 42) < 0.001 && { abs (_general - 0.6) < 0.001 }, format ["%1 has their values | fog %2, skill %3", _name, _visibility, _general]] call _fnc_check;
    private _serverFog = fogParams select 0;
    private _serverFactor = (missionNamespace getVariable ["storm_sfx_skill_factors", []]) param [0, -1];
    ["M05", abs (_fog - _serverFog) < 0.03 && { abs (_factor - _serverFactor) < 0.03 }, format ["%1 uses them | fog %2, server %3, skill factor %4, server %5", _name, _fog, _serverFog, _factor, _serverFactor]] call _fnc_check;
};

// clients that other parts leave behind: more than three at once don't fit into memory
{ ("STOP client" + _x) call _fnc_runner } forEach ["5", "7", "8"];
[{ count (call _fnc_players) <= 1 }, 60] call _fnc_waitFor;

if ( isNull _player1 ) exitWith { ["M01", false, "client 1 is there | no"] call _fnc_check };
[{ isNil "storm_core_state" }, 15] call _fnc_waitFor;

// ---------------------------------------------------------------- module of the mission, started by a trigger
private _modules = entities "storm_modules_Storm";
["M01", count _modules isEqualTo 2, format ["modules of the mission | %1", _modules apply { [_x getVariable "Action", _x getVariable "Preset", _x getVariable "Duration", _x getVariable "Intensity"] }]] call _fnc_check;
["M01", isNil "storm_core_state", "waits for the trigger |"] call _fnc_check;

private _revision = storm_core_revision;
mptest_moduleStart = true;
private _started = [{ !isNil "storm_core_state" }, 20] call _fnc_waitFor;
["M01", _started, "the trigger starts the storm |"] call _fnc_check;
if ( !_started ) exitWith {};

private _to = ((storm_core_state get "slots") get SLOT_ALL) select 3;
private _duration = (storm_core_state get "timeEnd") - (storm_core_state get "timeStart");
["M01", (storm_core_state get "preset") isEqualTo "mptest_storm_A" && { abs (_to - 0.8) < 0.001 } && { abs (_duration - 300) < 0.1 }, format ["values of the module | %1, %2, %3 s", storm_core_state get "preset", _to, _duration]] call _fnc_check;
uiSleep 5;
["M01", storm_core_revision isEqualTo (_revision + 1), format ["one request | revision %1 -> %2", _revision, storm_core_revision]] call _fnc_check;
[_player1, "M01", "client 1"] call _fnc_compareModule;

private _used = values (storm_core_state get "slots") apply { _x select 1 };
["M05", "mptest_moduleFog" in _used && { "mptest_moduleSkill" in _used }, format ["the storm uses the presets of the modules | %1", _used]] call _fnc_check;
[_player1, "client 1"] call _fnc_comparePresets;

// ---------------------------------------------------------------- client 9 joins during it
private _before = call _fnc_players;
"START client9" call _fnc_runner;
private _joined = [{ ((call _fnc_players) - _before) isNotEqualTo [] }, JOIN_TIMEOUT] call _fnc_waitFor;
["M02", _joined, "client 9 joined |"] call _fnc_check;
if ( !_joined ) exitWith {};
private _player9 = ((call _fnc_players) - _before) select 0;
[_player9] call _fnc_clientUp;
uiSleep 5;
["M02", storm_core_revision isEqualTo (_revision + 1), format ["the join starts no module again | revision %1", storm_core_revision]] call _fnc_check;
[_player9, "M02", "late joiner"] call _fnc_compareModule;
[_player9, "late joiner"] call _fnc_comparePresets;

// ---------------------------------------------------------------- client 1 is a Zeus and uses the dialog
private _curator = (createGroup [sideLogic, true]) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
_player1 assignCurator _curator;
_revision = storm_core_revision;
([_player1, "module", ["mptest_storm_B", 1, 50], 60] call _fnc_ask) params [["_opened", false], ["_listed", false], ["_closed", false], ["_gone", false], ["_fogListed", false]];
["M03", _opened && _listed && _closed && _gone, format ["dialog of a Zeus | opened %1, storm in the list %2, closed %3, module gone %4", _opened, _listed, _closed, _gone]] call _fnc_check;

["M05", _fogListed, "the Zeus can choose the fog of the module |"] call _fnc_check;

[{ storm_core_revision > _revision }, 10] call _fnc_waitFor;
_to = ((storm_core_state get "slots") get SLOT_ALL) select 3;
_duration = (storm_core_state get "timeEnd") - (storm_core_state get "timeStart");
["M03", (storm_core_state get "preset") isEqualTo "mptest_storm_B" && { abs (_to - 0.5) < 0.001 } && { abs (_duration - 60) < 0.1 }, format ["request arrives | %1, %2, %3 s", storm_core_state get "preset", _to, _duration]] call _fnc_check;
uiSleep 5;
["M03", storm_core_revision isEqualTo (_revision + 1), format ["one request | revision %1 -> %2", _revision, storm_core_revision]] call _fnc_check;
["M03", count (entities "storm_modules_Storm") isEqualTo 2, "only the modules of the mission are left |"] call _fnc_check;
[_player1, "M03", "client 1"] call _fnc_compareModule;
[_player9, "M03", "client 9"] call _fnc_compareModule;

// the new storm doesn't use them, but they are still fading out
[_player9, "client 9 after the change"] call _fnc_comparePresets;

// ---------------------------------------------------------------- the other module ends it
mptest_moduleStop = true;
["M04", [{ isNil "storm_core_state" }, 40] call _fnc_waitFor, "the second module ends the storm |"] call _fnc_check;
uiSleep 3;
{
    _x params ["_unit", "_name"];
    private _left = ([_unit, "storm"] call _fnc_ask) param [6, ["no answer"]];
    ["M04", _left isEqualTo [], format ["%1 cleanup | left: %2", _name, _left]] call _fnc_check;
} forEach [ [_player1, "client 1"], [_player9, "client 9"] ];

unassignCurator _curator;
deleteVehicle _curator;
