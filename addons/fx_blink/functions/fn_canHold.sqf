#include "..\script_component.hpp"

/*
* Author: Zorn
* If the player keeps the eyes open right now: only while aiming, and not longer than HOLD_MAX.
*
* Arguments:
* None
*
* Return Value:
* The next blink has to wait <BOOL>
*
* Example:
* [] call storm_sfx_blink_fnc_canHold
*
* Public: No
*/

GETMGVAR(held,0) < HOLD_MAX && { [] call FUNC(isAiming) }
