#include "..\script_component.hpp"

/*
* Author: Zorn
* Registers a type of places: how the server finds them, and what a client shows there.
* Call it on every machine in preInit, so a late joiner knows the type when its list arrives.
*
* Notes:
* - A place is an object or a position ASL.
* - storm_core_placement_types holds the definitions. They stay until the mission ends.
* - storm_core_placement_server and storm_core_placement_client hold one HashMap for each type whose loop runs on this machine:
*   server: "active" ([place, data, time when it ends] for each), "sent" (the last list, in the order of the clients) and "handle";
*   client: "list", "shown" (key of the place -> [state, data of what is shown]) and "handle".
* - storm_core_placement_revisions (server) and storm_core_placement_received (client) hold the number of the last change of each list, also
*   when its loop has ended: the next storm goes on counting.
*
* Keys of the definition for the server:
* - isNeeded: [] -> <BOOL>. False ends the loop once the list is empty, and keeps it from starting.
* - getRequest: [targets] -> <HASHMAP>, what is wanted in this tick, see storm_core_placement_fnc_selectPlaces. Empty for nothing.
* - findPlaces: [position ATL, radius, count, request] -> [[place, data], ...]. The rule for a place. The request is the answer of
*   getRequest, with every key that the effect has put into it for itself.
* - isValid: [place, data] -> <BOOL>. False drops a place that is active. (default: always true)
* - getList: [active] -> the list that is sent. The first element of an entry is the place. (default: [[place, data], ...])
* - onStop: called when the loop ends. (default: nothing)
* - serverInterval: seconds between two ticks <NUMBER>
*
* Keys of the definition for the client:
* - getState: [entry] -> anything, [] for "don't show it". When it changes, the place is shown anew. (default: the entry)
* - show: [entry] -> data of what is shown.
* - hide: [data]
* - afterTick: [shown] -> <BOOL>, true keeps the loop alive. Here an effect keeps to its limit. (default: false)
* - clientInterval: seconds between two ticks <NUMBER>
* - viewDistance: metres from the camera within which a place is shown <NUMBER>
*
* Arguments:
* 0: Type <STRING>
* 1: Definition <HASHMAP>
*
* Return Value:
* None
*
* Example:
* ["leafabscission", _definition] call storm_core_placement_fnc_register
*
* Public: No
*/

params ["_type", "_definition"];

private _missing = ["isNeeded", "getRequest", "findPlaces", "serverInterval", "show", "hide", "clientInterval", "viewDistance"] select { !(_x in _definition) };
if ( _missing isNotEqualTo [] ) exitWith { ERROR_2("Type '%1' rejected: its definition has no %2",_type,_missing) };

private _full = createHashMapFromArray [
    ["isValid",   { true }],
    ["getList",   { params ["_active"]; _active apply { [_x select 0, _x select 1] } }],
    ["onStop",    {}],
    ["getState",  { params ["_entry"]; _entry }],
    ["afterTick", { false }]
];
_full merge [_definition, true];

// here, not in preInit: a mission may register its types earlier than that
if ( isNil QGVAR(types) ) then {
    GVAR(types)  = createHashMap;
    GVAR(server) = createHashMap;
    GVAR(client) = createHashMap;
    GVAR(revisions) = createHashMap;
    GVAR(received)  = createHashMap;
    GVAR(missed)    = createHashMap;
};
GVAR(types) set [_type, _full];
