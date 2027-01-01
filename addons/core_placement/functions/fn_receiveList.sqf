#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: takes the list of a type from the server, starts the loop that shows its places, and shows them at once.
*
* Arguments:
* 0: Type, see storm_core_placement_fnc_register <STRING>
* 1: List, the first element of an entry is the place <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["leaves", []] call storm_core_placement_fnc_receiveList
*
* Public: No
*/

params ["_type", "_list"];

private _definition = GETMGVAR(types,createHashMap) get _type;
if ( isNil "_definition" ) exitWith { WARNING_1("List of the type '%1' ignored: this machine doesn't know it",_type) };

private _state = GVAR(client) get _type;
if ( isNil "_state" && { _list isEqualTo [] } ) exitWith {};

if ( isNil "_state" ) then {
    _state = createHashMapFromArray [
        ["list",   []],
        ["shown",  createHashMap],
        ["handle", [FUNC(clientTick), _definition get "clientInterval", _type] call CBA_fnc_addPerFrameHandler]
    ];
    GVAR(client) set [_type, _state];
};

_state set ["list", _list];
[_type] call FUNC(clientTick);
