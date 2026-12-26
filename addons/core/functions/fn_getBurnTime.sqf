#include "..\script_component.hpp"

// share of the time that full rain takes away
#define RAIN_SHARE 0.7

/*
* Author: Zorn
* Calculates how long something burns in the rain of this moment.
*
* Arguments:
* 0: Seconds without rain <NUMBER>
*
* Return Value:
* Seconds <NUMBER>
*
* Example:
* [180] call storm_core_fnc_getBurnTime
*
* Public: No
*/

params ["_seconds"];

_seconds * (1 - RAIN_SHARE * rain)
