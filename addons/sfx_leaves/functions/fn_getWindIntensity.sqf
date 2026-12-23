#include "..\script_component.hpp"

/*
* Author: Zorn
* Intensity of the background leaves from the wind: 0 at windMin of the preset, 1 at windMax.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Wind speed in m/s <NUMBER> (default: speed of the current wind)
*
* Return Value:
* Intensity, 0..1 <NUMBER>
*
* Example:
* [["storm_sfx_leaves_Breeze"] call storm_sfx_leaves_fnc_getValues] call storm_sfx_leaves_fnc_getWindIntensity
*
* Public: No
*/

params ["_values", ["_speed", vectorMagnitude wind]];

private _min = _values get "windmin";
private _max = _values get "windmax";
if ( _max <= _min ) exitWith { parseNumber (_speed >= _min) };

linearConversion [_min, _max, _speed, 0, 1, true]
