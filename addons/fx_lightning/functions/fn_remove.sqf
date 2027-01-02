#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "lightning": no more strikes from this slot.
* A strike that is already there ends by itself: the bolt within a second, its thunder when it has been heard.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["lightning_storm_sfx_lightning_NonLethal"] call storm_sfx_lightning_fnc_remove
*
* Public: No
*/

params ["_slot"];

if ( isNil QGVAR(slots) ) exitWith {};

GVAR(slots) deleteAt _slot;
if ( count GVAR(slots) isEqualTo 0 ) then { GVAR(slots) = nil };
