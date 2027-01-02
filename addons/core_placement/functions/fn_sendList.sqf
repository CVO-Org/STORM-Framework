#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: sends what has changed in the list of a type since the last time to every machine. Nothing if it is the same.
* Each change has a number, so a client notices when one is missing, see storm_core_placement_fnc_receiveChanges. Those that join later ask
* for the whole lists, see storm_core_placement_fnc_sendAll.
*
* Notes:
* - "sent" has the same entries as the list, but in the order that the clients have: a change names its entry by the number in it.
*
* Arguments:
* 0: Type, its loop runs <STRING>
* 1: List, the first element of an entry is the place <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["leafabscission", _list] call storm_core_placement_fnc_sendList
*
* Public: No
*/

params ["_type", "_list"];

private _state = GVAR(server) get _type;
private _sent = _state get "sent";

private _keys = _list apply { [_x select 0] call FUNC(getKey) };
private _new = _keys createHashMapFromArray _list;
// [number in the list, entry], a number behind the end is a new entry
private _changes = [];
private _gone = [];
{
    private _key = [_x select 0] call FUNC(getKey);
    if !( _key in _new ) then { _gone pushBack _forEachIndex; continue };
    private _entry = _new deleteAt _key;
    if ( _entry isNotEqualTo _x ) then { _changes pushBack [_forEachIndex, _entry] };
} forEach _sent;

private _next = count _sent;
{
    if !( _x in _new ) then { continue };
    _changes pushBack [_next, _new deleteAt _x];
    _next = _next + 1;
} forEach _keys;

if ( _changes isEqualTo [] && { _gone isEqualTo [] } ) exitWith {};

// the last one first, so the numbers of the others stay right while they are deleted
reverse _gone;
_state set ["sent", [_sent, _changes, _gone] call FUNC(changeList)];

private _revision = (GVAR(revisions) getOrDefault [_type, 0]) + 1;
GVAR(revisions) set [_type, _revision];
[QGVAR(changes), [_type, _revision, _changes, _gone]] call CBA_fnc_globalEvent;
