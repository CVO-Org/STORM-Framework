#include "..\script_macros.hpp"

/*
* Author: Zorn
* Runs all passes and quits. The lines with "[ AUTOTEST ]" are for tools\autotest.ps1, which starts the game and waits for it.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] spawn aibattle_fnc_run;
*
* Public: No
*/

waitUntil { !isNull player && { time > 0 } };
if ( isClass (configFile >> "CfgPatches" >> "cba_settings") ) then {
    waitUntil { missionNamespace getVariable ["cba_settings_ready", false] };
};

private _utc = systemTimeUTC apply { [str _x, "0" + str _x] select (_x < 10) };
aibattle_run = format ["B%1%2%3T%4%5%6", _utc select 0, _utc select 1, _utc select 2, _utc select 3, _utc select 4, _utc select 5];
aibattle_options = call aibattle_fnc_options;
aibattle_pass = 0;
aibattle_count = 0;
aibattle_battles = [];
private _passes = aibattle_options get "passes";

// the player stands in the corner of the map, out of everyone's sight. The fog follows their height, the map is flat
player allowDamage false;
player setCaptive true;
player hideObject true;
player enableSimulation false;

setViewDistance VIEW_DISTANCE;
setObjectViewDistance VIEW_DISTANCE;
setDate [2035, 6, 21, 10, 0];
0 setOvercast 0;
0 setRain 0;
0 setFog 0;
forceWeatherChange;
setWind [0, 0, true];

["ace_unconscious", {
    params ["_unit", "_unconscious"];
    if ( _unconscious && { !isNil { _unit getVariable "aibattle_battle" } } ) then { [_unit] call aibattle_fnc_out };
}] call CBA_fnc_addEventHandler;

[
    "start", aibattle_run, "passes " + str count _passes, "battles " + str (aibattle_options get "battles"),
    "timeLimit " + str (aibattle_options get "timeLimit"), "silence " + str (aibattle_options get "silence"),
    "skill " + str SKILL, "classes " + str DISTANCE_CLASSES, "ace " + str isClass (configFile >> "CfgPatches" >> "ace_medical"),
    "version " + getText (configFile >> "CfgPatches" >> "storm_main" >> "versionStr")
] call aibattle_fnc_log;
diag_log text format ["[ AUTOTEST ] [ INIT     ] AI battles: %1 passes with %2 battles each", count _passes, aibattle_options get "battles"];

private _good = 0;
{
    _x params [["_condition", "", [""]], ["_intensity", 0, [0]]];
    aibattle_pass = _forEachIndex + 1;
    private _before = aibattle_count;
    hintSilent format ["AI battles: pass %1 of %2\n%3, %4 %5", aibattle_pass, count _passes, _condition, round (_intensity * 100), "%"];

    private _ok = [_condition, _intensity] call aibattle_fnc_pass;
    _ok = _ok && { aibattle_count - _before isEqualTo (aibattle_options get "battles") };
    if ( _ok ) then { _good = _good + 1 };
    diag_log text format ["[ AUTOTEST ] [ %1 ] pass %2: %3 at %4 %5", ["FAIL    ", "PASS    "] select _ok, aibattle_pass, _condition, round (_intensity * 100), "%"];
} forEach _passes;

["done", aibattle_run, str aibattle_count] call aibattle_fnc_log;
diag_log text format ["[ AUTOTEST ] [ DONE     ] %1 / %2 successful - failed: %3 - skipped: 0", _good, count _passes, count _passes - _good];

uiNamespace setVariable ["aibattle_done", true];
endMission "END1";
uiSleep 10;
forceEnd;
