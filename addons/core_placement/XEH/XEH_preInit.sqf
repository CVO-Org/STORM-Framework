#include "..\script_component.hpp"


// Server: a client that has joined or missed a change asks for the whole lists
if ( isServer ) then {
    [QGVAR(request), { _this call FUNC(sendAll) }] call CBA_fnc_addEventHandler;
};

// Clients: every change of a list, and the whole lists they have asked for
if ( hasInterface ) then {
    [QGVAR(changes), { _this call FUNC(receiveChanges) }] call CBA_fnc_addEventHandler;
    [QGVAR(lists),   { _this call FUNC(receiveAll) }]     call CBA_fnc_addEventHandler;
};
