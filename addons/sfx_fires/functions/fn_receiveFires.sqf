#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: takes the new list of fires from the server.
*
* Arguments:
* 0: [position ASL, kind of fire] of every fire <ARRAY>
*
* Return Value:
* None
*
* Example:
* [[[getPosASL player, 1]]] call storm_sfx_fires_fnc_receiveFires
*
* Public: No
*/

params ["_list"];

GVAR(list) = _list;

if ( !isNil QGVAR(clientHandle) || { _list isEqualTo [] } ) exitWith {};
GVAR(shown) = createHashMap;
GVAR(clientHandle) = [FUNC(clientTick), CLIENT_TICK] call CBA_fnc_addPerFrameHandler;
