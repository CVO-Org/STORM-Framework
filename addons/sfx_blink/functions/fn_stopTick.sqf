#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: ends the timer of the eye irritation and removes everything it left on the screen.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_stopTick
*
* Public: No
*/

if ( isNil QGVAR(tickHandle) ) exitWith {};

[true] call FUNC(endBlink);
[GVAR(tickHandle)] call CBA_fnc_removePerFrameHandler;
[0, 0] call FUNC(showLids);
ppEffectDestroy [GVAR(blurHandle), GVAR(tearsHandle)];

{ missionNamespace setVariable [_x, nil] } forEach [
    QGVAR(tickHandle), QGVAR(blurHandle), QGVAR(tearsHandle), QGVAR(held), QGVAR(delayed), QGVAR(irritation), QGVAR(grit), QGVAR(lastRub), QGVAR(unit), QGVAR(series), QGVAR(seriesId), QGVAR(fastBlink),
    QGVAR(dust), QGVAR(lastSeries), QGVAR(lastBlinkEnd), QGVAR(preset), QGVAR(lids), QGVAR(lidsShown), QGVAR(lastKey)
];
uiNamespace setVariable [QGVAR(display), nil];
