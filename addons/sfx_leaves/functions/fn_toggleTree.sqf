#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: for the Zeus modules. Gives a tree falling leaves until the mission ends, or takes them away if a module
* already gave it some.
*
* Arguments:
* 0: Tree <OBJECT>
* 1: Effect preset <STRING>
*
* Return Value:
* None
*
* Example:
* [cursorObject, "storm_sfx_leaves_Breeze"] call storm_sfx_leaves_fnc_toggleTree
*
* Public: No
*/

params ["_tree", "_name"];

if ( GETMGVAR(fixed,[]) findIf { (_x select 0) isEqualTo _tree } >= 0 ) exitWith { [_tree] call FUNC(removeTree) };

[_tree, _name] call FUNC(addTree);
