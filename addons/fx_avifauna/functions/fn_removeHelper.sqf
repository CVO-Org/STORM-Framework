#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: a flock goes, and the server itself ends it. Deletes the module that a Zeus placed for it, and the helper object that
* the server made for it. Modules of Eden stay: a trigger can start them again.
*
* Arguments:
* 0: Flock, see storm_fx_avifauna_fnc_addFlock <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_flock] call storm_fx_avifauna_fnc_removeHelper
*
* Public: No
*/

params ["_flock"];

{
    if ( isText (configOf _x >> QGVAR(kind)) ) then {
        // the server deletes it, not a Zeus
        _x removeAllEventHandlers "Deleted";
        deleteVehicle _x;
    };
} forEach (_flock get "helpers");
_flock set ["helpers", []];

private _helper = GVAR(helpers) deleteAt (_flock get "id");
if ( !isNil "_helper" ) then {
    _helper removeAllEventHandlers "Deleted";
    deleteVehicle _helper;
};
