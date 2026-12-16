#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks the duration of a request.
*
* Arguments:
* 0: Duration in seconds <ANY>
*
* Return Value:
* It is a number from 0 <BOOL>
*
* Example:
* [600] call storm_core_fnc_isValidDuration
*
* Public: No
*/

params [ ["_duration", -1] ];

_duration isEqualType 0 && { finite _duration } && { _duration >= 0 }
