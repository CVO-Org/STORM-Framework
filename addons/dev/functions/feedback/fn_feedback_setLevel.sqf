#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Changes the intensity of the storm behind the rating dialog, so the steps can be compared while rating.
* 0 ends the storm. From there it rises slowly, to see its beginning again.
* The rating keeps the highest intensity as the one that was reached.
*
* Arguments:
* 0: Intensity 0..1 <NUMBER>
*
* Return Value:
* None
*
* Example:
* [0.4] call storm_dev_fnc_feedback_setLevel;
*
* Public: No
*/

// seconds until the new intensity is there
#define TRANSITION 2
// the same without a storm
#define TRANSITION_START 10

params ["_level"];

GVAR(feedback_dialogInfo) params ["_name", "", "", "_reached"];
private _isStart = call FUNC(feedback_getLevel) < 0.01;
[_name, [TRANSITION, TRANSITION_START] select _isStart, _level] call EFUNC(core,request);
GVAR(feedback_status) set ["level", _level];
GVAR(feedback_dialogInfo) set [3, _reached max _level];
