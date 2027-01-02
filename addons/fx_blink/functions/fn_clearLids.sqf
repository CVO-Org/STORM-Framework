#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: takes the lids away at once.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_blink_fnc_clearLids
*
* Public: No
*/

if ( isNil QGVAR(lidsHandle) ) exitWith {};

ppEffectDestroy GVAR(lidsHandle);
[GVAR(lidsGuard)] call CBA_fnc_removePerFrameHandler;
{ missionNamespace setVariable [_x, nil] } forEach [QGVAR(lidsHandle), QGVAR(lidsGuard), QGVAR(lids), QGVAR(lidsShown)];
