#include "..\script_component.hpp"


#include "initSettings.inc.sqf"


// in preInit, because CBA sends the stored JIP events one frame after its postInit
[QGVAR(engineGusts), FUNC(applyEngineGusts)] call CBA_fnc_addEventHandler;
