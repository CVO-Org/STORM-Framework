#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns what the running storms want of one of the two effects.
*
* Arguments:
* 0: Effect, "blowing" or "plumes" <STRING>
*
* Return Value:
* [effect preset, values, intensity] for each slot, see storm_sfx_blowing_fnc_apply <ARRAY>
*
* Example:
* ["plumes"] call storm_sfx_blowing_fnc_getSlots
*
* Public: No
*/

params ["_effect"];

values GETMGVAR(slots,createHashMap) select { (_x select 1 get "effect") == _effect }
