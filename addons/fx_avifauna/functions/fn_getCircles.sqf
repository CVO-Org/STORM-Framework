#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns the flocks that circle over an object or over a place.
*
* Notes:
* - Two places are the same within PLACE_RADIUS metres.
*
* Arguments:
* 0: Object or position ASL <OBJECT, ARRAY>
*
* Return Value:
* Flocks, see storm_fx_avifauna_fnc_addCircle <ARRAY>
*
* Example:
* [player] call storm_fx_avifauna_fnc_getCircles
*
* Public: No
*/

params ["_target"];

// an object that is gone has no circle: the server ends it by itself
if ( _target isEqualType objNull && { isNull _target } ) exitWith { [] };

(values GVAR(record)) select {
    "circle" in _x && {
        private _other = _x get "circle" get "target";
        if ( _target isEqualType objNull ) then {
            _other isEqualTo _target
        } else {
            _other isEqualType [] && { _other distance2D _target <= PLACE_RADIUS }
        }
    }
}
