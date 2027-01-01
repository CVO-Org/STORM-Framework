#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates the wind at an intensity: baseline + (wind of the preset - baseline) * intensity. The direction stays the one of the baseline.
*
* Arguments:
* 0: Wind speed of the preset in m/s, "" if it doesn't set one <NUMBER, STRING>
* 1: Intensity, 0..1 <NUMBER>
* 2: Wind from before the storm <ARRAY>
*
* Return Value:
* Wind, the one from before the storm if the preset doesn't set a speed <ARRAY>
*
* Example:
* [15, 0.5, wind] call storm_fx_wind_fnc_getTarget
*
* Public: No
*/

params ["_speed", "_intensity", "_base"];

if !( _speed isEqualType 0 ) exitWith { _base };

// without wind there is no direction to keep
private _direction = [vectorNormalized _base, [sin windDir, cos windDir, 0]] select (vectorMagnitude _base < 0.1);
private _difference = (_direction vectorMultiply _speed) vectorDiff _base;

_base vectorAdd (_difference vectorMultiply _intensity)
