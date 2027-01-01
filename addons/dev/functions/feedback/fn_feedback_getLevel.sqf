#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The intensity of the storm right now, also while it changes from one step to the next.
*
* Arguments:
* None
*
* Return Value:
* 0..1, that of the strongest effect because a coef can make the others weaker <NUMBER>
*
* Example:
* call storm_dev_fnc_feedback_getLevel;
*
* Public: No
*/

private _state = missionNamespace getVariable [QEGVAR(core,state), createHashMap];
private _level = 0;
{ _level = _level max ([_state, _x] call EFUNC(core,getIntensity)) } forEach keys (_state getOrDefault ["slots", createHashMap]);
_level
