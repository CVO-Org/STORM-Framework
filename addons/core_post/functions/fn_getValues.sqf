#include "..\script_component.hpp"

/*
* Author: Zorn
* Calculates the values for ppEffectAdjust, between the neutral look at strength 0 and the look of the effect preset at 1.
* Values that are marked as "same" in the neutral look are always those of the preset.
*
* Arguments:
* 0: Effect preset <HASHMAP>
* 1: Strength, 0..1 <NUMBER>
*
* Return Value:
* Values for ppEffectAdjust <ARRAY>
*
* Example:
* [_preset, 0.5] call storm_core_post_fnc_getValues
*
* Public: No
*/

params ["_preset", "_strength"];

private _fnc_blend = {
    params ["_neutral", "_value"];

    if ( _value isEqualType [] ) exitWith {
        private _result = [];
        { _result pushBack ([_neutral select _forEachIndex, _x] call _fnc_blend) } forEach _value;
        _result
    };

    if ( _neutral isEqualTo "same" ) exitWith { _value };
    _neutral + (_value - _neutral) * _strength
};

private _values = (_preset get "parameters") apply { _preset get toLowerANSI _x };

[_preset get "neutral", _values] call _fnc_blend
