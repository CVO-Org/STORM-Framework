#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: with every run of the timer, moves the lids a bit around the place where squinting should hold them. Not during a blink, that
* would jump.
*
* Notes:
* - storm_sfx_blink_waver holds [offset now, offset it goes to, part of the way for each run, time of the next one].
*   storm_sfx_blink_fnc_getSquint adds the offset.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_updateWaver
*
* Public: No
*/

GETMGVAR(waver,[ARR_4(0,0,0,0)]) params ["_offset", "_target", "_part", "_next"];

if ( diag_tickTime >= _next ) then {
    _target = WAVER_MAX * (1 - random 2);
    _part   = 0.25 + random 0.75;
    private _pause = linearConversion [SQUINT_START, IRRITATION_MAX, GVAR(irritation), WAVER_PAUSE_START, WAVER_PAUSE_END, true];
    _next = diag_tickTime + _pause * (0.4 + random 1.2);
};

GVAR(waver) = [_offset + (_target - _offset) * _part, _target, _part, _next];
