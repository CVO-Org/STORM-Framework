/*
* Author: Zorn
* Nothing may hurt the player of this client, for parts of the scenario that need no wounds (scheduled).
* The reference doesn't say whether allowDamage also covers drowning and falling. So a player over water is brought to land,
* and everyone is put on the ground. A player who dies anyway is a FAIL in the log.
* Called from initPlayerLocal.sqf while the server has set mptest_protectPlayers, and with false when the part is over.
*
* Arguments:
* 0: Protect <BOOL> (default: true)
*
* Return Value:
* None
*
* Example:
* [] spawn mptest_fnc_protectPlayer;
*
* Public: No
*/

params [ ["_isProtected", true, [true]] ];

if ( !hasInterface || { !canSuspend } ) exitWith {};

// the unit of a joining player belongs to the server for the first frames, and a change of the owner ends the protection
waitUntil { uiSleep 0.05; !isNull player && { local player } };

player allowDamage !_isProtected;

if ( !isNil "mptest_killedHandler" ) then {
    player removeEventHandler ["Killed", mptest_killedHandler];
    mptest_killedHandler = nil;
};
if ( !_isProtected ) exitWith {};

mptest_killedHandler = player addEventHandler ["Killed", {
    params ["_unit"];
    mptest_deaths = (missionNamespace getVariable ["mptest_deaths", 0]) + 1;
    ["N05", "FAIL", format ["2P the player died | at %1, over water %2", getPosATL _unit, surfaceIsWater getPosATL _unit]] call mptest_fnc_log;
}];

private _place = getPosATL player;
if ( surfaceIsWater _place ) then { _place = missionNamespace getVariable ["mptest_safeStart", []] };
if ( _place isEqualTo [] ) exitWith {};
player setPosATL [_place select 0, _place select 1, 0];
