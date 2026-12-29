#include "..\script_component.hpp"

/*
* Author: Zorn
* How far the lids are closed by the eye irritation alone: from SQUINT_START on, up to SQUINT_MAX at 100.
* Weaker with the client setting. They waver a bit, see storm_sfx_blink_fnc_updateWaver.
*
* Arguments:
* 0: Eye irritation <NUMBER> (default: the current one)
*
* Return Value:
* 0 open .. SQUINT_MAX + WAVER_MAX <NUMBER>
*
* Example:
* [] call storm_sfx_blink_fnc_getSquint
*
* Public: No
*/

params [ ["_irritation", GETMGVAR(irritation,0)] ];

private _squint = (linearConversion [SQUINT_START, IRRITATION_MAX, _irritation, 0, 1, true]) ^ SQUINT_POWER * SQUINT_MAX * SET(strength);
if ( _squint <= 0 ) exitWith { 0 };

// not all of it at the start, or the lids would come and go
_squint + (GETMGVAR(waver,[0]) select 0) * linearConversion [0, 0.3, _squint, 0, 1, true]
