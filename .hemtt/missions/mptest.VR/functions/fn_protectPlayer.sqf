/*
* Author: Zorn
* Nothing may hurt the player of this client, in every unattended round (scheduled). Wounds are measured on AI units.
* The reference doesn't say whether allowDamage also covers drowning and falling. So a player over water is brought to land,
* and everyone is put on the ground. A player who dies anyway is a FAIL in the log, with everything that can tell why. A player who
* respawns is protected again.
* setDamage and a forced respawn also kill a protected player. ACE then gives "#scripted" as the cause: it wasn't ACE that killed the
* unit. So the respawn button of the pause menu is off (description.ext). The keyboard isn't blocked.
* Every strike, every respawn and every time the pause menu opens is a line in the log too. Each line starts with the time in UTC.
* Called from initPlayerLocal.sqf when the server has set mptest_protectPlayers (mptest_fnc_scenario).
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] spawn mptest_fnc_protectPlayer;
*
* Public: No
*/

if ( !hasInterface || { !canSuspend } ) exitWith {};

// the unit of a joining player belongs to the server for the first frames, and a change of the owner ends the protection
waitUntil { uiSleep 0.05; !isNull player && { local player } };

player allowDamage false;

// every strike that this client sees
["storm_sfx_lightning_show", {
    params ["_position"];
    mptest_lastStrike = [_position, diag_tickTime];
    ["N05", "INFO", format ["2P a strike | at %1 (ASL), %2 m away from the player", _position, ((getPosASL player) vectorDistance _position) toFixed 1]] call mptest_fnc_log;
}] call CBA_fnc_addEventHandler;

[missionNamespace, "OnGameInterrupt", {
    ["N05", "INFO", "2P the pause menu opens"] call mptest_fnc_log;
}] call BIS_fnc_addScriptedEventHandler;

// The handler of ACE runs before the one below, and allows damage for a dead unit. This event comes right before that
["ace_medical_death", {
    params ["_unit"];
    if ( _unit isEqualTo player ) then { mptest_deathState = [isDamageAllowed _unit, local _unit] };
}] call CBA_fnc_addEventHandler;

// both handlers stay with the player after a respawn
player addEventHandler ["Killed", {
    private _arguments = _this;
    params ["_unit"];
    mptest_deaths = (missionNamespace getVariable ["mptest_deaths", 0]) + 1;

    private _state = missionNamespace getVariable ["mptest_deathState", []];
    private _source = ["now", "before ACE"] select (_state isNotEqualTo []);
    if ( _state isEqualTo [] ) then { _state = [isDamageAllowed _unit, local _unit] };
    mptest_deathState = nil;

    private _strike = "none";
    if ( !isNil "mptest_lastStrike" ) then {
        mptest_lastStrike params ["_position", "_time"];
        _strike = format ["%1 s ago, %2 m away", (diag_tickTime - _time) toFixed 2, ((getPosASL _unit) vectorDistance _position) toFixed 1];
    };

    ["N05", "FAIL", format ["2P the player died | at %1, over water %2, can be hurt %3, local %4 (%5), pause menu open %6, last strike: %7, cause (ACE) %8, UTC %9, arguments %10",
        getPosATL _unit, surfaceIsWater getPosATL _unit, _state select 0, _state select 1, _source, !isNull findDisplay 49, _strike,
        _unit getVariable ["ace_medical_causeOfDeath", "-"], systemTimeUTC, _arguments]] call mptest_fnc_log;
}];

player addEventHandler ["Respawn", {
    private _arguments = _this;
    params ["_unit"];
    _unit allowDamage false;
    mptest_deathState = nil;
    ["N05", "INFO", format ["2P respawn, protected again | can be hurt %1, local %2, arguments %3", isDamageAllowed _unit, local _unit, _arguments]] call mptest_fnc_log;
}];

private _place = getPosATL player;
if ( surfaceIsWater _place ) then { _place = missionNamespace getVariable ["mptest_safeStart", []] };
if ( _place isEqualTo [] ) exitWith {};
player setPosATL [_place select 0, _place select 1, 0];
