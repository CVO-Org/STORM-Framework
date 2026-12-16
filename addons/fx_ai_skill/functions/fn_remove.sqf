#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "ai_skill": starts to give all units their original skills back, and returns at once.
* storm_fx_ai_skill_fnc_fillQueue ends the handler and deletes the variables when no unit is left.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* ["ai_skill", "storm_fx_ai_skill_reducedVisibility"] call storm_fx_ai_skill_fnc_remove
*
* Public: No
*/

if ( isNil QGVAR(transition) ) exitWith {};

GVAR(transition) = nil;
GVAR(factors) = nil;

GVAR(restoreStart) = CBA_missionTime;
GVAR(queue) = [];
GVAR(nextRound) = 0;
