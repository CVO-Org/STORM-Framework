#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: ends the storm. The same as a change to a storm without any effects.
*
* Arguments:
* 0: Duration in seconds <NUMBER>
*
* Return Value:
* Request accepted <BOOL>
*
* Example:
* [600] call storm_core_fnc_handleStop
*
* Public: No
*/

params [ ["_duration", -1] ];

if !( [_duration] call FUNC(isValidDuration) ) exitWith {
    WARNING_1("Stop rejected: the duration has to be a number of seconds from 0 - got %1",_duration);
    false
};

["", _duration, 0, createHashMap] call FUNC(sendState);

true
