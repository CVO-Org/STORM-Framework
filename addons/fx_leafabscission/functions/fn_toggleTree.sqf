#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: for the Zeus modules. Gives a tree falling leaves until the mission ends, or takes them away if a module
* already gave it some.
*
* Arguments:
* 0: Tree <OBJECT>
* 1: Intensity, 0..1 <NUMBER>
* 2: Module of the Zeus. It stays at the tree, and the leaves stop when it is deleted <OBJECT> (default: objNull)
*
* Return Value:
* None
*
* Example:
* [cursorObject, 0.3] call storm_fx_leafabscission_fnc_toggleTree
*
* Public: No
*/

params ["_tree", "_intensity", ["_helper", objNull]];

if ( GETMGVAR(fixed,[]) findIf { (_x select 0) isEqualTo _tree } >= 0 ) exitWith {
    [_tree] call FUNC(removeTree);
    deleteVehicle _helper;
};

[_tree, QGVAR(Wind), _intensity, -1, _helper] call FUNC(addTree);
