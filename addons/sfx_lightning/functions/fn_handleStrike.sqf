#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: lets lightning strike. Chooses everything that has to look the same for all players, and does the damage.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Effect preset <STRING>
* 2: Thunder of the last strike, not to be played again <ARRAY> (default: [])
*
* Return Value:
* Thunder of this strike, near, in the middle and far away. Empty if the preset was rejected <ARRAY>
*
* Example:
* [getPosASL player, "storm_sfx_lightning_NonLethal"] call storm_sfx_lightning_fnc_handleStrike
*
* Public: No
*/

params ["_position", "_name", ["_last", []]];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith { [] };

private _bolt = selectRandom ["Lightning1_F", "Lightning2_F"];
// one thunder of each pool, not the one of the last strike
private _thunder = [];
{ _thunder pushBack selectRandom (_x - [_last param [_forEachIndex, ""]]) } forEach THUNDER_POOLS;
private _pitch = THUNDER_PITCH_MIN + random (THUNDER_PITCH_MAX - THUNDER_PITCH_MIN);
private _fire = [_position, _values get "fire"] call FUNC(getFire);
[QGVAR(show), [_position, _bolt, random 360, _thunder, _pitch, _fire, _values get "mark"]] call CBA_fnc_globalEvent;

[_position, _values] call FUNC(damageArea);

_thunder
