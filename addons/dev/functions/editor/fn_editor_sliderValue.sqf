#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The value of an entry for a position of its slider, or the other way round. Both are the same, except for entries with scale "log": there
* the slider goes from 0 to 1, with fine steps for small values and large ones for large values.
*
* Arguments:
* 0: Definition of the entry, from CfgStorm_Effects >> <effect> >> entries <HASHMAP>
* 1: Position of the slider, or the value <NUMBER>
* 2: The other way round: position of a value <BOOL> (default: false)
*
* Return Value:
* Value within the limits and rounded to the step, or position <NUMBER>
*
* Example:
* [_definition, 0.5] call storm_dev_fnc_editor_sliderValue
*
* Public: No
*/

params ["_definition", "_number", ["_toPosition", false]];

private _min = _definition get "min";
private _max = _definition get "max";
private _step = _definition getOrDefault ["step", 0.01];
private _log = (_definition getOrDefault ["scale", ""]) == "log";

if ( _toPosition ) exitWith {
    if ( _log ) then { ln ((_number max _min min _max) / _min) / ln (_max / _min) } else { _number }
};

if ( _log ) then {
    _number = _min * exp (_number * ln (_max / _min));
    // two digits: 13, 130, 1300
    _step = _step max 10 ^ (floor log _number - 1);
};

// the limits aren't always a multiple of the step
(parseNumber (((round (_number / _step)) * _step) toFixed 6)) max _min min _max
