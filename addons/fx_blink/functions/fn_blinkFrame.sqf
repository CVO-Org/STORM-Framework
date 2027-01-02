#include "..\script_component.hpp"

/*
* Author: Zorn
* Client, every frame of a blink: moves the lids and sets the blur. Ends the blink when its time is up, and at once if the
* player changes the unit or can't blink any more.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_blinkFrame
*
* Public: No
*/

private _blink = GVAR(blink);
private _progress = (diag_tickTime - (_blink get "start")) / (_blink get "duration");

if ( player isNotEqualTo (_blink get "unit") || { !([] call FUNC(canBlink)) } ) exitWith { [true] call FUNC(endBlink) };
if ( _progress >= 1 ) exitWith { [] call FUNC(endBlink) };

private _closure = [_progress, _blink get "depth", _blink get "from", _blink get "until", _blink get "closed", _blink get "opens"] call FUNC(getClosure);
// it closes what squinting leaves open, so it begins and ends smoothly
private _squint = linearConversion [0, 1, _progress, _blink get "squint", [] call FUNC(getSquint), true];
private _darkness = _blink get "darkness";
if ( _squint > 0 ) then { _darkness = linearConversion [0, 1, _closure, [] call FUNC(getDarkness), _darkness, true] };
[_squint + (1 - _squint) * _closure, _darkness] call FUNC(showLids);

// a blink on the key has no blur, and maybe no timer that made one
if ( (_blink get "blur") > 0 && { !isNil QGVAR(blurHandle) } ) then {
    GVAR(blurHandle) ppEffectEnable true;
    GVAR(blurHandle) ppEffectAdjust [([] call FUNC(getBlur)) + _closure * (_blink get "blur")];
    GVAR(blurHandle) ppEffectCommit 0;
};
