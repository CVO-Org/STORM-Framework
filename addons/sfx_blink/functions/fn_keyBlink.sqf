#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: a blink on the key. Takes a random amount off the eye irritation. Not during a blink or a series, and only if
* the player can blink.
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

if ( !isNil QGVAR(blink) || { GETMGVAR(series,false) } || { !([] call FUNC(canBlink)) } ) exitWith { false };

if ( !isNil QGVAR(irritation) ) then {
    GVAR(irritation) = (GVAR(irritation) - (KEY_RELIEF_MIN + random (KEY_RELIEF_MAX - KEY_RELIEF_MIN))) max 0;
};

[0.25, 1, [] call FUNC(getSquint), 0, SQUINT_ALPHA, 0] call FUNC(startBlink);
true
