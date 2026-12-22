#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: lets lightning strike. Chooses everything that has to look the same for all players, and does the damage.
*
* Arguments:
* 0: Position ASL <ARRAY>
* 1: Effect preset <STRING>
*
* Return Value:
* None
*
* Example:
* [getPosASL player, "storm_sfx_lightning_NonLethal"] call storm_sfx_lightning_fnc_handleStrike
*
* Public: No
*/

params ["_position", "_name"];

private _values = [_name] call FUNC(getValues);
if ( count _values isEqualTo 0 ) exitWith {};

private _bolt = selectRandom ["Lightning1_F", "Lightning2_F"];
private _thunder = selectRandom [QGVAR(Thunder1), QGVAR(Thunder2), QGVAR(Thunder3)];
[QGVAR(show), [_position, _bolt, random 360, _thunder]] call CBA_fnc_globalEvent;

[_position, _values] call FUNC(damageArea);
