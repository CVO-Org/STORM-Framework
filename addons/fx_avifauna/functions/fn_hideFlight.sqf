#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: the birds of a flock are no longer shown: they are deleted at once. After the last flock the birds are no longer
* moved in every frame.
*
* Arguments:
* 0: Name of the flock, see FLOCK_NAME <STRING>
*
* Return Value:
* None
*
* Example:
* ["flock_3"] call storm_fx_avifauna_fnc_hideFlight
*
* Public: No
*/

params ["_name"];

private _show = GVAR(shows) deleteAt _name;
if ( !isNil "_show" ) then {
    deleteVehicle ((_show get "birds") select { !isNull _x });
};

if ( count GVAR(shows) isEqualTo 0 && { !isNil QGVAR(showHandler) } ) then {
    [GVAR(showHandler)] call CBA_fnc_removePerFrameHandler;
    GVAR(showHandler) = nil;
};
