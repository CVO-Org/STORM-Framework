#include "..\script_component.hpp"

// smaller differences between two readings are no change
#define TOLERANCE 0.001

/*
* Author: Zorn
* Returns the original skills of a local unit, and stores them on the unit as a public variable when they are new.
* A skill that isn't what STORM has set was changed by someone else during the storm, for example by a Zeus.
* The new value then counts as the original one.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Original skills in the order of SUB_SKILLS <ARRAY>
*
* Example:
* [_unit] call storm_fx_ai_skill_fnc_getOriginal
*
* Public: No
*/

params ["_unit"];

private _skills = [_unit] call FUNC(readSkills);
private _original = _unit getVariable QGVAR(original);

// new in this storm
if ( isNil "_original" ) exitWith {
    _unit setVariable [QGVAR(original), _skills, true];
    _skills
};

// no record: the unit comes from another machine. Its skills are already reduced, so only the stored ones count.
// The same for the first seconds after that, because a late update of the old owner would look like a change
(GVAR(records) getOrDefault [hashValue _unit, [_unit, _skills, 0]]) params ["", "_lastSkills", "_trustFrom"];
if ( CBA_missionTime < _trustFrom ) exitWith { _original };

private _new = +_original;
{
    if ( abs (_x - (_lastSkills select _forEachIndex)) > TOLERANCE ) then { _new set [_forEachIndex, _x] };
} forEach _skills;

if ( _new isNotEqualTo _original ) then { _unit setVariable [QGVAR(original), _new, true] };
_new
