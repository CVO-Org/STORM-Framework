#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: the next of the blinks that one press of the key makes. Each one is different, like those of a series.
*
* Notes:
* - storm_sfx_blink_keyLeft is the number of blinks that are left. It only exists while there are any, or one of them runs.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_nextKeyBlink
*
* Public: No
*/

private _left = GETMGVAR(keyLeft,0);
if ( _left <= 0 ) exitWith {};
if ( !isNil QGVAR(blink) || { !([] call FUNC(canBlink)) } ) exitWith { GVAR(keyLeft) = nil };

GVAR(keyLeft) = _left - 1;
GVAR(lastKey) = diag_tickTime;

private _depth = [1, FLUTTER_MIN + random (FLUTTER_MAX - FLUTTER_MIN)] select (random 1 < FLUTTER_CHANCE);
[BLINK_DURATION_MIN + random (BLINK_DURATION_MAX - BLINK_DURATION_MIN), _depth, 0, 0, KEY_DARKNESS, 0] call FUNC(startBlink);
