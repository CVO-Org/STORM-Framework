#include "..\script_component.hpp"

/*
* Author: Zorn
* Takes the leaves of storm_fx_leafabscission_fnc_addTree from a tree again. Can be called on any machine, the server handles it.
* A storm or the background setting may still choose the tree on their own.
*
* Arguments:
* 0: Tree <OBJECT>
*
* Return Value:
* None
*
* Example:
* [cursorObject] call storm_fx_leafabscission_fnc_removeTree
*
* Public: Yes
*/

params [ ["_tree", objNull, [objNull]] ];

if ( !isServer ) exitWith { [QGVAR(removeTree), _this] call CBA_fnc_serverEvent };
if ( isNil QGVAR(fixed) ) exitWith {};

{ if ( (_x select 0) isEqualTo _tree ) then { [_x] call FUNC(removeHelper) } } forEach GVAR(fixed);
GVAR(fixed) = GVAR(fixed) select { (_x select 0) isNotEqualTo _tree };
