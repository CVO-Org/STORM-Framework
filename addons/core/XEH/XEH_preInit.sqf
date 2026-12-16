#include "..\script_component.hpp"


#include "initSettings.inc.sqf"
#include "initKeybinds.inc.sqf"


// number of the newest state this machine has seen
GVAR(revision) = 0;

// in preInit, because CBA sends the stored JIP events one frame after its postInit
[QGVAR(update), FUNC(handleUpdate)] call CBA_fnc_addEventHandler;

if ( isServer ) then {
    [QGVAR(request), FUNC(handleRequest)] call CBA_fnc_addEventHandler;
    [QGVAR(stop),    FUNC(handleStop)]    call CBA_fnc_addEventHandler;
};
