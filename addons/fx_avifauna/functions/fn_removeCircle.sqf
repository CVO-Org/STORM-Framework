#include "..\script_component.hpp"

/*
* Author: Zorn
* Ends the circle of storm_fx_avifauna_fnc_addCircle over an object or a place. Can be called on any machine, the server
* handles it.
*
* Arguments:
* 0: Object or position ASL <OBJECT, ARRAY>
* 1: At once. False lets the crows fly to a plant nearby <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [player] call storm_fx_avifauna_fnc_removeCircle
*
* Public: Yes
*/

params [ ["_target", objNull, [objNull, []]], ["_isInstant", false, [true]] ];

if ( !isServer ) exitWith { [QGVAR(removeCircle), _this] call CBA_fnc_serverEvent };
// a module or a script may call it scheduled
if ( canSuspend ) exitWith { [FUNC(removeCircle), _this] call CBA_fnc_directCall };

{
    if ( _isInstant ) then { [_x] call FUNC(deleteFlock) } else { [_x] call FUNC(endCircle) };
} forEach ([_target] call FUNC(getCircles));
