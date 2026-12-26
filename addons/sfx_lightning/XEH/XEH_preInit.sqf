#include "..\script_component.hpp"


#include "initSettings.inc.sqf"


// a strike as everyone sees it. Not a JIP event: a joining player sees the next one
[QGVAR(show), FUNC(show)] call CBA_fnc_addEventHandler;

// only raised where the object is local
[QGVAR(damage), FUNC(damageObject)] call CBA_fnc_addEventHandler;

if ( isServer ) then {
    [QGVAR(strike), FUNC(handleStrike)] call CBA_fnc_addEventHandler;
};
