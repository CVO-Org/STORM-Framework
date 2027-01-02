#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: deletes all objects of a slot, in the air and on the ground.
*
* Arguments:
* 0: Slot ID <STRING>
*
* Return Value:
* None
*
* Example:
* ["debris_storm_sfx_debris_Rocks"] call storm_sfx_debris_fnc_clear
*
* Public: No
*/

params ["_slot"];

{
    if ( (_x get "flight" get "slot") isEqualTo _slot ) then { [_x] call FUNC(deleteObject) };
} forEach GETMGVAR(objects,[]);
