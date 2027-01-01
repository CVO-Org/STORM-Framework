#include "..\script_component.hpp"

/*
* Author: Zorn
* Lays changes over a storm: those of a modifier, or the class of a mission over the storm of a mod with the same name.
* Texts, numbers and lists are replaced, classes are merged.
*
* Notes:
* - A new effect preset replaces the whole effect: changed entries of the old one, like fog_viewDistance, go away with it. The
*   coefficient of the effect stays.
*
* Arguments:
* 0: Storm, keys in lower case. It isn't changed <HASHMAP>
* 1: Changes, keys in lower case <HASHMAP>
*
* Return Value:
* Storm with the changes <HASHMAP>
*
* Example:
* [_storm, _modifier] call storm_core_fnc_layStorm
*
* Public: No
*/

params ["_storm", "_changes"];

private _result = +_storm;
private _properties = [] call FUNC(getProperties);

{
    if !( _y isEqualType "" ) then { continue };

    private _start = _x + "_";
    private _coef = _start + "coef";
    {
        if ( (_x find _start) isEqualTo 0 && { _x isNotEqualTo _coef } && { !(_x in _properties) } ) then { _result deleteAt _x };
    } forEach keys _result;
} forEach _changes;

{
    private _value = _y;
    if ( _value isEqualType createHashMap ) then {
        private _old = _result getOrDefault [_x, 0];
        _value = if ( _old isEqualType createHashMap ) then { [_old, _value] call FUNC(layStorm) } else { +_value };
    };
    if ( _value isEqualType [] ) then { _value = +_value };
    _result set [_x, _value];
} forEach _changes;

_result
