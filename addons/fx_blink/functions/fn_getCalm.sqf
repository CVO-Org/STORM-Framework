#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: how much of the irritation counts right now. Little during a blink and right after it, then more and more.
*
* Notes:
* - storm_sfx_blink_calmed holds [end of the last blink, seconds until all of it counts again].
*
* Arguments:
* None
*
* Return Value:
* CALM_RATE to 1 <NUMBER>
*
* Example:
* [] call storm_sfx_blink_fnc_getCalm
*
* Public: No
*/

if ( !isNil QGVAR(blink) ) exitWith { CALM_RATE };
if ( isNil QGVAR(calmed) ) exitWith { 1 };

GVAR(calmed) params ["_start", "_duration"];
linearConversion [0, _duration, diag_tickTime - _start, CALM_RATE, 1, true]
