#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: deletes the module that a Zeus placed for a tree, because its leaves have ended. Modules of Eden stay:
* a trigger can start them again.
*
* Arguments:
* 0: Entry of storm_sfx_leaves_fixed, see storm_sfx_leaves_fnc_serverTick <ARRAY>
*
* Return Value:
* None
*
* Example:
* [_entry] call storm_sfx_leaves_fnc_removeHelper
*
* Public: No
*/

params ["_entry"];

{
    if ( getText (configOf _x >> QGVAR(preset)) isNotEqualTo "" ) then {
        // the server deletes it, not a Zeus
        _x removeAllEventHandlers "Deleted";
        deleteVehicle _x;
    };
} forEach (_entry param [5, []]);
