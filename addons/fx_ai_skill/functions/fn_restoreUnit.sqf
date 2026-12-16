#include "..\script_component.hpp"

/*
* Author: Zorn
* Gives a local unit its original skills back and removes the variable from it. Does nothing if it has none.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* None
*
* Example:
* [_unit] call storm_fx_ai_skill_fnc_restoreUnit
*
* Public: No
*/

params ["_unit"];

if ( isNil { _unit getVariable QGVAR(original) } ) exitWith {};

private _original = [_unit] call FUNC(getOriginal);
{ _unit setSkill [_x, _original select _forEachIndex] } forEach SUB_SKILLS;

_unit setVariable [QGVAR(original), nil, true];
GVAR(records) deleteAt (hashValue _unit);
