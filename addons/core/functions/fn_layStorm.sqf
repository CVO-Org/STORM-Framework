#include "..\script_component.hpp"

/*
* Author: Zorn
* Lays changes over a storm: those of a modifier, or the class of a mission over the storm of a mod with the same name.
* Texts, numbers and lists are replaced, classes are merged.
*
* Notes:
* - A new effect preset replaces the whole effect, see storm_core_fnc_dropEntries.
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
[_result, _changes] call FUNC(dropEntries);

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
