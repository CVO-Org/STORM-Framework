#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: sends the list of a type to every machine, also to those that join later. Only when it has changed.
*
* Arguments:
* 0: Type, its loop runs <STRING>
* 1: List, the first element of an entry is the place <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["leaves", _list] call storm_core_placement_fnc_sendList
*
* Public: No
*/

params ["_type", "_list"];

private _state = GVAR(server) get _type;
if ( _list isEqualTo (_state get "sent") ) exitWith {};
_state set ["sent", _list];

if ( _list isEqualTo [] ) exitWith {
    // a late joiner needs nothing
    [JIP_ID(_type)] call CBA_fnc_removeGlobalEventJIP;
    [QGVAR(list), [_type, _list]] call CBA_fnc_globalEvent;
};

[QGVAR(list), [_type, _list], JIP_ID(_type)] call CBA_fnc_globalEventJIP;
