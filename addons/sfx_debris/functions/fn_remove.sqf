#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "debris": no more objects from this slot, and those that are still there disappear for everyone.
* An object that is still in the air can't harm anything any more.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["debris_storm_sfx_debris_Rocks"] call storm_sfx_debris_fnc_remove
*
* Public: No
*/

params ["_slot"];

if ( isNil QGVAR(slots) ) exitWith {};

GVAR(slots) deleteAt _slot;
if ( count GVAR(slots) isEqualTo 0 ) then {
    GVAR(slots) = nil;
    GVAR(heading) = nil;
};

[QGVAR(clear), [_slot]] call CBA_fnc_globalEvent;
