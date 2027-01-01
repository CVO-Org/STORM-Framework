#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effects "blowing" and "plumes", on the server: the storm no longer wants spots. The loop takes away those that are
* still there, and stops by itself once no storm wants any more.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["blowing_storm_sfx_blowing_SandStreamers"] call storm_sfx_blowing_fnc_remove
*
* Public: No
*/

params ["_slot"];

if ( isNil QGVAR(slots) ) exitWith {};

GVAR(slots) deleteAt _slot;
if ( count GVAR(slots) isEqualTo 0 ) then { GVAR(slots) = nil };
