#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "blink": the storm no longer irritates the eyes. The timer goes on while the eyes are still
* irritated or the background setting wants it, and ends by itself afterwards.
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
if ( count GVAR(slots) isEqualTo 0 ) then { GVAR(slots) = nil };
