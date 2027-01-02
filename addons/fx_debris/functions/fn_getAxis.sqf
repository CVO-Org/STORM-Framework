#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: the way that all objects of a storm have in common. They fly side by side, so their ways never cross. Seen from the ground
* they seem to come from one point far away, like real meteors.
*
* Notes:
* - Only for presets with a "spread" below 180. The numbers from 0 to 1 are the place between the smallest and largest value of the preset.
*
* Arguments:
* None
*
* Return Value:
* [direction it comes from in degrees, tilt, speed, height, the last three from 0 to 1]. By chance if no storm has debris <ARRAY>
*
* Example:
* [] call storm_sfx_debris_fnc_getAxis
*
* Public: No
*/

if ( isNil QGVAR(axis) ) exitWith { [random 360, random 1, random 1, random 1] };
GVAR(axis)
