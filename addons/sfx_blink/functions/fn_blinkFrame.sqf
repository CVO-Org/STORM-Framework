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

private _closure = [_progress, _blink get "depth", _blink get "from", _blink get "until"] call FUNC(getClosure);
private _squint = [] call FUNC(getSquint);

[_closure max _squint, (_blink get "darkness") max ([0, SQUINT_ALPHA] select (_squint > 0))] call FUNC(showLids);

// a blink on the key has no blur, and maybe no timer that made one
if ( (_blink get "blur") > 0 && { !isNil QGVAR(blurHandle) } ) then {
    GVAR(blurHandle) ppEffectEnable true;
    GVAR(blurHandle) ppEffectAdjust [_closure * (_blink get "blur")];
    GVAR(blurHandle) ppEffectCommit 0;
};
