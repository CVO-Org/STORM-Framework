#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: starts the loop of a type, if it doesn't run yet and the type is needed. The first run is at once.
* It stops by itself, see storm_core_placement_fnc_serverTick.
*
* Arguments:
* 0: Type, see storm_core_placement_fnc_register <STRING>
*
* Return Value:
* None
*
* Example:
* ["leafabscission"] call storm_core_placement_fnc_startLoop
*
* Public: No
*/

params ["_type"];

if ( !isServer || { _type in GVAR(server) } ) exitWith {};

private _definition = GVAR(types) get _type;
// nothing to do: don't start a loop only to stop it again
if !( [] call (_definition get "isNeeded") ) exitWith {};

GVAR(server) set [_type, createHashMapFromArray [
    ["active", []],
    ["sent",   []],
    ["handle", [FUNC(serverTick), _definition get "serverInterval", _type] call CBA_fnc_addPerFrameHandler]
]];
[_type] call FUNC(serverTick);
