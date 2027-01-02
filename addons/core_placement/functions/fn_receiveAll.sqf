#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: takes the whole lists that it has asked for. A list that is older than what this client knows is left out.
*
* Arguments:
* 0: [type, number of its last change, list] for each type <ARRAY>
*
* Return Value:
* None
*
* Example:
* [[["leafabscission", 3, _list]]] call storm_core_placement_fnc_receiveAll
*
* Public: No
*/

params ["_lists"];

GVAR(isWaiting) = false;

{
    _x params ["_type", "_revision", "_list"];
    if ( _revision <= (GVAR(received) getOrDefault [_type, 0]) ) then { continue };
    GVAR(received) set [_type, _revision];
    [_type, _list] call FUNC(receiveList);
} forEach _lists;

// a change came while this client was waiting, and the answer is older than that
private _missed = keys GVAR(missed) select { (GVAR(missed) get _x) > (GVAR(received) getOrDefault [_x, 0]) };
GVAR(missed) = createHashMap;
if ( _missed isNotEqualTo [] ) then { [] call FUNC(requestAll) };
