#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: the crows stop circling. They fly to a plant nearby, calmly, which is their home from then on: there they are a
* flock like any other. Without a plant they leave the area, and nothing is left of them.
*
* Arguments:
* 0: Flock, see storm_fx_avifauna_fnc_addCircle <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_flock] call storm_fx_avifauna_fnc_endCircle
*
* Public: No
*/

params ["_flock"];

if ( !("circle" in _flock) ) exitWith {};

// calmly to a plant, and out of the area if there is none
if ( ([_flock, 5, nil, false] call FUNC(takeOff)) isEqualTo [] ) then {
    [_flock, 4, nil, false] call FUNC(takeOff);
};
