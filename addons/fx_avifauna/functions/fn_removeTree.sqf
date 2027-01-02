#include "..\script_component.hpp"

/*
* Author: Zorn
* Takes the flock of storm_fx_avifauna_fnc_addTree from a tree, an object or a place again. Can be called on any machine, the
* server handles it. With the setting "Birds" on, the server may still put a flock of its own into the tree later.
*
* Arguments:
* 0: Tree or object, or position ASL <OBJECT, ARRAY>
* 1: At once. False lets the flock fly away <BOOL> (default: true)
*
* Return Value:
* None
*
* Example:
* [cursorObject] call storm_fx_avifauna_fnc_removeTree
*
* Public: Yes
*/

params [ ["_home", objNull, [objNull, []]], ["_isInstant", true, [true]] ];

if ( !isServer ) exitWith { [QGVAR(removeTree), _this] call CBA_fnc_serverEvent };
// a module or a script may call it scheduled
if ( canSuspend ) exitWith { [FUNC(removeTree), _this] call CBA_fnc_directCall };

{
    if ( _x get "isFixed" ) then { [_x, _isInstant] call FUNC(deleteFlock) };
} forEach ([_home] call FUNC(getFlocks));
