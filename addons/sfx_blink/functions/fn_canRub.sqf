#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: can the player rub their eyes now? Not with goggles or a closed helmet, and not again within RUB_COOLDOWN seconds.
*
* Arguments:
* None
*
* Return Value:
* The eyes can be rubbed <BOOL>
*
* Example:
* [] call storm_sfx_blink_fnc_canRub
*
* Public: No
*/

!isNil QGVAR(irritation)
&& { GVAR(irritation) >= RUB_START || { GETMGVAR(grit,0) > 0 } }
&& { diag_tickTime >= GETMGVAR(lastRub,-1e6) + RUB_COOLDOWN }
&& { [] call FUNC(canBlink) }
&& { !([player] call EFUNC(core,hasEyeProtection)) }
