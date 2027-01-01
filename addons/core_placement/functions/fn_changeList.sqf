#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns a list with the changes of storm_core_placement_fnc_sendList. The server and the clients use it, so both have the same order.
*
* Arguments:
* 0: List, stays as it is <ARRAY>
* 1: Changed and new entries: [number in the list, entry] for each <ARRAY>
* 2: Numbers of the entries that are gone, the last one first <ARRAY>
*
* Return Value:
* New list <ARRAY>
*
* Example:
* [_list, [[0, _entry]], [2, 1]] call storm_core_placement_fnc_changeList
*
* Public: No
*/

params ["_list", "_changes", "_gone"];

// a new array: in singleplayer the client would change the list of the server
private _result = [] + _list;
{ _result set _x } forEach _changes;
{ _result deleteAt _x } forEach _gone;
_result
