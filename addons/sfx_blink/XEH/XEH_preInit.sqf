#include "..\script_component.hpp"


#include "initSettings.inc.sqf"
#include "initKeybinds.inc.sqf"


// A saved game keeps the old values of diag_tickTime, but the clock starts anew with the game
addMissionEventHandler ["Loaded", {
    GVAR(lastKey) = nil;
    GVAR(lastRub) = nil;
    [true] call FUNC(endBlink);

    if ( isNil QGVAR(tickHandle) ) exitWith {};
    [] call FUNC(endSeries);
    GVAR(lastBlinkEnd) = diag_tickTime;
}];
