#include "..\script_component.hpp"


#include "initSettings.inc.sqf"


// an object as everyone sees it. Not a JIP event: a joining player sees the next one
[QGVAR(show), FUNC(show)] call CBA_fnc_addEventHandler;

// a storm has ended, its objects disappear
[QGVAR(clear), FUNC(clear)] call CBA_fnc_addEventHandler;

// only raised where the object is local
[QGVAR(damage), FUNC(damageObject)] call CBA_fnc_addEventHandler;

if ( isServer ) then {
    [QGVAR(drop), FUNC(handleDrop)] call CBA_fnc_addEventHandler;
    [QGVAR(meteor), FUNC(handleMeteor)] call CBA_fnc_addEventHandler;
    [QGVAR(spaceDebris), FUNC(handleSpaceDebris)] call CBA_fnc_addEventHandler;
};
