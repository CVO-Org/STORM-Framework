#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates the skill factors of a preset at an intensity. Intensity 0 gives 1 for all skills.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Intensity, 0..1 <NUMBER>
*
* Return Value:
* Factors in the order of SUB_SKILLS <ARRAY>
*
* Example:
* [_preset, 0.5] call storm_fx_ai_skill_fnc_getFactors
*
* Public: No
*/

params ["_preset", "_intensity"];

SUB_SKILLS apply {
    private _factor = _preset getOrDefault [toLowerANSI _x, 1];
    1 + (_factor - 1) * _intensity
}
