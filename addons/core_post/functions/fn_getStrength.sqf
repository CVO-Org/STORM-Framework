#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns how strong an effect is when a storm holds an intensity. Never below the minimum of the effect preset, but 0 stays 0.
*
* Arguments:
* 0: Effect preset <HASHMAP>
* 1: Intensity, 0..1 <NUMBER>
*
* Return Value:
* Strength, 0..1 <NUMBER>
*
* Example:
* [_preset, 0.2] call storm_core_post_fnc_getStrength
*
* Public: No
*/

params ["_preset", "_intensity"];

if ( _intensity <= 0 ) exitWith { 0 };

_intensity max (_preset get "minimum")
