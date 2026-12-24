#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: ends the series of blinks. The next one can start MIN_PAUSE seconds later at the earliest.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_endSeries
*
* Public: No
*/

GVAR(series)     = false;
GVAR(fastBlink)  = false;
GVAR(lastSeries) = diag_tickTime;
