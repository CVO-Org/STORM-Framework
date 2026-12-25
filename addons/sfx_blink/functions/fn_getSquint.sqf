#include "..\script_component.hpp"

/*
* Author: Zorn
* How far the lids are closed by the eye irritation alone: from SQUINT_START on, up to SQUINT_MAX at 100.
* Weaker with the client setting.
*
* Arguments:
* 0: Eye irritation <NUMBER> (default: the current one)
*
* Return Value:
* 0 open .. SQUINT_MAX <NUMBER>
*
* Example:
* [] call storm_sfx_blink_fnc_getSquint
*
* Public: No
*/

params [ ["_irritation", GETMGVAR(irritation,0)] ];

(linearConversion [SQUINT_START, IRRITATION_MAX, _irritation, 0, 1, true]) ^ SQUINT_POWER * SQUINT_MAX * SET(strength)
