#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates the pause between two failures of the devices.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Current intensity, 0 to 1 <NUMBER>
* 2: Factor for this pause <NUMBER>
*
* Return Value:
* Seconds, never less than 3 <NUMBER>
*
* Example:
* [storm_sfx_interference_preset, 0.5, 1.2] call storm_sfx_interference_fnc_getFailurePause
*
* Public: No
*/

params ["_preset", "_intensity", "_variation"];

private _pause = linearConversion [0, 1, _intensity, _preset get "failurepausemax", _preset get "failurepausemin", true];

(_pause * _variation) max MIN_PAUSE
