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
* call feedback_fnc_getLevel;
*
* Public: No
*/

private _state = missionNamespace getVariable ["storm_core_state", createHashMap];
private _level = 0;
{ _level = _level max ([_state, _x] call storm_core_fnc_getIntensity) } forEach keys (_state getOrDefault ["slots", createHashMap]);
_level
