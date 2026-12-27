#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: deletes an object with everything that belongs to it. storm_sfx_debris_fnc_animate takes it out of the list.
*
* Arguments:
* 0: Object, one of storm_sfx_debris_objects <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_entry] call storm_sfx_debris_fnc_deleteObject
*
* Public: No
*/

params ["_entry"];

deleteVehicle (_entry get "object");
deleteVehicle (_entry get "light");
deleteVehicle (_entry get "flash");
deleteVehicle ((_entry get "sources") + (_entry get "bursts"));
_entry set ["sources", []];
_entry set ["bursts", []];
_entry set ["phase", PHASE_DONE];
