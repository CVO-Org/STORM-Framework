#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "exposure". After the last slot, storm_core_post_fnc_tickExposure ends itself.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["exposure"] call storm_core_post_fnc_removeExposure
*
* Public: No
*/

params ["_slot"];

if ( isNil QGVAR(exposures) ) exitWith {};
GVAR(exposures) deleteAt _slot;
if ( count GVAR(exposures) isEqualTo 0 ) then { GVAR(exposures) = nil };
