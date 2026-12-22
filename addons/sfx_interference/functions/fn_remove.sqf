#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "interference": compass, radios and devices are normal again.
*
* Arguments:
* None, see storm_sfx_interference_fnc_apply
*
* Return Value:
* None
*
* Example:
* call storm_sfx_interference_fnc_remove
*
* Public: No
*/

[0] call FUNC(setCompass);
[1] call FUNC(setRadio);

[] call FUNC(endFailure);
if ( !isNil QGVAR(tickHandle) ) then { [GVAR(tickHandle)] call CBA_fnc_removePerFrameHandler };

GVAR(tickHandle)  = nil;
GVAR(lastFailure) = nil;
GVAR(variation)   = nil;
GVAR(intensity)   = nil;
GVAR(preset)      = nil;
uiNamespace setVariable [QGVAR(display), nil];
