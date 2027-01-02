#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: takes what has changed in the list of a type. Only if it is the change after the last one that this client knows:
* - An older one is already in the list, because it was sent before the whole lists.
* - With a later one, something is missing, as for a client that has just joined. It asks for the whole lists instead.
*
* Arguments:
* 0: Type, see storm_core_placement_fnc_register <STRING>
* 1: Number of the change, the first one of a mission is 1 <NUMBER>
* 2: Changed and new entries, see storm_core_placement_fnc_changeList <ARRAY>
* 3: Entries that are gone <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["leafabscission", 1, [[0, _entry]], []] call storm_core_placement_fnc_receiveChanges
*
* Public: No
*/

params ["_type", "_revision", "_changes", "_gone"];

private _known = GVAR(received) getOrDefault [_type, 0];
if ( _revision <= _known ) exitWith {};

if ( _revision > _known + 1 ) exitWith {
    GVAR(missed) set [_type, _revision max (GVAR(missed) getOrDefault [_type, 0])];
    [] call FUNC(requestAll);
};

GVAR(received) set [_type, _revision];
private _list = (GVAR(client) getOrDefault [_type, createHashMap]) getOrDefault ["list", []];
[_type, [_list, _changes, _gone] call FUNC(changeList)] call FUNC(receiveList);
