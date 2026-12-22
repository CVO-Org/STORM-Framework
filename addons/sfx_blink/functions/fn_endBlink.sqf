#include "..\script_component.hpp"

/*
* Author: Zorn
* Ends a blink at once and makes the picture clear again. Does nothing if there is none.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_endBlink
*
* Public: No
*/

if ( isNil QGVAR(blink) ) exitWith {};

QGVAR(layer) cutText ["", "PLAIN"];
GVAR(blurHandle) ppEffectEnable false;

[GVAR(blink) get "handle"] call CBA_fnc_removePerFrameHandler;
GVAR(blink) = nil;
GVAR(lastBlink) = diag_tickTime;
