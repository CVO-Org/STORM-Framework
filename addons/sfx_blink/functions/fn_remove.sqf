#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "blink": removes a slot. With the last one, everything else goes too, also a blink that is going on.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["blink"] call storm_sfx_blink_fnc_remove
*
* Public: No
*/

params ["_slot"];

if ( isNil QGVAR(slots) ) exitWith {};

GVAR(slots) deleteAt _slot;
if ( count GVAR(slots) > 0 ) exitWith {};

[] call FUNC(endBlink);
[GVAR(tickHandle)] call CBA_fnc_removePerFrameHandler;
ppEffectDestroy GVAR(blurHandle);

GVAR(tickHandle) = nil;
GVAR(blurHandle) = nil;
GVAR(lastBlink)  = nil;
GVAR(slots)      = nil;
uiNamespace setVariable [QGVAR(display), nil];
