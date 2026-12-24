#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the values of a lightning preset with the distances and the spread of this moment. They move from the values
* for the start of the storm to those at its highest intensity.
*
* Arguments:
* 0: Values of the preset, from storm_sfx_lightning_fnc_getValues <HASHMAP>
* 1: Progress, 0 at the start of the storm, 1 at its highest intensity <NUMBER>
*
* Return Value:
* A copy of the values with "distancemin", "distancemax" and "spread" of this moment <HASHMAP>
*
* Example:
* [_values, 0.5] call storm_sfx_lightning_fnc_getArea
*
* Public: No
*/

params ["_values", "_progress"];

private _now = +_values;
{
    _x params ["_key", "_startKey"];
    private _full = _values get _key;
    private _start = _values getOrDefault [_startKey, -1];
    if ( _start < 0 ) then { _start = _full };
    _now set [_key, linearConversion [0, 1, _progress, _start, _full, true]];
} forEach [["distancemin", "distanceminstart"], ["distancemax", "distancemaxstart"], ["spread", "spreadstart"]];

_now
