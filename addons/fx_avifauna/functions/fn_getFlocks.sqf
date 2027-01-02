#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns the flocks that live in a plant, on an object or at a place.
*
* Notes:
* - Two places are the same within PLACE_RADIUS metres.
*
* Arguments:
* 0: Plant, object or position ASL <OBJECT, ARRAY>
* 1: Also the flocks that only sit there right now, or are on their way there <BOOL> (default: false)
*
* Return Value:
* Flocks, see storm_fx_avifauna_fnc_addFlock <ARRAY>
*
* Example:
* [cursorObject] call storm_fx_avifauna_fnc_getFlocks
*
* Public: No
*/

params ["_home", ["_withGuests", false]];

// a plant that is gone is nobody's home
if ( _home isEqualType objNull && { isNull _home } ) exitWith { [] };

private _fnc_isHere = {
    params ["_other"];
    if ( _home isEqualType objNull ) exitWith { _other isEqualTo _home };
    _other isEqualType [] && { _other distance _home <= PLACE_RADIUS }
};

(values GVAR(record)) select {
    [_x get "home"] call _fnc_isHere || { _withGuests && { [_x get "place"] call _fnc_isHere } }
}
