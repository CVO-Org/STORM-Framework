#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: starts the timer of the eye irritation, if it doesn't run yet. It ends by itself once there is neither a storm
* nor the background setting, and the eyes have recovered.
*
* Notes:
* - storm_sfx_blink_irritation: the eye irritation, 0..100, for the unit in storm_sfx_blink_unit.
* - storm_sfx_blink_series: a series of blinks is running.
* - storm_sfx_blink_lastSeries: diag_tickTime when the last series ended.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_startTick
*
* Public: No
*/

if ( !hasInterface || { !isNil QGVAR(tickHandle) } ) exitWith {};
if ( isNil QGVAR(slots) && { !SET(background) } ) exitWith {};

GVAR(irritation) = 0;
GVAR(grit)       = 0;
GVAR(unit)       = player;
GVAR(series)     = false;
GVAR(fastBlink)  = false;
GVAR(dust)       = 0;
// a storm never begins with a blink
GVAR(lastSeries) = diag_tickTime;

GVAR(held)       = 0;
GVAR(delayed)    = false;

// next to the blur of fx_post
if ( isNil QGVAR(blurHandle) ) then { GVAR(blurHandle) = ["DynamicBlur", 440] call FUNC(createEffect) };
if ( isNil QGVAR(tearsHandle) ) then { GVAR(tearsHandle) = ["WetDistortion", 340] call FUNC(createEffect) };
GVAR(tickHandle) = [FUNC(tick), TICK] call CBA_fnc_addPerFrameHandler;
