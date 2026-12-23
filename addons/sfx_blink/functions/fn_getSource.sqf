#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: how fast the eyes get irritated right now, and which preset sets the look of the blinks. The storm drives it
* through its slot, the background setting through the wind. The stronger rate counts, nothing is added up.
*
* Arguments:
* 0: Wind speed in m/s <NUMBER> (default: speed of the current wind)
*
* Return Value:
* [points per second, values of the preset, intensity], [0, empty HashMap, 0] if nothing irritates the eyes <ARRAY>
*
* Example:
* [] call storm_sfx_blink_fnc_getSource
*
* Public: No
*/

params [ ["_speed", vectorMagnitude wind] ];

private _best = [0, createHashMap];

{
    private _preset = _y get "preset";
    private _rate = (_preset get "irritation") * (_y get "intensity");
    if ( _rate > (_best select 0) ) then { _best = [_rate, _preset, _y get "intensity"] };
} forEach GETMGVAR(slots,createHashMap);

if ( SET(background) ) then {
    private _preset = [QGVAR(Wind)] call FUNC(getValues);
    private _intensity = linearConversion [_preset get "windmin", _preset get "windmax", _speed, 0, 1, true];
    private _rate = (_preset get "irritation") * _intensity;
    if ( _rate > (_best select 0) ) then { _best = [_rate, _preset, _intensity] };
};

_best params ["_rate", "_preset", ["_intensity", 0]];
[_rate, _preset, _intensity]
