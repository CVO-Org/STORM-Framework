#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: takes points off the eye irritation. It can't get lower than the grit in the eyes, see script_component.hpp.
*
* Arguments:
* 0: Points <NUMBER>
*
* Return Value:
* None
*
* Example:
* [10] call storm_sfx_blink_fnc_relieve
*
* Public: No
*/

params ["_points"];

if ( isNil QGVAR(irritation) ) exitWith {};

GVAR(irritation) = (GVAR(irritation) - _points) max GETMGVAR(grit,0) max 0;
