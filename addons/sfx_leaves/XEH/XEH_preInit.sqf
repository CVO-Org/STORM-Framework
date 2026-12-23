#include "..\script_component.hpp"


#include "initSettings.inc.sqf"


// Clients: the list of trees comes from the server, also for late joiners (JIP event with a fixed ID).
// In preInit, because CBA sends the stored JIP events one frame after its postInit
if ( hasInterface ) then {
    [QGVAR(trees), { _this call FUNC(receiveTrees) }] call CBA_fnc_addEventHandler;
};

// trees of the modules and scripts, from any machine
if ( isServer ) then {
    [QGVAR(addTree),    { _this call FUNC(addTree) }]    call CBA_fnc_addEventHandler;
    [QGVAR(removeTree), { _this call FUNC(removeTree) }] call CBA_fnc_addEventHandler;
    [QGVAR(toggleTree), { _this call FUNC(toggleTree) }] call CBA_fnc_addEventHandler;
};
