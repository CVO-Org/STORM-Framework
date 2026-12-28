#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: how blurred the picture is by the eye irritation alone. A blink adds its own blur.
*
* Arguments:
* None
*
* Return Value:
* Blur, 0 for none <NUMBER>
*
* Example:
* [] call storm_sfx_blink_fnc_getBlur
*
* Public: No
*/

(linearConversion [SQUINT_START, IRRITATION_MAX, GETMGVAR(irritation,0), 0, 1, true]) ^ SQUINT_BLUR_POWER * SQUINT_BLUR * SET(strength)
