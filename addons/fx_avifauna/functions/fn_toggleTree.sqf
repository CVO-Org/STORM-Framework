#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: for the Zeus modules. Puts a flock into a tree, onto an object or at a place, or takes it away if a module or a script
* has put one there already.
*
* Arguments:
* 0: Tree or object, or position ASL <OBJECT, ARRAY>
* 1: Kind of flock, "group" or "pair" <STRING>
* 2: Used to noise <BOOL> (default: false)
* 3: Module of the Zeus. It stays at the tree, and the flock goes when it is deleted <OBJECT> (default: objNull)
*
* Return Value:
* None
*
* Example:
* [cursorObject, "group"] call storm_fx_avifauna_fnc_toggleTree
*
* Public: No
*/

params ["_home", "_kind", ["_isTame", false], ["_helper", objNull]];

// the machine of a Zeus that is the server too calls it scheduled
if ( canSuspend ) exitWith { [FUNC(toggleTree), _this] call CBA_fnc_directCall };

if ( ([_home] call FUNC(getFlocks)) findIf { _x get "isFixed" && { !(_x get "isRemoved") } } >= 0 ) exitWith {
    [_home] call FUNC(removeTree);
    deleteVehicle _helper;
};

[_home, _kind, _isTame, _helper] call FUNC(addTree);
