#include "..\script_component.hpp"

/*
* Author: Zorn
* Turns the two directions of an upright object around an axis.
*
* Arguments:
* 0: Axis, length 1 <ARRAY>
* 1: Degrees <NUMBER>
*
* Return Value:
* [vectorDir, vectorUp] <ARRAY>
*
* Example:
* [[1, 0, 0], 90] call storm_sfx_debris_fnc_rotate
*
* Public: No
*/

params ["_axis", "_angle"];

// Rodrigues' rotation formula
[[0, 1, 0], [0, 0, 1]] apply {
    (_x vectorMultiply cos _angle)
        vectorAdd ((_axis vectorCrossProduct _x) vectorMultiply sin _angle)
        vectorAdd (_axis vectorMultiply ((_axis vectorDotProduct _x) * (1 - cos _angle)))
}
