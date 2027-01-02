#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns how much the player is shielded from the wind: in a building, or in a closed vehicle.
*
* Arguments:
* 0: Object that client effects follow <OBJECT>
*
* Return Value:
* 0 is outside, 1 is inside <NUMBER>
*
* Example:
* [[] call storm_core_fnc_getFollowObject] call storm_core_sound_fnc_getInside
*
* Public: No
*/

params ["_object"];

if ( _object isKindOf "CAManBase" ) exitWith { insideBuilding _object };

// a camera, or a vehicle that the player isn't in
if ( isNull _object || { objectParent player isNotEqualTo _object } ) exitWith { 0 };

[1, 0] select ([player] call EFUNC(core,isOutside))
