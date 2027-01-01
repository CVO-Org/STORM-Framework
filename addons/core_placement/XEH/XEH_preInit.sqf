#include "..\script_component.hpp"


// Clients: the lists come from the server, also for late joiners (one JIP event with a fixed ID for each type).
// In preInit, because CBA sends the stored JIP events one frame after its postInit
if ( hasInterface ) then {
    [QGVAR(list), { _this call FUNC(receiveList) }] call CBA_fnc_addEventHandler;
};
