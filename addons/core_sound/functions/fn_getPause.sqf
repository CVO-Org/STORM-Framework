#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates the pause between the end of a sound and the next one. The stronger the storm, the shorter.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Intensity, limited to 0..1 <NUMBER>
*
* Return Value:
* Seconds <NUMBER>
*
* Example:
* [_preset, 0.5] call storm_core_sound_fnc_getPause
*
* Public: No
*/

params ["_preset", "_intensity"];

linearConversion [0, 1, _intensity, _preset get "pausemax", _preset get "pausemin", true]
