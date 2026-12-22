#include "..\script_component.hpp"

/*
* Author: Zorn
* onRemove of the effect "interference": the compass is normal again.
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
GVAR(preset) = nil;
