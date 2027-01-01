#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: sends the whole lists of all types to one client, each with the number of its last change. Also the empty ones, so the client knows
* which change comes next.
*
* Arguments:
* 0: Owner ID of the client <NUMBER>
*
* Return Value:
* None
*
* Example:
* [clientOwner] call storm_core_placement_fnc_sendAll
*
* Public: No
*/

params ["_owner"];

private _lists = [];
{
    _lists pushBack [_x, _y, (GVAR(server) getOrDefault [_x, createHashMap]) getOrDefault ["sent", []]];
} forEach GETMGVAR(revisions,createHashMap);

[QGVAR(lists), [_lists], _owner] call CBA_fnc_ownerEvent;
