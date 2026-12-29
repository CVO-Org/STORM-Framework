#include "..\script_component.hpp"


// Clients: the list of fires comes from the server, also for late joiners (JIP event with a fixed ID).
// In preInit, because CBA sends the stored JIP events one frame after its postInit
if ( hasInterface ) then {
    [QGVAR(fires), { _this call FUNC(receiveFires) }] call CBA_fnc_addEventHandler;
};
