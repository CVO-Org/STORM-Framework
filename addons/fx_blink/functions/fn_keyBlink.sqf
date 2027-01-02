#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: the player blinks on purpose, a few times in a row. Each blink takes a random amount off the eye irritation. Not during a blink
* or a series, not within KEY_COOLDOWN seconds after the last one (no flicker from tapping the key), and only if the player can blink.
*
* Arguments:
* None
*
* Return Value:
* The key was used <BOOL>
*
* Example:
* [] call storm_sfx_blink_fnc_keyBlink
*
* Public: No
*/

if (
    !isNil QGVAR(blink)
    || { !isNil QGVAR(keyLeft) }
    || { GETMGVAR(series,false) }
    || { diag_tickTime < GETMGVAR(lastKey,-1e6) + KEY_COOLDOWN }
    || { !([] call FUNC(canBlink)) }
) exitWith { false };

GVAR(keyLeft) = KEY_BLINKS_MIN + floor random (KEY_BLINKS_MAX - KEY_BLINKS_MIN + 1);
[] call FUNC(nextKeyBlink);
true
