#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the skills a unit has right now.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Skills in the order of SUB_SKILLS <ARRAY>
*
* Example:
* [_unit] call storm_fx_ai_skill_fnc_readSkills
*
* Public: No
*/

params ["_unit"];

SUB_SKILLS apply { _unit skill _x }
