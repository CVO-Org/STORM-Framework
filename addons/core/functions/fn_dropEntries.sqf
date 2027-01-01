#include "..\script_component.hpp"

/*
* Author: Zorn
* A new effect preset replaces the whole effect: removes the changed entries of the old one, like fog_viewDistance, from a storm.
* The coefficient of the effect stays.
*
* Arguments:
* 0: Storm, keys in lower case. It is changed <HASHMAP>
* 1: What is laid over it afterwards, keys in lower case <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_storm, _changes] call storm_core_fnc_dropEntries
*
* Public: No
*/

params ["_storm", "_changes"];

private _properties = [] call FUNC(getProperties);

{
    if !( _y isEqualType "" ) then { continue };

    private _start = _x + "_";
    private _coef = _start + "coef";
    {
        if ( (_x find _start) isEqualTo 0 && { _x isNotEqualTo _coef } && { !(_x in _properties) } ) then { _storm deleteAt _x };
    } forEach keys _storm;
} forEach _changes;
