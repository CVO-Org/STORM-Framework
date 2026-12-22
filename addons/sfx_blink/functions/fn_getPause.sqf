#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates the time from one blink to the next. The stronger the storm, the shorter, but never below the shortest pause.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Intensity, 0 to 1 <NUMBER>
* 2: Factor that makes the pauses irregular <NUMBER>
*
* Return Value:
* Seconds <NUMBER>
*
* Example:
* [_preset, 0.5, 1.2] call storm_sfx_blink_fnc_getPause
*
* Public: No
*/

params ["_preset", "_intensity", "_variation"];

private _pause = linearConversion [0, 1, _intensity, _preset get "pausemax", _preset get "pausemin", true];

(_pause * _variation) max MIN_PAUSE
