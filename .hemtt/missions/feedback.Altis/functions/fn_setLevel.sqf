/*
* Author: Zorn
* Changes the intensity of the storm behind the rating dialog, so the steps can be compared while rating.
* The rating keeps the highest intensity as the one that was reached.
*
* Arguments:
* 0: Intensity 0..1 <NUMBER>
*
* Return Value:
* None
*
* Example:
* [0.4] call feedback_fnc_setLevel;
*
* Public: No
*/

// seconds until the new intensity is there
#define TRANSITION 2

params ["_level"];

feedback_dialogInfo params ["_name", "", "", "_reached"];
[_name, TRANSITION, _level] call storm_core_fnc_request;
feedback_status set ["level", _level];
feedback_dialogInfo set [3, _reached max _level];
