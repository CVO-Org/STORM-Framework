#include "..\script_component.hpp"

/*
* Author: Zorn
* One frame of a blink. Ends it when the time is over, and at once if the player dies, faints, changes the unit,
* opens the map or sees the world through another camera.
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

private _progress = (diag_tickTime - (GVAR(blink) get "start")) / (GVAR(blink) get "duration");

if ( _progress >= 1 || { player isNotEqualTo (GVAR(blink) get "unit") } || { !([] call FUNC(canBlink)) } ) exitWith {
    [] call FUNC(endBlink);
};

private _closure = [_progress] call FUNC(getClosure);

private _display = uiNamespace getVariable [QGVAR(display), displayNull];
(_display displayCtrl 1) ctrlSetBackgroundColor [0, 0, 0, _closure * (GVAR(blink) get "darkness")];

GVAR(blurHandle) ppEffectEnable true;
GVAR(blurHandle) ppEffectAdjust [_closure * (GVAR(blink) get "blur")];
GVAR(blurHandle) ppEffectCommit 0;
