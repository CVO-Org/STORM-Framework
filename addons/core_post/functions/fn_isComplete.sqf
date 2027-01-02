#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks if an effect preset has everything that the effect needs. A preset of a mission doesn't if it isn't derived from
* one of the classes for a type, for example storm_core_post_CC_base.
*
* Arguments:
* 0: Effect preset <HASHMAP>
*
* Return Value:
* All entries exist, and the values have the same structure as the neutral look <BOOL>
*
* Example:
* [_preset] call storm_core_post_fnc_isComplete
*
* Public: No
*/

params ["_preset"];

private _parameters = _preset getOrDefault ["parameters", []];

if ( (_preset getOrDefault ["type", ""]) isEqualTo "" )        exitWith { false };
if !( (_preset getOrDefault ["priority", ""]) isEqualType 0 )  exitWith { false };
if !( (_preset getOrDefault ["minimum", ""]) isEqualType 0 )   exitWith { false };
if ( !(_parameters isEqualType []) || { _parameters isEqualTo [] } ) exitWith { false };

private _fnc_fits = {
    params ["_neutral", "_value"];

    if !( _neutral isEqualType [] ) exitWith {
        _value isEqualType 0 && { _neutral isEqualType 0 || { _neutral isEqualTo "same" } }
    };
    if ( !(_value isEqualType []) || { count _value isNotEqualTo count _neutral } ) exitWith { false };

    private _fits = true;
    {
        if !( [_x, _value select _forEachIndex] call _fnc_fits ) exitWith { _fits = false };
    } forEach _neutral;
    _fits
};

[_preset getOrDefault ["neutral", []], _parameters apply { _preset getOrDefault [toLowerANSI _x, ""] }] call _fnc_fits
