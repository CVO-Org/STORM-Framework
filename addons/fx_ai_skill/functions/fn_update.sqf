#include "..\script_component.hpp"

/*
* Author: Zorn
* onUpdate of the effect "ai_skill": calculates the skill factors of this moment. The units follow in their next round.
* It uses the time and not the intensity: two presets can have the same intensity, and the factors still have to move.
*
* Arguments:
* None, see storm_fx_ai_skill_fnc_apply
*
* Return Value:
* None
*
* Example:
* call storm_fx_ai_skill_fnc_update
*
* Public: No
*/

GVAR(transition) params ["_start", "_target", "_timeStart", "_timeEnd"];

// also covers a duration of 0, which linearConversion can't divide by
if ( CBA_missionTime >= _timeEnd ) exitWith { GVAR(factors) = _target };

private _progress = linearConversion [_timeStart, _timeEnd, CBA_missionTime, 0, 1, true];
GVAR(factors) = _start vectorAdd ((_target vectorDiff _start) vectorMultiply _progress);
