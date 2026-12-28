#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: sets the blur of squinting, or turns it off.
*
* Arguments:
* 0: Blur, 0 for none <NUMBER>
* 1: Seconds until it is there <NUMBER> (default: 0)
*
* Return Value:
* None
*
* Example:
* [0.4, 0.6] call storm_sfx_blink_fnc_showBlur
*
* Public: No
*/

params ["_blur", ["_time", 0]];

// a blink on the key works without the timer that makes the effect
if ( isNil QGVAR(blurHandle) ) exitWith {};
if ( _blur <= 0 ) exitWith { GVAR(blurHandle) ppEffectEnable false };

GVAR(blurHandle) ppEffectEnable true;
GVAR(blurHandle) ppEffectAdjust [_blur];
GVAR(blurHandle) ppEffectCommit _time;
