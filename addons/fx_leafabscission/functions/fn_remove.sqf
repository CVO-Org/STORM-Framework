#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "leafabscission", on the server: the storm no longer drives the trees. The background setting and the
* modules go on; the loop stops by itself once nothing wants leaves any more.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["leafabscission"] call storm_fx_leafabscission_fnc_remove
*
* Public: No
*/

params ["_slot"];

if ( isNil QGVAR(slots) ) exitWith {};

GVAR(slots) deleteAt _slot;
// the trees whose helper a Zeus deleted may drop leaves again in the next storm
GVAR(blocked) = nil;
if ( count GVAR(slots) isEqualTo 0 ) then { GVAR(slots) = nil };
