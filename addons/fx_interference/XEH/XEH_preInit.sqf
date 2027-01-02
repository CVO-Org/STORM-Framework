#include "..\script_component.hpp"


#include "initSettings.inc.sqf"


// A saved game keeps the old values of diag_tickTime, but the clock starts anew with the game
addMissionEventHandler ["Loaded", {
    if ( isNil QGVAR(tickHandle) ) exitWith {};
    [] call FUNC(endFailure);
    GVAR(lastFailure) = diag_tickTime;
}];
