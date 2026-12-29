#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "fires", on the server: the storm no longer lights fires. The loop puts out those that
* still burn, and stops by itself once no storm wants fires any more.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["fires"] call storm_sfx_fires_fnc_remove
*
* Public: No
*/

params ["_slot"];

if ( isNil QGVAR(slots) ) exitWith {};

GVAR(slots) deleteAt _slot;
if ( count GVAR(slots) isEqualTo 0 ) then { GVAR(slots) = nil };
