#include "..\script_component.hpp"

// a smaller change isn't worth a setSkill, which goes to all machines
#define MIN_CHANGE 0.01
// seconds in which a unit from another machine can still get late updates from there
#define SETTLE_TIME 5

/*
* Author: Zorn
* Sets the skills of a local unit for this moment of the storm, always calculated from its original skills.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* None
*
* Example:
* [_unit] call storm_fx_ai_skill_fnc_updateUnit
*
* Public: No
*/

params ["_unit"];

private _key = hashValue _unit;
private _trustFrom = 0;
if ( _key in GVAR(records) ) then {
    _trustFrom = (GVAR(records) get _key) select 2;
} else {
    // has stored skills, but not from this machine
    if ( !isNil { _unit getVariable QGVAR(original) } ) then { _trustFrom = CBA_missionTime + SETTLE_TIME };
};

private _original = [_unit] call FUNC(getOriginal);

{
    private _skill = ((_original select _forEachIndex) * (GVAR(factors) select _forEachIndex)) max 0 min 1;
    if ( abs ((_unit skill _x) - _skill) >= MIN_CHANGE ) then { _unit setSkill [_x, _skill] };
} forEach SUB_SKILLS;

// what the game says now, to notice changes by others
GVAR(records) set [_key, [_unit, [_unit] call FUNC(readSkills), _trustFrom]];
